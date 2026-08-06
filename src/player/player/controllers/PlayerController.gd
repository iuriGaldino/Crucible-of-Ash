extends Node
class_name PlayerController
## PlayerController
## -----------------------------------------------------------------------
## Controller principal do Player. Nesta etapa coordena a física de
## movimento e mantém o acoplamento entre o CharacterBody2D e os
## componentes de movimento/estado.
## -----------------------------------------------------------------------

var player: CharacterBody2D = null
@onready var movement_component: MovementComponent = $"../Components/MovementComponent"
@onready var state_machine: PlayerStateMachine = $"../PlayerStateMachine"


func configure(root_player: CharacterBody2D) -> void:
	player = root_player


func _physics_process(delta: float) -> void:
	if player == null:
		return

	if state_machine:
		state_machine.handle_input()
		state_machine.physics_process(delta)

	var velocity_result: Vector2 = movement_component.process(player, delta)
	player.velocity = velocity_result
	player.move_and_slide()

	if player.velocity.x != 0.0:
		Signals.player_moved.emit(player.global_position)
