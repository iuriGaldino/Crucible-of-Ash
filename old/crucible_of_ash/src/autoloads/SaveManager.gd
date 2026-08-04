extends Node
## SaveManager
## -----------------------------------------------------------------------
## Autoload responsável por SALVAR e CARREGAR o progresso em disco.
##
## Nesta etapa (Fase 1) o SaveManager é um ESQUELETO funcional: já grava
## e lê um arquivo JSON real, mas o schema de dados (stats do player,
## relíquias equipadas, sala atual, etc.) será expandido na Fase 4,
## quando os sistemas de Relíquia, Forja e Fadiga existirem.
##
## Depende de: WorldStateManager (para persistir as flags do mundo).
## -----------------------------------------------------------------------

signal save_completed
signal load_completed(data: Dictionary)

const SAVE_DIR: String = "user://saves/"
const SAVE_FILE_NAME: String = "slot_1.save"


func _ready() -> void:
	# Garante que a pasta de saves existe antes da primeira gravação.
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)


## Monta o pacote de dados atual e grava em disco como JSON.
## O schema abaixo é o MÍNIMO viável da Fase 1; será estendido depois
## com: player_stats, equipped_relics, iron_fatigue_level, etc.
func save_game(slot_name: String = SAVE_FILE_NAME) -> void:
	var save_data: Dictionary = {
		"version": 1,
		"world_state": WorldStateManager.get_full_state(),
		"player": {
			"position": _get_player_position(),
			# TODO (Fase 4): health, stamina, relics, fatigue_level.
		},
	}

	var path: String = SAVE_DIR + slot_name
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: falha ao abrir arquivo para escrita: %s" % path)
		return

	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()
	save_completed.emit()


## Lê o arquivo de save do slot informado e aplica o estado ao jogo.
func load_game(slot_name: String = SAVE_FILE_NAME) -> void:
	var path: String = SAVE_DIR + slot_name
	if not FileAccess.file_exists(path):
		push_warning("SaveManager: nenhum save encontrado em %s" % path)
		return

	var file := FileAccess.open(path, FileAccess.READ)
	var raw_text: String = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(raw_text)
	if parsed == null:
		push_error("SaveManager: save corrompido ou inválido: %s" % path)
		return

	var save_data: Dictionary = parsed

	if save_data.has("world_state"):
		WorldStateManager.load_full_state(save_data["world_state"])

	if save_data.has("player") and GameManager.player_ref:
		var pos_array: Array = save_data["player"].get("position", [0, 0])
		GameManager.player_ref.global_position = Vector2(pos_array[0], pos_array[1])

	load_completed.emit(save_data)


## Verifica rapidamente se existe progresso salvo (usado no menu principal
## para habilitar/desabilitar "Continuar").
func has_save(slot_name: String = SAVE_FILE_NAME) -> bool:
	return FileAccess.file_exists(SAVE_DIR + slot_name)


func _get_player_position() -> Array:
	if GameManager.player_ref:
		var pos: Vector2 = GameManager.player_ref.global_position
		return [pos.x, pos.y]
	return [0, 0]
