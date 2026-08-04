extends RefCounted
class_name RoomTransition
## RoomTransition
## -----------------------------------------------------------------------
## Registro leve de uma transição entre salas. É o objeto de transporte
## para a regra de comunicação: o RoomLoader emite sinais e uma transição
## precisa apenas descrever de onde para onde a mudança acontece.
## -----------------------------------------------------------------------

var transition_id: String = ""
var from_room: String = ""
var to_room: String = ""
var direction: String = ""
var spawn_from: String = "default"
var spawn_to: String = "default"


func _init(
	p_from_room: String = "",
	p_to_room: String = "",
	p_direction: String = "",
	p_spawn_from: String = "default",
	p_spawn_to: String = "default"
) -> void:
	from_room = p_from_room
	to_room = p_to_room
	direction = p_direction
	spawn_from = p_spawn_from
	spawn_to = p_spawn_to
	transition_id = "%s_%s_%s" % [from_room, direction, to_room]


func to_dictionary() -> Dictionary:
	return {
		"transition_id": transition_id,
		"from_room": from_room,
		"to_room": to_room,
		"direction": direction,
		"spawn_from": spawn_from,
		"spawn_to": spawn_to,
	}
