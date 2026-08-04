extends Node2D
class_name InteractableObject
## InteractableObject
## -----------------------------------------------------------------------
## Contrato base para objetos interativos do mundo. A intenção desta
## fundação é manter um conjunto mínimo de hooks herdados por futuras
## portas, NPCs, forjas, checkpoints e outros pontos de interação.
##
## A classe não conhece Player, inventário, save, áudio ou diálogo.
## Ela apenas define o contrato de aceitação, geração de resultado e
## exposição de informação básica para futuros objetos concretos.
## -----------------------------------------------------------------------

@export var interactable_id: String = "interactable_default"
@export var display_name: String = "Interactable"
@export var interaction_hint: String = "Interact"
@export var is_available: bool = true
@export var interaction_metadata: Dictionary = {}


func _ready() -> void:
	_connect_signals()


func _exit_tree() -> void:
	_disconnect_signals()


func _connect_signals() -> void:
	if not Signals.interaction_requested.is_connected(_on_interaction_requested):
		Signals.interaction_requested.connect(_on_interaction_requested)


func _disconnect_signals() -> void:
	if Signals.interaction_requested.is_connected(_on_interaction_requested):
		Signals.interaction_requested.disconnect(_on_interaction_requested)


func _on_interaction_requested(target_id: String, source_id: String, context: Dictionary) -> void:
	if target_id != interactable_id:
		return

	if not can_accept_interaction(source_id, context):
		_emit_failure(source_id, "unavailable")
		return

	var result: InteractionData = build_interaction_result(source_id, context)
	if result.status == "success":
		_emit_completion(result)
		return

	_emit_failure(source_id, result.reason)


func can_accept_interaction(source_id: String, context: Dictionary = {}) -> bool:
	return false


func build_interaction_result(source_id: String, context: Dictionary = {}) -> InteractionData:
	return InteractionData.failure(
		interactable_id,
		source_id,
		"interaction_not_implemented",
		context,
		get_interaction_metadata()
	)


func get_interaction_metadata() -> Dictionary:
	return interaction_metadata.duplicate(true)


func get_interaction_summary() -> Dictionary:
	return {
		"interactable_id": interactable_id,
		"display_name": display_name,
		"interaction_hint": interaction_hint,
		"is_available": is_available,
		"metadata": get_interaction_metadata()
	}


func set_available(value: bool) -> void:
	is_available = value


func set_metadata(value: Dictionary) -> void:
	interaction_metadata = value.duplicate(true)


func _emit_completion(result: InteractionData) -> void:
	Signals.interaction_completed.emit(result.interactable_id, result.source_id, result.status)


func _emit_failure(source_id: String, reason: String = "unknown") -> void:
	Signals.interaction_failed.emit(interactable_id, source_id, reason)
