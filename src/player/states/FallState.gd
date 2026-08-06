extends PlayerState
class_name FallState
## FallState
## -----------------------------------------------------------------------
## Estado de queda. Mantém a lógica de transição direta de volta para o
## idle ao tocar o solo, sem depender de qualquer sistema externo.
## -----------------------------------------------------------------------

func _init() -> void:
	state_name = "Fall"


func enter() -> void:
	pass


func exit() -> void:
	pass


func physics_update(delta: float) -> void:
	var action: String = check_transitions()
	if action != "":
		state_machine.change_state(action)


func handle_input() -> void:
	pass


func check_transitions() -> String:
	if player.is_on_floor():
		return "Idle"
	return ""
