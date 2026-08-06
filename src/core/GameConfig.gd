extends Node
## GameConfig
## -----------------------------------------------------------------------
## Autoload de CONFIGURAÇÕES MODIFICÁVEIS pelo jogador: áudio, gráficos,
## e o dicionário de remapeamento de controles (lido pelo InputManager).
##
## Diferente do GameConstants (imutável), este arquivo é lido/escrito em
## disco via ConfigFile e pode mudar a qualquer momento em runtime pela
## tela de Opções.
##
## Toda mudança de valor emite Signals.config_changed para que UI,
## AudioManager e InputManager reajam sem acoplamento direto.
## -----------------------------------------------------------------------

# --- Áudio (0.0 a 1.0, convertido para dB na hora de aplicar) ---
var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var voice_volume: float = 1.0

# --- Gráficos ---
var fullscreen: bool = false
var vsync_enabled: bool = true

# --- Controles ---
## Sobrescreve os bindings padrão do InputMap definidos no project.godot.
## Estrutura: { "action_name": [InputEvent, InputEvent, ...] }
## Vazio = usa os defaults do project.godot.
var custom_key_bindings: Dictionary = {}

## Preferência de dispositivo (não força, apenas prioridade de exibição
## de ícones de prompt na UI — teclado ou controller).
var preferred_device_prompt: String = "auto" # "auto" | "keyboard" | "controller"


func _ready() -> void:
	load_config()


## Aplica as configurações de áudio atuais nos Audio Buses do Godot.
## Chamado no boot e sempre que um volume muda.
func apply_audio_settings() -> void:
	_set_bus_volume("Master", master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)
	_set_bus_volume("Voice", voice_volume)


func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	_set_bus_volume("Master", master_volume)
	Signals.config_changed.emit("master_volume", master_volume)


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_set_bus_volume("Music", music_volume)
	Signals.config_changed.emit("music_volume", music_volume)


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_set_bus_volume("SFX", sfx_volume)
	Signals.config_changed.emit("sfx_volume", sfx_volume)


func set_voice_volume(value: float) -> void:
	voice_volume = clampf(value, 0.0, 1.0)
	_set_bus_volume("Voice", voice_volume)
	Signals.config_changed.emit("voice_volume", voice_volume)


func _set_bus_volume(bus_name: String, linear_value: float) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		# Bus ainda não existe no Audio Bus Layout do projeto — não é erro
		# fatal na Fase 1 (buses serão configurados manualmente no editor
		# antes da Fase 2). Evita crash.
		return
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(max(linear_value, 0.0001)))


## Persiste as configurações atuais em disco.
func save_config() -> void:
	var config: ConfigFile = ConfigFile.new()

	config.set_value("audio", "master_volume", master_volume)
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "voice_volume", voice_volume)

	config.set_value("graphics", "fullscreen", fullscreen)
	config.set_value("graphics", "vsync_enabled", vsync_enabled)

	config.set_value("input", "preferred_device_prompt", preferred_device_prompt)
	# InputEvents não serializam direto em ConfigFile de forma trivial;
	# o InputManager é responsável por converter custom_key_bindings
	# para um formato serializável antes de chamar isso (Etapa futura).

	var error: Error = config.save(GameConstants.CONFIG_FILE_PATH)
	if error != OK:
		push_error("GameConfig: falha ao salvar configurações (erro %d)" % error)


## Carrega configurações do disco. Se não existir arquivo, mantém defaults.
func load_config() -> void:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(GameConstants.CONFIG_FILE_PATH)
	if error != OK:
		# Primeiro boot ou arquivo inexistente: usa defaults e aplica.
		apply_audio_settings()
		return

	master_volume = config.get_value("audio", "master_volume", master_volume)
	music_volume = config.get_value("audio", "music_volume", music_volume)
	sfx_volume = config.get_value("audio", "sfx_volume", sfx_volume)
	voice_volume = config.get_value("audio", "voice_volume", voice_volume)

	fullscreen = config.get_value("graphics", "fullscreen", fullscreen)
	vsync_enabled = config.get_value("graphics", "vsync_enabled", vsync_enabled)

	preferred_device_prompt = config.get_value("input", "preferred_device_prompt", preferred_device_prompt)

	apply_audio_settings()
