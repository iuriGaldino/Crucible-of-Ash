extends Node
class_name HealthComponent
## HealthComponent
## -----------------------------------------------------------------------
## Base mínima de vida do Player. Não implementa cura, knockback ou dano
## complexo ainda — apenas o estado e a emissão de eventos de ciclo.
## -----------------------------------------------------------------------

var max_health: float = 100.0
var current_health: float = 100.0


func reset_health() -> void:
	current_health = max_health
	Signals.player_health_changed.emit(current_health, max_health)
	Signals.health_changed.emit(current_health, max_health)


func take_damage(amount: float) -> void:
	current_health = max(0.0, current_health - amount)
	Signals.player_health_changed.emit(current_health, max_health)
	Signals.health_changed.emit(current_health, max_health)
	if current_health <= 0.0:
		Signals.player_died.emit()


func set_max_health(new_value: float) -> void:
	max_health = maxf(new_value, 1.0)
	current_health = minf(current_health, max_health)
	Signals.player_health_changed.emit(current_health, max_health)
	Signals.health_changed.emit(current_health, max_health)
