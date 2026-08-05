extends Area2D
class_name InteractionAreaSensor
## InteractionAreaSensor
## -----------------------------------------------------------------------
## Adaptador físico entre o motor de colisão do Godot e o InteractionDetector.
##
## Responsabilidade única: traduzir os sinais nativos de Area2D
## (area_entered/area_exited) em chamadas de register_candidate() /
## unregister_candidate() no InteractionDetector configurado.
##
## Este sensor NÃO decide qual é o alvo atual, NÃO conhece
## InteractionComponent, InteractableObject, DoorInteractable ou qualquer
## sistema de mundo — apenas entrega candidatos brutos ao detector.
## InteractionDetector.gd permanece inalterado e continua agnóstico de física.
##
## Convenção assumida: a Area2D de detecção de um InteractableObject deve
## ser filha DIRETA do próprio InteractableObject, na camada
## GameConstants.LAYER_INTERACTABLE. Isso permite resolver a Area2D
## detectada de volta ao nó lógico via get_parent(), sem acoplar este
## sensor a nenhum tipo concreto de objeto de mundo.
## -----------------------------------------------------------------------

var _detector: InteractionDetector = null


func configure(detector: InteractionDetector) -> void:
	_detector = detector


func _ready() -> void:
	# Só precisa detectar objetos interativos — não precisa ser detectado
	# por ninguém (portas não "procuram" o player, o player procura portas).
	collision_layer = 0
	collision_mask = 1 << (GameConstants.LAYER_INTERACTABLE - 1)

	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
	if not area_exited.is_connected(_on_area_exited):
		area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area2D) -> void:
	if _detector == null:
		return
	_detector.register_candidate(area.get_parent())


func _on_area_exited(area: Area2D) -> void:
	if _detector == null:
		return
	_detector.unregister_candidate(area.get_parent())
