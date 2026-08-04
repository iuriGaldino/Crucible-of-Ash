extends Node
class_name InteractionComponent
## InteractionComponent
## -----------------------------------------------------------------------
## Fundação passiva para interações futuras com NPCs, portas, forjas,
## objetos e outros pontos do mundo. Nesta etapa o componente apenas
## registra o contexto de interação e emite eventos no barramento para que
## o sistema responsável resolva o resultado no mundo.
## -----------------------------------------------------------------------

var interaction_radius: float = 64.0
var player_ref: Node = null
var current_target_id: String = ""
var last_context: Dictionary = {}

@onready var detector: InteractionDetector = $InteractionDetector


func configure(root_player: Node) -> void:
	player_ref = root_player
	if detector:
		detector.configure(self)


func trigger_active_interaction() -> void:
	if current_target_id != "":
		request_interaction(current_target_id, {})


func request_interaction(interactable_id: String, context: Dictionary = {}) -> void:
	current_target_id = interactable_id
	last_context = context
	Signals.interaction_requested.emit(interactable_id, player_ref.name if player_ref else "player", context)


func complete_interaction(status: String = "success") -> void:
	Signals.interaction_completed.emit(current_target_id, player_ref.name if player_ref else "player", status)


func fail_interaction(reason: String = "unknown") -> void:
	Signals.interaction_failed.emit(current_target_id, player_ref.name if player_ref else "player", reason)


func get_state() -> Dictionary:
	return {
		"interaction_radius": interaction_radius,
		"current_target_id": current_target_id,
		"last_context": last_context,
	}


func _ready() -> void:
	if player_ref:
		pass
