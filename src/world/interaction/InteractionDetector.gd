extends Node2D
class_name InteractionDetector
## InteractionDetector
## -----------------------------------------------------------------------
## Camada de percepção responsável apenas por identificar candidatos de
## interação e encaminhar o alvo atual para o InteractionComponent.
##
## A decisão final da interação continua sendo feita pelo contrato do
## objeto interativo via Signals. Este detector não conhece portas,
## NPCs, save, RoomLoader, Player ou qualquer sistema global.
## -----------------------------------------------------------------------

var interaction_component: InteractionComponent = null
var current_target: Node = null
var candidates: Array[Node] = []


func configure(component: InteractionComponent) -> void:
	interaction_component = component


func register_candidate(target: Node) -> void:
	if target == null:
		return
	if not _is_interactable_target(target):
		return
	if candidates.has(target):
		return

	candidates.append(target)
	_update_current_target()


func unregister_candidate(target: Node) -> void:
	if target == null:
		return
	if candidates.has(target):
		candidates.erase(target)
	if current_target == target:
		current_target = null
		_update_current_target()


func clear_candidates() -> void:
	candidates.clear()
	current_target = null


func get_current_target() -> Node:
	return current_target


func get_current_target_id() -> String:
	if current_target == null:
		return ""
	if current_target.has_method("get_interaction_summary"):
		var summary: Dictionary = current_target.get_interaction_summary()
		if summary.has("interactable_id"):
			return String(summary["interactable_id"])
	return ""


func get_state() -> Dictionary:
	return {
		"current_target_id": get_current_target_id(),
		"candidate_count": candidates.size(),
		"has_component": interaction_component != null
	}


func _is_interactable_target(target: Node) -> bool:
	if target == null:
		return false
	if not target.has_method("get_interaction_summary"):
		return false
	if not target.has_method("can_accept_interaction"):
		return false
	if not target.has_method("build_interaction_result"):
		return false
	return true


func _update_current_target() -> void:
	if candidates.is_empty():
		current_target = null
		return

	var next_target: Node = candidates[0]
	if current_target != next_target:
		current_target = next_target


## Solicita a interação com o alvo atual, se houver um. Não é chamado
## automaticamente por mudança de candidato — precisa ser invocado
## explicitamente por quem lê o input (Player), mantendo a percepção
## (candidatos/alvo atual) separada do gatilho de interação.
func request_interaction() -> void:
	if interaction_component == null:
		return
	if current_target == null:
		return
	interaction_component.request_interaction(get_current_target_id(), {})
