extends Node
class_name MovementComponent
## MovementComponent
## -----------------------------------------------------------------------
## Componente responsável pela base de locomoção do Player.
## Usa somente InputManager para obter entrada e prepara a estrutura para
## futuras penalidades e estados negativos.
## -----------------------------------------------------------------------

var facing_direction: int = 1
var move_speed: float = GameConstants.PLAYER_MOVE_SPEED_MAX
var acceleration: float = GameConstants.PLAYER_ACCELERATION_MAX
var deceleration: float = GameConstants.PLAYER_ACCELERATION_MIN

var player_ref: CharacterBody2D = null


func configure(root_player: CharacterBody2D) -> void:
	player_ref = root_player


func process(player: CharacterBody2D, delta: float) -> Vector2:
	if player == null:
		return Vector2.ZERO

	var input_axis: float = InputManager.get_movement_axis()
	var target_speed: float = input_axis * move_speed
	var current_speed: float = player.velocity.x

	if input_axis != 0.0:
		current_speed = move_toward(current_speed, target_speed, acceleration * delta)
		facing_direction = 1 if input_axis > 0 else -1
	else:
		current_speed = move_toward(current_speed, 0.0, deceleration * delta)

	if not player.is_on_floor():
		player.velocity.y += GameConstants.DEFAULT_GRAVITY * delta
	else:
		if player.velocity.y > 0.0:
			player.velocity.y = 0.0

	if InputManager.is_action_just_pressed("jump") and player.is_on_floor():
		player.velocity.y = GameConstants.PLAYER_JUMP_VELOCITY_MIN
		Signals.player_jumped.emit()

	player.scale.x = 1.0 if facing_direction > 0 else -1.0
	player.velocity.x = current_speed
	Signals.player_moved.emit(player.global_position)
	return player.velocity
