extends Node
## AudioManager
## -----------------------------------------------------------------------
## Autoload responsável por MÚSICA, SFX e VOZES DAS RELÍQUIAS.
##
## Usa três Audio Buses separados (configurados no Godot: Master > Music,
## SFX, Voice) para permitir volumes independentes na tela de opções.
##
## Nesta etapa (Fase 1) implementamos o esqueleto de reprodução.
## A Etapa 14 (Degradação Audiovisual) vai estender este sistema para
## reagir à Fadiga de Ferro (heavy_audio_feedback), então os métodos
## já são desenhados para aceitar parâmetros de intensidade/pitch.
## -----------------------------------------------------------------------

## Player dedicado à música ambiente/tema de área (crossfade entre salas).
var _music_player: AudioStreamPlayer

## Pool simples de players para SFX (evita cortar um som que já está tocando).
var _sfx_players: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 8

## Player dedicado às vozes das Relíquias (sempre um por vez, prioridade alta).
var _voice_player: AudioStreamPlayer

var _current_music_path: String = ""


func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.bus = "Voice"
	add_child(_voice_player)

	for i in range(SFX_POOL_SIZE):
		var sfx_player: AudioStreamPlayer = AudioStreamPlayer.new()
		sfx_player.bus = "SFX"
		add_child(sfx_player)
		_sfx_players.append(sfx_player)

	# GameConfig já carregou (autoload anterior nesta ordem) — garante que
	# os buses reflitam o volume salvo do jogador desde o primeiro frame.
	GameConfig.apply_audio_settings()


## Toca uma música de área. Evita reiniciar se a mesma faixa já está tocando.
func play_music(stream: AudioStream, fade_in: bool = true) -> void:
	if stream == null:
		return
	if _current_music_path == stream.resource_path and _music_player.playing:
		return

	_current_music_path = stream.resource_path
	_music_player.stream = stream

	if fade_in:
		_music_player.volume_db = -40.0
		_music_player.play()
		var tween: Tween = create_tween()
		tween.tween_property(_music_player, "volume_db", 0.0, 1.5)
	else:
		_music_player.volume_db = 0.0
		_music_player.play()


func stop_music(fade_out: bool = true) -> void:
	if not fade_out:
		_music_player.stop()
		return
	var tween: Tween = create_tween()
	tween.tween_property(_music_player, "volume_db", -40.0, 1.0)
	tween.tween_callback(_music_player.stop)


## Toca um efeito sonoro pontual (hit, passo, porta, etc.).
## `pitch_variance` adiciona variação leve para evitar repetição robótica.
func play_sfx(stream: AudioStream, pitch_variance: float = 0.0, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player: AudioStreamPlayer = _get_free_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_variance, pitch_variance)
	player.play()


## Toca a voz de uma Relíquia (narrativa/sussurros). Interrompe voz anterior.
func play_voice(stream: AudioStream) -> void:
	if stream == null:
		return
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.play()


func _get_free_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_players:
		if not player.playing:
			return player
	# Pool cheio: reusa o primeiro (comportamento aceitável para SFX curtos).
	return _sfx_players[0]
