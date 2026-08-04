extends Node
## InputManager
## -----------------------------------------------------------------------
## Camada OBRIGATÓRIA entre o Input nativo do Godot e o resto do jogo.
##
## Regra de arquitetura: nenhum outro script chama `Input.*` diretamente.
## Sempre passar por `InputManager.*`. Isso é o que permite, no futuro,
## sem tocar em nenhum outro sistema:
##   - Remapeamento de botões
##   - Opções de acessibilidade (hold-to-toggle, auto-parry assist, etc.)
##   - Múltiplos dispositivos / múltiplos jogadores
##   - Detecção de teclado vs controller para trocar ícones de prompt na UI
##
## Errado:  Input.is_action_pressed("attack_light")
## Correto: InputManager.is_action_pressed("attack_light")
## -----------------------------------------------------------------------

enum InputDevice { KEYBOARD_MOUSE, CONTROLLER }

var current_device: InputDevice = InputDevice.KEYBOARD_MOUSE

## Deadzone aplicada a eixos analógicos (movimento). Pode virar opção
## de acessibilidade no futuro.
var analog_deadzone: float = 0.2


func _ready() -> void:
	# Precisa rodar mesmo com o jogo pausado (menus usam input também).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_custom_bindings_from_config()


## Detecta troca de dispositivo em tempo real (ex: jogador solta o
## controller e usa o teclado). Roda antes de qualquer outro _input.
func _input(event: InputEvent) -> void:
	var detected_device: InputDevice = current_device

	if event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		detected_device = InputDevice.KEYBOARD_MOUSE
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		# Ignora ruído de eixo analógico abaixo da deadzone para não
		# ficar alternando o ícone de prompt à toa.
		if event is InputEventJoypadMotion and absf(event.axis_value) < analog_deadzone:
			return
		detected_device = InputDevice.CONTROLLER

	if detected_device != current_device:
		current_device = detected_device
		Signals.input_device_changed.emit(current_device)


# =========================================================
# API PÚBLICA — espelha a API do Input nativo do Godot.
# Todo o resto do jogo (Player, UI, cutscenes) usa SOMENTE isto.
# =========================================================

func is_action_pressed(action_name: String) -> bool:
	return Input.is_action_pressed(action_name)


func is_action_just_pressed(action_name: String) -> bool:
	return Input.is_action_just_pressed(action_name)


func is_action_just_released(action_name: String) -> bool:
	return Input.is_action_just_released(action_name)


func get_action_strength(action_name: String) -> float:
	return Input.get_action_strength(action_name)


## Retorna o eixo horizontal (-1 a 1) combinando move_left/move_right.
## Usado diretamente pelo PlayerMovement.
func get_movement_axis() -> float:
	return Input.get_axis("move_left", "move_right")


# =========================================================
# REMAPEAMENTO (esqueleto — UI de opções vai chamar isso na Fase 4+)
# =========================================================

## Substitui os eventos de uma ação no InputMap em runtime e persiste
## a escolha no GameConfig.
func remap_action(action_name: String, new_event: InputEvent) -> void:
	if not InputMap.has_action(action_name):
		push_warning("InputManager: ação inexistente '%s'" % action_name)
		return

	InputMap.action_erase_events(action_name)
	InputMap.action_add_event(action_name, new_event)

	if not GameConfig.custom_key_bindings.has(action_name):
		GameConfig.custom_key_bindings[action_name] = []
	GameConfig.custom_key_bindings[action_name].append(new_event)

	GameConfig.save_config()
	Signals.config_changed.emit("keybind_" + action_name, new_event)


## Restaura os bindings de fábrica de uma ação (definidos no project.godot).
func reset_action_to_default(action_name: String) -> void:
	ProjectSettings.set_setting("input/" + action_name, null)
	GameConfig.custom_key_bindings.erase(action_name)
	GameConfig.save_config()


func _apply_custom_bindings_from_config() -> void:
	for action_name in GameConfig.custom_key_bindings.keys():
		if not InputMap.has_action(action_name):
			continue
		InputMap.action_erase_events(action_name)
		for input_event in GameConfig.custom_key_bindings[action_name]:
			InputMap.action_add_event(action_name, input_event)
