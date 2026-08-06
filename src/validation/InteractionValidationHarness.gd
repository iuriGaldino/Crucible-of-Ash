extends Node2D
## InteractionValidationHarness
## -----------------------------------------------------------------------
## Ferramenta de diagnóstico EXCLUSIVA da cena de validação manual do
## pipeline de interação. Não faz parte do jogo em produção, não é
## referenciada por Main, RoomLoader ou qualquer outro sistema — só
## imprime no console o que acontece em cada etapa do pipeline enquanto
## esta cena é executada isoladamente no editor ("Executar Cena Atual").
##
## Escuta EXCLUSIVAMENTE Signals — não referencia Player,
## InteractionDetector, InteractionComponent, InteractableObject ou
## DoorInteractable diretamente. Não decide nada, não altera estado.
## -----------------------------------------------------------------------

func _ready() -> void:
	Signals.interaction_requested.connect(_on_interaction_requested)
	Signals.interaction_completed.connect(_on_interaction_completed)
	Signals.interaction_failed.connect(_on_interaction_failed)
	print("[Validation] Cena carregada. Ande até a porta e pressione a ação 'interact'.")


func _on_interaction_requested(interactable_id: String, source_id: String, context: Dictionary) -> void:
	print("[Validation] Signals.interaction_requested -> alvo='%s' origem='%s' contexto=%s" %
		[interactable_id, source_id, context])


func _on_interaction_completed(interactable_id: String, source_id: String, status: String) -> void:
	print("[Validation] Signals.interaction_completed -> alvo='%s' origem='%s' status='%s'" %
		[interactable_id, source_id, status])


func _on_interaction_failed(interactable_id: String, source_id: String, reason: String) -> void:
	print("[Validation] Signals.interaction_failed -> alvo='%s' origem='%s' motivo='%s'" %
		[interactable_id, source_id, reason])
