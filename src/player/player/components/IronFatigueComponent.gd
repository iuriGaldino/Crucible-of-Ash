extends Node
class_name IronFatigueComponent
## IronFatigueComponent
## -----------------------------------------------------------------------
## Fundação passiva da Fadiga de Ferro.
## Mantém apenas estado interno e emissões de evento, sem tocar em combate,
## visual, input ou gameplay global direto.
## -----------------------------------------------------------------------

var current_fatigue: float = 0.0
var max_fatigue: float = GameConstants.IRON_FATIGUE_MAX

var fatigue_threshold_light: float = GameConstants.IRON_FATIGUE_THRESHOLD_LIGHT
var fatigue_threshold_heavy: float = GameConstants.IRON_FATIGUE_THRESHOLD_HEAVY


func configure() -> void:
	Signals.fatigue_changed.emit(current_fatigue, current_fatigue)
	Signals.fatigue_threshold_crossed.emit("idle")


func add_fatigue(amount: float) -> void:
	var previous_value: float = current_fatigue
	current_fatigue = clampf(current_fatigue + amount, 0.0, max_fatigue)
	Signals.fatigue_changed.emit(current_fatigue, previous_value)
	_check_thresholds()


func remove_fatigue(amount: float) -> void:
	var previous_value: float = current_fatigue
	current_fatigue = clampf(current_fatigue - amount, 0.0, max_fatigue)
	Signals.fatigue_changed.emit(current_fatigue, previous_value)
	_check_thresholds()


func reset_fatigue() -> void:
	var previous_value: float = current_fatigue
	current_fatigue = 0.0
	Signals.fatigue_changed.emit(current_fatigue, previous_value)
	_check_thresholds()


func _check_thresholds() -> void:
	if current_fatigue >= fatigue_threshold_heavy:
		Signals.fatigue_threshold_crossed.emit("heavy")
	elif current_fatigue >= fatigue_threshold_light:
		Signals.fatigue_threshold_crossed.emit("light")
