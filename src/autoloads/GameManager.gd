extends Node
## GameManager
## -----------------------------------------------------------------------
## Autoload responsável pelo ESTADO GERAL DA PARTIDA em execução.
## Não lida com persistência em disco (isso é o SaveManager) nem com
## flags permanentes do mundo (isso é o WorldStateManager).
##
## Responsabilidades:
##   - Saber se o jogo está pausado.
##   - Guardar referência da sala atual (setada pelo RoomLoader).
##   - Orquestrar o fluxo de morte/respawn do player.
##
## Não declara sinais próprios: toda notificação passa pelo barramento
## central em Signals.gd (Event Bus Pattern), evitando que outros
## sistemas precisem se conectar diretamente ao GameManager.
## -----------------------------------------------------------------------

## Referência à sala atualmente carregada. Setada pelo RoomLoader (Etapa 5).
var current_room: Node = null

## Referência ao nó do Player em cena. Setada quando o Player entra em _ready().
var player_ref: Node = null

## Estado de pausa do jogo (menus, inventário, etc. usam isso).
var is_paused: bool = false:
	set(value):
		is_paused = value
		get_tree().paused = value
		Signals.game_paused_changed.emit(value)


func _ready() -> void:
	# GameManager deve processar mesmo com o jogo pausado
	# (para poder despausar via menu, por exemplo).
	process_mode = Node.PROCESS_MODE_ALWAYS


## Chamado pelo HealthComponent do player quando o HP chega a zero.
func on_player_died() -> void:
	Signals.player_died.emit()
	# TODO (Fase 3+): disparar animação de morte, tela de "cinzas",
	# e chamar respawn_player() após delay controlado pela Bible.


## Move o player para a posição do último checkpoint ativo e reemite sinal.
## O checkpoint em si (posição, sala) é resolvido pelo CheckpointSystem (Fase 3).
func respawn_player(checkpoint_position: Vector2) -> void:
	if player_ref:
		player_ref.global_position = checkpoint_position
	Signals.player_respawned.emit(checkpoint_position)


## Alterna pausa (usado por menu de pausa / inventário).
func toggle_pause() -> void:
	is_paused = not is_paused
