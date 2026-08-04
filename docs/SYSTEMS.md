# Crucible of Ash — Sistemas de Gameplay

> Este documento é **vivo**: cada sistema é preenchido conforme é
> implementado. Sistemas ainda não implementados ficam marcados como
> `[PLANEJADO]` com a referência da Etapa da Bible que os define.

---

## Movimento (Etapa 12) — `[PLANEJADO — Etapa 7]`

Física intermediária entre Hollow Knight e Blasphemous: peso, controle,
precisão, vulnerabilidade. Sem float excessivo, sem dash abusivo cedo.

Parâmetros centrais (`GameConstants`):
- `DEFAULT_GRAVITY`: 2000.0 px/s²
- `PLAYER_MOVE_SPEED_MIN/MAX`: 250–300 px/s
- `PLAYER_ACCELERATION_MIN/MAX`: 1200–1600
- `PLAYER_JUMP_VELOCITY_MIN/MAX`: -650 a -550

## Combate (Etapa 12) — `[PLANEJADO — Fase 2]`

Baseado em frame data explícito por ataque:
- **Startup**: preparação, sem dano.
- **Active**: janela de dano (Hitbox ativa).
- **Recovery**: consequência, vulnerabilidade pós-ataque.

Sem combos infinitos, sem cancelamento exagerado, sem hack'n slash.
Inclui: Edge Parry, Posture System, Execuções Críticas.

## Fadiga de Ferro (Etapa 12) — `[PLANEJADO — Fase 4]`

Mecânica central de degradação física/psicológica. Um único valor
(`0–100`, ver `GameConstants.IRON_FATIGUE_MIN/MAX`) que influencia:
- velocidade de movimento
- frames de startup de ataque
- estamina máxima
- aparência visual (ferrugem)
- feedback sonoro (`heavy_audio_feedback`)
- narrativa/diálogos

Limiares definidos em `GameConstants`:
- `IRON_FATIGUE_THRESHOLD_LIGHT` = 30
- `IRON_FATIGUE_THRESHOLD_HEAVY` = 70

Emite `Signals.fatigue_changed(new_value, old_value)` e
`Signals.fatigue_threshold_crossed(threshold_name)` — outros sistemas
(AudioManager, UI, AnimationController) reagem sem acoplamento direto.

## Relíquias Vivas (Etapa 13) — `[PLANEJADO — Fase 4]`

Três categorias (`GameConstants.RelicType`): `MEMORY`, `FLESH`, `TIME`.
Cada uma dá poder com um preço permanente:

| Tipo | Ganha | Custa |
|---|---|---|
| Memória | velocidade, precisão, parry, crítico | perda de informação, corrupção de UI |
| Carne | força, absorção, regeneração | perda de HP máximo, mutação física |
| Tempo | distância, controle, habilidades especiais | redução de recuperação, desgaste |

Eventos: `Signals.relic_awakened(relic_id)`, `Signals.relic_equipped(relic_id, slot)`,
`Signals.memory_lost(amount)`.

## Mundo / WorldState (Etapa 10.5) — `[EM PROGRESSO]`

`WorldStateManager` guarda flags permanentes (`boss_isabella_dead`, etc.)
via `set_flag`/`get_flag`, emitindo `Signals.world_state_changed`.
Salas usam essas flags para decidir o próprio estado ao carregar
(porta aberta, água baixada, NPC presente/ausente).

## Save System — `[EM PROGRESSO]`

`SaveManager` serializa `WorldStateManager.get_full_state()` +
posição do player em JSON, em `user://saves/slot_N.save`. Schema versionado
via `GameConstants.SAVE_VERSION` para permitir migração futura.

## Input — `[CONCLUÍDO — Etapa 3]`

`InputManager` é a única porta de entrada para leitura de controles.
Suporta remapeamento em runtime (`remap_action`) persistido via
`GameConfig.custom_key_bindings`. Detecta troca de dispositivo
(teclado ↔ controller) e emite `Signals.input_device_changed`.

## Áudio — `[EM PROGRESSO]`

`AudioManager` com 3 buses (Music/SFX/Voice), pool de 8 players de SFX,
crossfade de música, player dedicado para vozes de Relíquias. Volumes
controlados por `GameConfig` e aplicados nos Audio Buses do Godot.

## Progressão / Backtracking (Etapa 10.5) — `[PLANEJADO — Fase 5]`

## Enemy & Boss Design (Etapa 11) — `[PLANEJADO — Fase 3]`

## Quest Design / Escolhas Morais (Etapa 15) — `[PLANEJADO — Fase 5]`

## Economia / Crafting / Sacrifícios (Etapa 16) — `[PLANEJADO — Fase 4]`
