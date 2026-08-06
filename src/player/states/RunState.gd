extends PlayerState
class_name RunState
## RunState
## -----------------------------------------------------------------------
## Estado de movimento horizontal. Decide a intenção do movimento e deixa
## a física para o MovementComponent. Não executa animação diretamente.
## -----------------------------------------------------------------------

func _init() -> void:
	state_name = "Run"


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
	if absf(movement_axis) <= 0.0:
		return "Idle"
	if InputManager.is_action_just_pressed("jump"):
		return "Jump"
	if not player.is_on_floor():
		return "Fall"
	return ""
