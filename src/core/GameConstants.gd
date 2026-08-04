extends Node
## GameConstants
## -----------------------------------------------------------------------
## Autoload de DADOS PUROS E IMUTÁVEIS. Nunca deve ter estado que muda em
## runtime — para isso existe o GameConfig. Este arquivo é a "fonte da
## verdade" para valores fixos usados em múltiplos sistemas, evitando
## números mágicos espalhados pelo código.
## -----------------------------------------------------------------------

# =========================================================
# DISPLAY / RESOLUÇÃO
# =========================================================
const BASE_RESOLUTION: Vector2i = Vector2i(1920, 1080)
const ASPECT_RATIO: float = 16.0 / 9.0

# =========================================================
# SAVE SYSTEM
# =========================================================
const SAVE_VERSION: int = 1
const SAVE_DIR: String = "user://saves/"
const CONFIG_FILE_PATH: String = "user://config.cfg"
const MAX_SAVE_SLOTS: int = 3

# =========================================================
# FÍSICA / MOVIMENTO (valores base — Player pode ter variação
# individual via IronFatigueComponent, mas os limites globais vêm daqui)
# =========================================================
const DEFAULT_GRAVITY: float = 2000.0
const PLAYER_MOVE_SPEED_MIN: float = 250.0
const PLAYER_MOVE_SPEED_MAX: float = 300.0
const PLAYER_ACCELERATION_MIN: float = 1200.0
const PLAYER_ACCELERATION_MAX: float = 1600.0
const PLAYER_JUMP_VELOCITY_MIN: float = -650.0
const PLAYER_JUMP_VELOCITY_MAX: float = -550.0

# =========================================================
# FADIGA DE FERRO (Etapa 12)
# =========================================================
const IRON_FATIGUE_MIN: float = 0.0
const IRON_FATIGUE_MAX: float = 100.0
## Acima deste limiar, penalidades de movimento/combate começam a se aplicar.
const IRON_FATIGUE_THRESHOLD_LIGHT: float = 30.0
const IRON_FATIGUE_THRESHOLD_HEAVY: float = 70.0

# =========================================================
# RELÍQUIAS (Etapa 13)
# =========================================================
enum RelicType { MEMORY, FLESH, TIME }

# =========================================================
# PHYSICS LAYERS (2D)
# Definidos aqui desde já para que Combat Foundation (Fase 2) e
# Enemy Design (Fase 3) usem os mesmos números, evitando colisões
# de camada por descuido.
# =========================================================
const LAYER_WORLD: int = 1
const LAYER_PLAYER: int = 2
const LAYER_ENEMY: int = 3
const LAYER_PLAYER_HITBOX: int = 4
const LAYER_PLAYER_HURTBOX: int = 5
const LAYER_ENEMY_HITBOX: int = 6
const LAYER_ENEMY_HURTBOX: int = 7
const LAYER_INTERACTABLE: int = 8

# =========================================================
# INPUT
# =========================================================
const INPUT_ACTIONS: PackedStringArray = [
	"move_left", "move_right", "jump", "dodge",
	"attack_light", "attack_heavy", "parry",
	"interact", "clean_fatigue", "relic_skill",
]
