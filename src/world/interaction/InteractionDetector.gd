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


func _ready() -> void:
	var parent_node := get_parent()
	if parent_node:
		var area: Area2D = parent_node.get_node_or_null("InteractionArea")
		if area:
			if not area.area_entered.is_connected(_on_area_entered):
				area.area_entered.connect(_on_area_entered)
			if not area.area_exited.is_connected(_on_area_exited):
				area.area_exited.connect(_on_area_exited)
			if not area.body_entered.is_connected(_on_body_entered):
				area.body_entered.connect(_on_body_entered)
			if not area.body_exited.is_connected(_on_body_exited):
				area.body_exited.connect(_on_body_exited)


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


func _on_area_entered(area: Area2D) -> void:
	_handle_entered(area)


func _on_area_exited(area: Area2D) -> void:
	_handle_exited(area)


func _on_body_entered(body: Node2D) -> void:
	_handle_entered(body)


func _on_body_exited(body: Node2D) -> void:
	_handle_exited(body)


func _handle_entered(node: Node2D) -> void:
	if node == null:
		return
	var target: Node = node
	if not _is_interactable_target(target) and node.get_parent() != null:
		target = node.get_parent()

	if _is_interactable_target(target):
		register_candidate(target)


func _handle_exited(node: Node2D) -> void:
	if node == null:
		return
	var target: Node = node
	if not _is_interactable_target(target) and node.get_parent() != null:
		target = node.get_parent()

	unregister_candidate(target)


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
		if interaction_component != null:
			interaction_component.current_target_id = ""
		return

	var next_target: Node = candidates[0]
	if current_target != next_target:
		current_target = next_target
		if interaction_component != null:
			interaction_component.current_target_id = get_current_target_id()
