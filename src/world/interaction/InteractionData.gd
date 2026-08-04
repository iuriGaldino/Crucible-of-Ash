extends RefCounted
class_name InteractionData
## InteractionData
## -----------------------------------------------------------------------
## Estrutura leve de transporte para resultados de interação.
## Mantém a informação útil para UI e futuras regras de mundo sem
## acoplar o Player a tipos específicos de objeto.
## -----------------------------------------------------------------------

var interactable_id: String = ""
var source_id: String = ""
var status: String = "idle"
var reason: String = ""
var context: Dictionary = {}
var metadata: Dictionary = {}


func _init(
	interactable_id: String = "",
	source_id: String = "",
	status: String = "idle",
	reason: String = "",
	context: Dictionary = {},
	metadata: Dictionary = {}
) -> void:
	self.interactable_id = interactable_id
	self.source_id = source_id
	self.status = status
	self.reason = reason
	self.context = context
	self.metadata = metadata


static func success(
	interactable_id: String,
	source_id: String,
	context: Dictionary = {},
	metadata: Dictionary = {}
) -> InteractionData:
	return InteractionData.new(
		interactable_id,
		source_id,
		"success",
		"",
		context,
		metadata
	)


static func failure(
	interactable_id: String,
	source_id: String,
	reason: String = "unknown",
	context: Dictionary = {},
	metadata: Dictionary = {}
) -> InteractionData:
	return InteractionData.new(
		interactable_id,
		source_id,
		"failed",
		reason,
		context,
		metadata
	)


func to_dictionary() -> Dictionary:
	return {
		"interactable_id": interactable_id,
		"source_id": source_id,
		"status": status,
		"reason": reason,
		"context": context,
		"metadata": metadata
	}
