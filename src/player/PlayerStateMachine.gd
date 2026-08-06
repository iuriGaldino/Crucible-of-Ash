extends Node
class_name PlayerStateMachine
## PlayerStateMachine
## -----------------------------------------------------------------------
## Controla o estado atual do Player e troca o comportamento conforme o
## fluxo de sinais e da lógica de transição do estado ativo.
## -----------------------------------------------------------------------

var player: CharacterBody2D = null
var current_state: PlayerState = null
var states: Dictionary = {}


func configure(root_player: CharacterBody2D) -> void:
	player = root_player
	states = {
		"Idle": IdleState.new(),
		"Run": RunState.new(),
		"Jump": JumpState.new(),
		"Fall": FallState.new(),
		"Hurt": HurtState.new(),
	}

	for state_key in states.keys():
		var state: PlayerState = states[state_key]
		state.player = player
		state.state_machine = self

	change_state("Idle")


func change_state(state_name: String) -> void:
	if not states.has(state_name):
		push_warning("PlayerStateMachine: estado desconhecido '%s'." % state_name)
		return

	if current_state and current_state.state_name == state_name:
		return

	var previous_state_name: String = ""
	if current_state:
		previous_state_name = current_state.state_name
		current_state.exit()

	var new_state: PlayerState = states[state_name]
	current_state = new_state
	current_state.enter()
	Signals.player_state_changed.emit(previous_state_name, current_state.state_name)


func physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func handle_input() -> void:
	if current_state:
		current_state.handle_input()
