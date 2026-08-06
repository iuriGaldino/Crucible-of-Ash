extends PlayerState
class_name JumpState
## JumpState
## -----------------------------------------------------------------------
## Estado aéreo de subida. O componente de movimento continua responsável
## pela aplicação da física; o estado apenas decide que a intenção agora é
## de salto / subida e quando trocar para queda.
## -----------------------------------------------------------------------

func _init() -> void:
	state_name = "Jump"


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
	if player.velocity.y >= 0.0:
		return "Fall"
	return ""
