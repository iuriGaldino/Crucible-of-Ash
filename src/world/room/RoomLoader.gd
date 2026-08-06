extends Node
class_name RoomLoader
## RoomLoader
## -----------------------------------------------------------------------
## Carrega salas dinamicamente no RoomContainer da Main Scene, promove a
## troca por Signals e mantém o estado global em autoloads intacto.
## -----------------------------------------------------------------------

var main_ref: Node = null
var current_room_id: String = ""
var current_room_data: RoomData = null


## Repositório mínimo para demonstração/validação de RoomLoader.
## Cada sala aponta para uma cena .tscn real, com spawn points e conexões.
var room_registry: Dictionary = {
	"Room_Vespera_01": {
		"room_id": "Room_Vespera_01",
		"room_name": "Sala de Teste Vespera 01",
		"scene_path": "res://src/world/rooms/Room_Vespera_01.tscn",
		"connections": {
			"north": "Room_Vespera_02",
		},
		"spawn_points": {
			"default": Vector2(960, 540),
			"north": Vector2(960, 180),
		},
		"checkpoint": "vespera_01_check",
		"persistent_entities": {
			"torch_01": true,
		},
	},
	"Room_Vespera_02": {
		"room_id": "Room_Vespera_02",
		"room_name": "Sala de Teste Vespera 02",
		"scene_path": "res://src/world/rooms/Room_Vespera_02.tscn",
		"connections": {
			"south": "Room_Vespera_01",
		},
		"spawn_points": {
			"default": Vector2(960, 540),
			"south": Vector2(960, 900),
		},
		"checkpoint": "vespera_02_check",
		"persistent_entities": {
			"torch_02": true,
		},
	}
}


func configure(main: Node) -> void:
	main_ref = main


func load_room(room_id: String, spawn_id: String = "default") -> void:
	if main_ref == null:
		push_error("RoomLoader: Main não foi configurada antes do carregamento.")
		return

	var room_data: RoomData = _build_room_data(room_id)
	if room_data == null:
		push_error("RoomLoader: sala '%s' não registrada no catálogo." % room_id)
		return

	if not _validate_world_state(room_data, room_id):
		push_warning("RoomLoader: carga de '%s' bloqueada por estado global." % room_id)
		return

	var previous_room_id := current_room_id
	if previous_room_id != "":
		Signals.room_exited.emit(previous_room_id)

	var room_container: Node2D = main_ref.room_container
	for child in room_container.get_children():
		child.queue_free()

	var packed_scene: PackedScene = load(room_data.scene_path)
	if packed_scene == null:
		push_error("RoomLoader: cena '%s' não pôde ser carregada." % room_data.scene_path)
		return

	var room_instance: Node = packed_scene.instantiate()
	room_container.add_child(room_instance)
	room_instance.name = room_data.room_id

	current_room_id = room_id
	current_room_data = room_data

	var target_position := _resolve_spawn_position(room_data, room_instance, spawn_id)
	main_ref.player_spawn.global_position = target_position
	Signals.player_spawn_requested.emit(target_position, spawn_id, room_id)

	GameManager.current_room = room_container
	Signals.room_entered.emit(room_id)


func transition_to(room_id: String, direction: String = "north", spawn_id: String = "default") -> void:
	var transition := RoomTransition.new(current_room_id, room_id, direction, "default", spawn_id)
	if current_room_data and current_room_data.connections.has(direction):
		var source_room_id := current_room_id
		var target_room_id: String = current_room_data.connections[direction]
		Signals.room_transition_requested.emit(source_room_id, target_room_id, direction)
		load_room(target_room_id, spawn_id)
		Signals.room_transition_completed.emit(source_room_id, target_room_id, direction)
		Signals.world_state_changed.emit("last_transition", transition.to_dictionary())
		return

	push_warning("RoomLoader: não existe conexão %s para '%s'." % [direction, current_room_id])


func _build_room_data(room_id: String) -> RoomData:
	if not room_registry.has(room_id):
		return null
	return RoomData.new(room_registry[room_id])


func _resolve_spawn_position(room_data: RoomData, room_instance: Node, spawn_id: String) -> Vector2:
	var normalized_spawn_id := spawn_id.to_lower()
	var spawn_points_container: Node2D = room_instance.find_child("SpawnPoints", true, false)
	if spawn_points_container:
		for child in spawn_points_container.get_children():
			if child is Marker2D:
				var marker_name := child.name.to_lower()
				if marker_name == normalized_spawn_id or marker_name == normalized_spawn_id.replace("_", ""):
					return child.global_position
				if marker_name == normalized_spawn_id.replace("_", ""):
					return child.global_position

	var spawn_position := room_data.get_spawn_position(spawn_id)
	if spawn_position != Vector2.ZERO:
		return spawn_position

	var marker: Marker2D = room_instance.find_child("PlayerSpawn", true, false)
	if marker:
		return marker.global_position

	return main_ref.player_spawn.global_position


func _validate_world_state(room_data: RoomData, room_id: String) -> bool:
	# Integração preparada para o WorldStateManager: nesta fase o sistema
	# ainda não existe por completo, então o loader só consulta flags de
	# gate/permissão em um formato estável para não criar acoplamento.
	var room_locked: bool = WorldStateManager.get_flag("room_%s_locked" % room_id, false)
	var room_blocked: bool = WorldStateManager.get_flag("room_%s_blocked" % room_id, false)
	var connection_unlocked: bool = WorldStateManager.get_flag("room_%s_connection_open" % room_id, true)
	if room_locked or room_blocked or not connection_unlocked:
		return false

	var checkpoint_state: bool = WorldStateManager.get_flag("checkpoint_%s_active" % room_data.checkpoint, true)
	if not checkpoint_state and room_data.checkpoint != "":
		Signals.world_state_changed.emit("checkpoint_%s_active" % room_data.checkpoint, true)
	return true