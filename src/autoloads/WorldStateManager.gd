extends Node
## WorldStateManager
## -----------------------------------------------------------------------
## Autoload que guarda o ESTADO PERMANENTE DO MUNDO: chefes derrotados,
## portas abertas, atalhos destravados, NPCs vivos/mortos, decisões morais.
##
## Este é o sistema que dá suporte às "escolhas com consequências
## permanentes" exigidas pela Game Design Bible (Etapa 15).
##
## Uso típico (de qualquer sala ou script de evento):
##   WorldStateManager.set_flag("boss_isabella_dead", true)
##   if WorldStateManager.get_flag("gideon_alive"):
##       ...
##
## O SaveManager lê o dicionário `flags` inteiro na hora de salvar/carregar.
## -----------------------------------------------------------------------

## Notificações de mudança de flag são emitidas via Signals.world_state_changed
## (barramento central), não como sinal local — assim salas, UI e NPCs
## reagem sem se conectar diretamente a este autoload.

## Dicionário central de flags do mundo.
## Chave: String (nome da flag). Valor: Variant (bool, int, String...).
##
## Exemplo de conteúdo em runtime:
## {
##     "boss_isabella_dead": true,
##     "vespera_water_lowered": true,
##     "gideon_alive": false,
## }
var flags: Dictionary = {}


## Define (ou sobrescreve) uma flag e notifica quem estiver escutando.
func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value
	Signals.world_state_changed.emit(flag_name, value)


## Lê uma flag. Retorna `default_value` se a flag ainda não existir
## (importante: evita erros de chave inexistente no early game).
func get_flag(flag_name: String, default_value: Variant = false) -> Variant:
	return flags.get(flag_name, default_value)


## Remove uma flag por completo (raramente necessário, mas útil para debug
## e para eventos que "resetam" um estado, como um NPC que retorna).
func clear_flag(flag_name: String) -> void:
	if flags.has(flag_name):
		flags.erase(flag_name)
		Signals.world_state_changed.emit(flag_name, null)


## Usado pelo SaveManager para serializar todo o estado do mundo de uma vez.
func get_full_state() -> Dictionary:
	return flags.duplicate(true)


## Usado pelo SaveManager ao carregar um save existente.
func load_full_state(saved_flags: Dictionary) -> void:
	flags = saved_flags.duplicate(true)
	# Notifica todas as flags carregadas para que salas já abertas reajam.
	for flag_name in flags.keys():
		Signals.world_state_changed.emit(flag_name, flags[flag_name])
