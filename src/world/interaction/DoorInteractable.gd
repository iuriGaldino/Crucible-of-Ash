extends InteractableObject
class_name DoorInteractable
## DoorInteractable
## -----------------------------------------------------------------------
## Primeiro consumidor concreto do contrato de interação.
## Esta implementação mantém a porta apenas como um objeto interativo
## com respostas estruturadas e metadata básica para futura integração
## com RoomLoader, transição de cena, ou outros sistemas do mundo.
##
## Não implementa abertura, transição, save, áudio ou cutscene.
## -----------------------------------------------------------------------

@export var door_name: String = "Door"
@export var door_locked: bool = false
@export var door_requirements: Dictionary = {}


func _ready() -> void:
	if interactable_id == "interactable_default":
		interactable_id = "door_default"
	if display_name == "Interactable":
		display_name = door_name
	if interaction_hint == "Interact":
		interaction_hint = "Open"
	interaction_metadata = {
		"kind": "door",
		"locked": door_locked,
		"requirements": door_requirements.duplicate(true)
	}
	_connect_signals()


func can_accept_interaction(source_id: String, context: Dictionary = {}) -> bool:
	if not is_available:
		return false
	if door_locked:
		return false
	return true


func build_interaction_result(source_id: String, context: Dictionary = {}) -> InteractionData:
	if not can_accept_interaction(source_id, context):
		return InteractionData.failure(
			interactable_id,
			source_id,
			"locked",
			context,
			get_interaction_metadata()
		)

	return InteractionData.success(
		interactable_id,
		source_id,
		context,
		get_interaction_metadata()
	)


func get_interaction_summary() -> Dictionary:
	return {
		"interactable_id": interactable_id,
		"display_name": display_name,
		"interaction_hint": interaction_hint,
		"is_available": is_available,
		"metadata": get_interaction_metadata(),
		"door_locked": door_locked,
		"door_requirements": door_requirements.duplicate(true)
	}
