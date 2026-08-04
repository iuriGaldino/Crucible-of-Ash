extends Node
class_name DodgeComponent
## DodgeComponent
## -----------------------------------------------------------------------
## Fundação passiva do sistema de esquiva.
## Mantém a lógica de cooldown, duração e janela futura de invulnerabilidade
## sem tocar em physics, input ou animação.
## -----------------------------------------------------------------------

var player_ref: CharacterBody2D = null

var dodge_duration: float = 0.18
var dodge_cooldown: float = 0.45
var invulnerability_window: float = 0.12
var dodge_cost: float = 15.0

var dodge_timer: float = 0.0
var cooldown_timer: float = 0.0
var is_dodging: bool = false
var requested_direction: Vector2 = Vector2.ZERO
var request_pending: bool = false


func configure(root_player: CharacterBody2D) -> void:
	player_ref = root_player
	if not Signals.stamina_consumption_result.is_connected(_on_stamina_consumption_result):
		Signals.stamina_consumption_result.connect(_on_stamina_consumption_result)


func request_dodge(direction: Vector2 = Vector2.ZERO) -> void:
	if is_dodging:
		Signals.dodge_failed.emit("active")
		return

	if cooldown_timer > 0.0:
		Signals.dodge_failed.emit("cooldown")
		return

	request_pending = true
	requested_direction = direction.normalized()
	Signals.stamina_consumption_requested.emit(dodge_cost)


func _on_stamina_consumption_result(approved: bool, amount: float, current_stamina: float, max_stamina: float) -> void:
	if not request_pending:
		return

	request_pending = false
	if not approved:
		Signals.dodge_failed.emit("stamina")
		return

	is_dodging = true
	dodge_timer = dodge_duration
	cooldown_timer = dodge_cooldown
	Signals.dodge_started.emit(requested_direction)


func process(delta: float) -> void:
	if is_dodging:
		dodge_timer -= delta
		if dodge_timer <= 0.0:
			is_dodging = false
			Signals.dodge_finished.emit()

	if cooldown_timer > 0.0:
		cooldown_timer -= delta


func get_state() -> Dictionary:
	return {
		"is_dodging": is_dodging,
		"dodge_timer": dodge_timer,
		"cooldown_timer": cooldown_timer,
		"invulnerability_window": invulnerability_window,
		"requested_direction": requested_direction,
	}
