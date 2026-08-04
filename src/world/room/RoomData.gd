extends Resource
class_name RoomData
## RoomData
## -----------------------------------------------------------------------
## Estrutura de dados reutilizável para descrever uma sala do mundo.
## Mantém contento de gameplay e transição em um formato serializável,
## porém como Resource para permitir composição em cenas e extensão futura.
## -----------------------------------------------------------------------

@export var room_id: String = ""
@export var room_name: String = ""
@export var scene_path: String = ""
@export var connections: Dictionary = {}
@export var spawn_points: Dictionary = {}
@export var checkpoint: String = ""
@export var persistent_entities: Dictionary = {}


func _init(data: Dictionary = {}) -> void:
	if data.is_empty():
		return

	room_id = data.get("room_id", room_id)
	room_name = data.get("room_name", room_name)
	scene_path = data.get("scene_path", scene_path)
	connections = data.get("connections", connections)
	spawn_points = data.get("spawn_points", spawn_points)
	checkpoint = data.get("checkpoint", checkpoint)
	persistent_entities = data.get("persistent_entities", persistent_entities)


func to_dictionary() -> Dictionary:
	return {
		"room_id": room_id,
		"room_name": room_name,
		"scene_path": scene_path,
		"connections": connections,
		"spawn_points": spawn_points,
		"checkpoint": checkpoint,
		"persistent_entities": persistent_entities,
	}


func get_spawn_position(spawn_id: String = "default") -> Vector2:
	if spawn_points.has(spawn_id):
		var spawn_data = spawn_points[spawn_id]
		if spawn_data is Vector2:
			return spawn_data
		if spawn_data is Array and spawn_data.size() >= 2:
			return Vector2(spawn_data[0], spawn_data[1])
	return Vector2.ZERO
