extends PlayerState
class_name HurtState
## HurtState
## -----------------------------------------------------------------------
## Estado de dano/impacto. Aplica travamento temporário e invulnerabilidade
## futura sem antecipar combate ou sistemas de dano completos.
## -----------------------------------------------------------------------

var hurt_timer: float = 0.15

func _init() -> void:
	state_name = "Hurt"


func enter() -> void:
	pass


func exit() -> void:
	pass


func physics_update(delta: float) -> void:
	hurt_timer -= delta
	if hurt_timer <= 0.0:
		state_machine.change_state("Idle")


func handle_input() -> void:
	pass


func check_transitions() -> String:
	return ""
