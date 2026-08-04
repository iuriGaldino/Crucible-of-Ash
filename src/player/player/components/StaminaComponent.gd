extends Node
class_name StaminaComponent
## StaminaComponent
## -----------------------------------------------------------------------
## Fundação do recurso de stamina do Player. Ainda sem custo de ação, sem
## dodge/attack e sem consumo avançado. Apenas estado base e sinal.
## -----------------------------------------------------------------------

var max_stamina: float = 100.0
var current_stamina: float = 100.0
var regeneration_rate: float = 12.5


func _ready() -> void:
	Signals.stamina_consumption_requested.connect(_on_stamina_consumption_requested)


func reset_stamina() -> void:
	current_stamina = max_stamina
	Signals.player_stamina_changed.emit(current_stamina, max_stamina)
	Signals.stamina_changed.emit(current_stamina, max_stamina)


func consume(amount: float) -> void:
	current_stamina = max(0.0, current_stamina - amount)
	Signals.player_stamina_changed.emit(current_stamina, max_stamina)
	Signals.stamina_changed.emit(current_stamina, max_stamina)


func can_consume(amount: float) -> bool:
	return current_stamina >= amount


func _on_stamina_consumption_requested(amount: float) -> void:
	if not can_consume(amount):
		Signals.stamina_consumption_result.emit(false, amount, current_stamina, max_stamina)
		return

	consume(amount)
	Signals.stamina_consumption_result.emit(true, amount, current_stamina, max_stamina)


func regenerate(delta: float) -> void:
	current_stamina = min(max_stamina, current_stamina + regeneration_rate * delta)
	Signals.player_stamina_changed.emit(current_stamina, max_stamina)
	Signals.stamina_changed.emit(current_stamina, max_stamina)
