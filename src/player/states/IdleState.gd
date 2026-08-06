extends PlayerState
class_name IdleState
## IdleState
## -----------------------------------------------------------------------
## Estado ocioso: aguarda ação e transita rapidamente para Run ou Jump.
## Não usa Input diretamente; apenas consulta o estado do Player e o dado
## de movimento no componente.
## -----------------------------------------------------------------------

func _init() -> void:
	state_name = "Idle"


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
	var movement_axis: float = InputManager.get_movement_axis()
	if absf(movement_axis) > 0.0:
		return "Run"
	if InputManager.is_action_just_pressed("jump"):
		return "Jump"
	return ""
