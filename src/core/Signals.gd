extends Node
## Signals
## -----------------------------------------------------------------------
## Barramento central de eventos do jogo (Event Bus Pattern).
##
## Regra de arquitetura: sistemas NÃO se conectam diretamente uns aos
## outros. Um componente emite um sinal aqui; qualquer outro sistema
## interessado se inscreve aqui. Isso evita acoplamento direto entre,
## por exemplo, IronFatigueComponent -> AudioManager -> UI -> NPCs,
## que em um jogo com Relíquias Vivas, UI corrompida e finais
## alternativos cresceria descontroladamente se fosse ligação direta.
##
## Convenção: todo sinal aqui é nomeado no passado ou como notificação
## de mudança de estado (algo que "aconteceu"), nunca como comando.
##   Certo:  boss_defeated(boss_id)
##   Errado: kill_boss(boss_id)
## -----------------------------------------------------------------------

# --- Player / Run ---
signal player_died
signal player_respawned(checkpoint_position: Vector2)
signal game_paused_changed(is_paused: bool)
signal player_moved(position: Vector2)
signal player_jumped
signal player_idle
signal player_hurt
signal dodge_started(direction: Vector2)
signal dodge_finished
signal dodge_failed(reason: String)
signal player_spawned(spawn_position: Vector2, spawn_id: String, room_id: String)
signal player_health_changed(current_health: float, max_health: float)
signal player_stamina_changed(current_stamina: float, max_stamina: float)
signal stamina_consumption_requested(amount: float)
signal stamina_consumption_result(approved: bool, amount: float, current_stamina: float, max_stamina: float)
signal interaction_requested(interactable_id: String, source_id: String, context: Dictionary)
signal interaction_completed(interactable_id: String, source_id: String, status: String)
signal interaction_failed(interactable_id: String, source_id: String, reason: String)
signal player_state_changed(old_state: String, new_state: String)
signal health_changed(current_health: float, max_health: float)
signal stamina_changed(current_stamina: float, max_stamina: float)

# --- Combate (usado a partir da Fase 2) ---
signal boss_defeated(boss_id: String)
signal enemy_defeated(enemy_id: String)
signal player_staggered
signal player_parried_attack(attacker: Node)

# --- Relíquias Vivas (Etapa 13) ---
signal relic_awakened(relic_id: String)
signal relic_equipped(relic_id: String, slot: int)
signal memory_lost(amount: float)

# --- Fadiga de Ferro (Etapa 12) ---
signal fatigue_changed(new_value: float, old_value: float)
signal fatigue_threshold_crossed(threshold_name: String)

# --- Mundo / Estado Persistente ---
signal world_state_changed(flag_name: String, value: Variant)
signal checkpoint_activated(checkpoint_id: String)
signal room_entered(room_id: String)
signal room_exited(room_id: String)
signal room_transition_requested(from_room: String, to_room: String, direction: String)
signal room_transition_completed(from_room: String, to_room: String, direction: String)
signal player_spawn_requested(spawn_position: Vector2, spawn_id: String, room_id: String)

# --- Input / Configuração ---
signal input_device_changed(device: int) # ver InputManager.InputDevice
signal config_changed(setting_name: String, value: Variant)

# --- Save System ---
signal save_completed
signal load_completed(data: Dictionary)
