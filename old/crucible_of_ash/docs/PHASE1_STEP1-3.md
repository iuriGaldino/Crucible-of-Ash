# Crucible of Ash — Fase 1, Etapas 1–3

## Status: ✅ Concluído

## O que foi implementado

### 1. Estrutura de pastas
Estrutura profissional criada em `/src` (player, combat, enemies, weapons,
world, ui, save, autoloads) + `/assets` (sprites, audio, shaders) + `/docs`,
conforme a arquitetura definida na Game Design Bible.

### 2. project.godot
- Resolução base interna: **1920x1080** (16:9)
- Stretch mode: `canvas_items` / aspect `keep` — escalonamento adaptativo
- Pixel snapping: **desativado** (arte 2D detalhada, não pixel art)
- Gravidade física global: `2000.0 px/s²` (dentro da faixa 1800–2200 pedida;
  valor fino por personagem fica em `PlayerMovement`, Etapa 7)
- Renderer: `gl_compatibility` (melhor suporte multi-plataforma para 2D com
  shaders/partículas sem exigir hardware de ponta)

### 3. InputMap
10 ações registradas, cada uma com binding de **teclado + controller**
desde o início (controller-first, conforme diretriz):

| Ação           | Teclado      | Controller (botão/eixo) |
|----------------|--------------|--------------------------|
| move_left      | A            | Left Stick (eixo -X)     |
| move_right     | D            | Left Stick (eixo +X)     |
| jump           | Espaço       | A / Cross (0)            |
| dodge          | Shift        | B / Circle (1)           |
| attack_light   | J            | X / Square (2)           |
| attack_heavy   | K            | Y / Triangle (3)         |
| parry          | L            | R1 / RB (5)              |
| interact       | F            | R2... na verdade L1/LB (4)|
| clean_fatigue  | R            | Botão extra (6)          |
| relic_skill    | Q            | Botão extra (7)          |

> Nota: os índices de botão seguem o mapeamento padrão de gamepad do Godot 4
> (Xbox-style). Serão validados/ajustados fisicamente com controller real
> antes da Fase 2 — hoje são placeholders funcionais, não finais.

### 4. Autoloads (Singletons Globais)
Registrados em ordem de dependência:

1. **GameManager** — estado da run (pausa, player_ref, current_room,
   sinais `player_died` / `player_respawned` / `game_paused_changed`)
2. **WorldStateManager** — dicionário `flags` para decisões permanentes
   (`set_flag`, `get_flag`, serialização via `get_full_state`)
3. **SaveManager** — grava/lê JSON em `user://saves/slot_1.save`; já
   integrado ao WorldStateManager para persistir flags do mundo
4. **AudioManager** — 3 buses (Music/SFX/Voice), pool de 8 players de SFX,
   crossfade de música por Tween, player dedicado de voz para Relíquias

## Decisões técnicas e justificativas

- **`gl_compatibility` em vez de Forward+**: garante rodar bem em mais
  hardware sem perder suporte a shaders 2D e partículas, que a Bible exige
  para a atmosfera Dark Fantasy Industrial.
- **SaveManager já grava JSON real (não só stub)**: evita retrabalho
  estrutural na Fase 4 — quando Relíquias/Fadiga existirem, só precisamos
  adicionar campos ao dicionário `save_data["player"]`.
- **WorldStateManager emite sinal em toda mudança de flag**: permite que
  salas já carregadas reajam a eventos (porta abre, água baixa) sem polling.
- **AudioManager com pool de SFX**: evita que sons de combate rápidos
  (essencial para o combate baseado em frames) cortem uns aos outros.

## Como testar no Godot 4

1. Abra o Godot 4.3+ e clique em "Importar", selecione a pasta
   `crucible_of_ash/project.godot`.
2. Ao abrir o editor, vá em **Project > Project Settings > Autoload** e
   confirme que os 4 autoloads aparecem na ordem correta e com o ícone
   de script válido (sem erro vermelho).
3. Vá em **Project > Project Settings > Input Map** e confirme que as
   10 ações aparecem, cada uma com 2 eventos (tecla + botão/eixo).
4. Rode o projeto (F5). Ele vai pedir para definir uma cena principal —
   isso é esperado, pois `Main.tscn` ainda não existe (próxima etapa,
   Etapa 4). Nenhum erro de script deve aparecer no console.
5. Opcional: abra a aba **Output/Debugger** e confirme que não há erros
   de parse nos 4 arquivos `.gd` de autoload.

## Próximos passos (Etapa 4 em diante)

- Criar cena `Main.tscn` com a hierarquia `World / Player / UI`
- Criar `RoomLoader.gd` (troca de salas sem carregar mapa único)
- Criar `Player` base com os componentes (Health, Stamina, Combat,
  IronFatigue, Relic, Interaction, Audio) comunicando-se por sinais
- Criar `PlayerMovement.gd` com os parâmetros de física definidos
  (velocidade 250–300 px/s, aceleração 1200–1600, jump -550/-650)
- Criar a câmera com limites de sala
