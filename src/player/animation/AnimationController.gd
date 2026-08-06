extends Node
class_name AnimationController
## AnimationController
## -----------------------------------------------------------------------
## Camada visual isolada do Player.
## Esta classe apenas interpreta eventos vindos de Signals e decide o
## estado visual correspondente. Nenhum componente de gameplay deve chamar
## animação diretamente.
## -----------------------------------------------------------------------

var player_ref: CharacterBody2D = null
var current_visual_state: String = "idle"

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func configure(root_player: CharacterBody2D) -> void:
	player_ref = root_player
	_connect_signals()
	_apply_visual_state("idle")


func _connect_signals() -> void:
	if not Signals.player_state_changed.is_connected(_on_player_state_changed):
		Signals.player_state_changed.connect(_on_player_state_changed)
	if not Signals.player_moved.is_connected(_on_player_moved):
		Signals.player_moved.connect(_on_player_moved)
	if not Signals.player_jumped.is_connected(_on_player_jumped):
		Signals.player_jumped.connect(_on_player_jumped)


func _on_player_state_changed(old_state: String, new_state: String) -> void:
	var visual_state: String = _map_state_to_visual(new_state)
	_apply_visual_state(visual_state)


func _on_player_jumped() -> void:
	_apply_visual_state("jump")


func _on_player_moved(_position: Vector2) -> void:
	if player_ref == null:
		return

	if absf(player_ref.velocity.x) > 0.0 and current_visual_state != "jump" and current_visual_state != "fall" and current_visual_state != "hurt":
		_apply_visual_state("run")
	elif absf(player_ref.velocity.x) <= 0.0 and current_visual_state == "run":
		_apply_visual_state("idle")


func _map_state_to_visual(state_name: String) -> String:
	match state_name:
		"Idle":
			return "idle"
		"Run":
			return "run"
		"Jump":
			return "jump"
		"Fall":
			return "fall"
		"Hurt":
			return "hurt"
		_:
			return current_visual_state


func _apply_visual_state(visual_state: String) -> void:
	if visual_state == "":
		return

	current_visual_state = visual_state
	if animation_player and animation_player.has_animation(visual_state):
		animation_player.play(visual_state)
