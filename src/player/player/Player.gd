extends CharacterBody2D
class_name Player
## Player
## -----------------------------------------------------------------------
## Nó principal do protagonista. Nesta etapa, a responsabilidade do Player é
## apenas coordenar componentes, expor referências e responder ao spawn
## pedido pelo RoomLoader via Signals.
## -----------------------------------------------------------------------

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_controller: AnimationController = $AnimationController
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var components: Node = $Components
@onready var movement_component: MovementComponent = $Components/MovementComponent
@onready var health_component: HealthComponent = $Components/HealthComponent
@onready var stamina_component: StaminaComponent = $Components/StaminaComponent
@onready var interaction_component: InteractionComponent = $Components/InteractionComponent
@onready var interaction_area_sensor: InteractionAreaSensor = $Components/InteractionComponent/InteractionArea
@onready var interaction_detector: InteractionDetector = $Components/InteractionComponent/InteractionDetector
@onready var audio_component: PlayerAudioComponent = $Components/PlayerAudioComponent
@onready var dodge_component: DodgeComponent = $Components/DodgeComponent
@onready var iron_fatigue_component: IronFatigueComponent = $Components/IronFatigueComponent
@onready var camera: Camera2D = $Camera2D
@onready var state_machine: PlayerStateMachine = $PlayerStateMachine

var spawn_position: Vector2 = Vector2.ZERO
var current_spawn_id: String = "default"
var current_room_id: String = ""


func _ready() -> void:
	GameManager.player_ref = self
	Signals.player_spawn_requested.connect(_on_player_spawn_requested)
	add_to_group("player")

	if camera:
		camera.enabled = true
		camera.make_current()
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 6.0

	if movement_component:
		movement_component.configure(self)

	if animation_controller:
		animation_controller.configure(self)

	if health_component:
		health_component.reset_health()

	if stamina_component:
		stamina_component.reset_stamina()

	if audio_component:
		audio_component.configure(self)

	if interaction_component:
		interaction_component.configure(self)

	if interaction_detector and interaction_component:
		interaction_detector.configure(interaction_component)

	if interaction_area_sensor and interaction_detector:
		interaction_area_sensor.configure(interaction_detector)

	if dodge_component:
		dodge_component.configure(self)

	if iron_fatigue_component:
		iron_fatigue_component.configure()

	if state_machine:
		state_machine.configure(self)

	# Posição inicial padrão, segura para salas sem save.
	global_position = Vector2(960, 540)


func _physics_process(delta: float) -> void:
	if dodge_component:
		dodge_component.process(delta)

	if state_machine:
		state_machine.handle_input()
		state_machine.physics_process(delta)

	if movement_component:
		var velocity_result: Vector2 = movement_component.process(self, delta)
		velocity = velocity_result
		move_and_slide()

	if InputManager.is_just_pressed("interact") and interaction_detector and interaction_component:
		var target_id: String = interaction_detector.get_current_target_id()
		interaction_component.request_interaction(target_id, {})

	if velocity.x != 0.0:
		Signals.player_moved.emit(global_position)


func _on_player_spawn_requested(spawn_position_: Vector2, spawn_id: String, room_id: String) -> void:
	spawn_position = spawn_position_
	current_spawn_id = spawn_id
	current_room_id = room_id
	global_position = spawn_position
	Signals.player_spawned.emit(spawn_position, spawn_id, room_id)
