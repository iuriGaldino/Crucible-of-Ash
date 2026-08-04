extends Node
class_name PlayerAudioComponent
## PlayerAudioComponent
## -----------------------------------------------------------------------
## Integração mínima de áudio do Player. Ainda não instancia sons, apenas
## responde a eventos de mundo pelo barramento central para manter a
## arquitetura desacoplada.
## -----------------------------------------------------------------------

var player_ref: Node = null


func configure(root_player: Node) -> void:
	player_ref = root_player
	Signals.player_moved.connect(_on_player_moved)
	Signals.player_jumped.connect(_on_player_jumped)


func _on_player_moved(_position: Vector2) -> void:
	# Preparado para futuro: passos, dano, fadiga, Relíquias.
	pass


func _on_player_jumped() -> void:
	# Preparado para futuro: SFX de salto, feedback de impacto, etc.
	pass
