# Crucible of Ash — Arquitetura Técnica

## Engine e Linguagem
- **Godot Engine 4** (GDScript)
- Scene-Based Architecture + Component-Based Design + Data-Driven Systems

## Árvore de Autoloads (ordem de carregamento)

```
1. GameConstants     src/core/GameConstants.gd
2. Signals            src/core/Signals.gd
3. GameConfig         src/core/GameConfig.gd
4. InputManager       src/core/InputManager.gd
5. GameManager        src/autoloads/GameManager.gd
6. WorldStateManager  src/autoloads/WorldStateManager.gd
7. SaveManager        src/autoloads/SaveManager.gd
8. AudioManager       src/autoloads/AudioManager.gd
```

A ordem é uma regra de dependência, não estética: cada autoload só pode
assumir que os autoloads **acima** dele na lista já estão prontos.
Exemplo: `AudioManager._ready()` chama `GameConfig.apply_audio_settings()`
com segurança porque `GameConfig` carrega antes.

### Responsabilidade de cada camada

| Autoload | Categoria | Responsabilidade |
|---|---|---|
| GameConstants | Core | Valores fixos, imutáveis (resolução, layers, limites) |
| Signals | Core | Barramento central de eventos (Event Bus) |
| GameConfig | Core | Preferências do jogador, persistidas em `user://config.cfg` |
| InputManager | Core | Única porta de entrada para leitura de Input; remapeamento |
| GameManager | Gameplay | Estado da run atual (pausa, player_ref, current_room) |
| WorldStateManager | Gameplay | Flags permanentes do mundo (decisões, mortes de chefe) |
| SaveManager | Persistência | Serialização/desserialização em disco (JSON) |
| AudioManager | Apresentação | Música, SFX, vozes de Relíquias |

## Árvore de Cenas (Main)

```
Main (Node)
├── World (Node2D)          -- raiz espacial do mundo em cena; RoomLoader e câmera
│                               referenciam esta origem como (0,0) do mundo atual
├── PlayerSpawn (Marker2D)  -- posição inicial default (usada se não houver save)
├── RoomContainer (Node2D)  -- salas são instanciadas aqui pelo RoomLoader (Etapa 5)
├── Effects (Node2D)        -- partículas globais, transições visuais, fades
└── UI (CanvasLayer)        -- HUD, menus, inventário
```

O `Player` **não** é filho fixo de `Main` na cena salva — ele é
instanciado em runtime (pelo `RoomLoader` ou pelo `Main`, Etapa 5/6) e
reposicionado no `PlayerSpawn` ou no último checkpoint salvo. Isso mantém
`Main.tscn` testável isoladamente (sala vazia, sem player) e permite spawnar
o player em posições diferentes ao trocar de sala.

## Room System

O sistema de salas segue o fluxo abaixo:

```
RoomTransition
        |
        v
Signals
        |
        v
RoomLoader
        |
        v
RoomContainer
        |
        v
Room Instance
```

### Responsabilidades

- `RoomTransition`: representa uma transição lógica entre duas salas e seus
  pontos de spawn.
- `Signals`: é o barramento de comunicação entre mundo, loader e eventuais
  sistemas de porta/atalho.
- `RoomLoader`: apenas carrega, descarrega, posiciona a sala, resolve o spawn
  e notifica o restante do jogo por sinais. Ele não conhece a implementação
  do `Player`.
- `RoomContainer`: recipiente onde as instâncias de sala são montadas em runtime.
- `Room Instance`: cena da sala com `SpawnPoints`, `Collision`, `Props` e outras
  entidades locais.

### Limites

- `RoomLoader` não pode fazer `Player.teleport()` diretamente.
- O `Player` deve escutar `Signals.player_spawn_requested` e decidir como
  responder ao spawn.
- `RoomLoader` consulta o `WorldStateManager` apenas para validar regras de
  acesso/abertura em forma de integração preparada para a próxima expansão de
  portas, atalhos e NPCs.

## Comunicação Entre Sistemas — Event Bus Pattern

Regra fundamental: **nenhum sistema se conecta diretamente a outro.**
Toda notificação passa por `Signals.gd`.

```
IronFatigueComponent          AudioManager
        |                          ^
        v                          |
   Signals.fatigue_changed --------+
        |
        v
   UI (barra de fadiga)
        |
        v
   NPCs (reagem à fadiga do jogador, Etapa 15)
```

Motivo: com Relíquias Vivas, UI corrompida, múltiplos finais e NPCs que
reagem ao estado do jogador, uma malha de referências diretas entre
scripts se tornaria frágil e difícil de depurar. Com o Event Bus:

- Um novo sistema pode "escutar" um evento existente sem que o sistema
  emissor saiba que ele existe.
- Remover ou trocar um sistema não quebra referências em cadeia.
- Fica trivial logar/depurar todo o fluxo de eventos do jogo em um
  único ponto (`Signals.gd`) durante desenvolvimento.

### Convenção de nomenclatura de sinais
Sinais descrevem algo que **aconteceu** (passado), nunca um comando:
- Certo: `boss_defeated(boss_id)`
- Errado: `kill_boss(boss_id)`

## TESTE ROOM LOADER

Checklist de validação manual, para ser executado quando o editor estiver
acessível:

- [ ] Abrir `Main.tscn`
- [ ] Carregar `Room_Vespera_01`
- [ ] Acionar transição
- [ ] Descarregar sala antiga
- [ ] Carregar `Room_Vespera_02`
- [ ] Spawn correto
- [ ] Signals emitidos
- [ ] `WorldStateManager` preservado

## Input — Camada de Abstração

Nenhum script chama `Input.*` diretamente. Todos usam `InputManager.*`.

```
Godot Input (nativo)
        |
        v
  InputManager   -- detecta dispositivo, aplica remaps, expõe API estável
        |
        v
  PlayerMovement / CombatComponent / UI
```

Isso isola o resto do jogo de mudanças futuras em remapeamento,
acessibilidade e suporte a múltiplos dispositivos.

## Padrão de Nomenclatura

| Tipo | Convenção | Exemplo |
|---|---|---|
| Cenas (.tscn) | PascalCase | `Player.tscn`, `Room_Vespera_01.tscn` |
| Scripts (classes) | PascalCase | `PlayerController.gd`, `IronFatigueComponent.gd` |
| Pastas | snake_case | `player/`, `combat/`, `world/` |
| Autoloads (nome no editor) | PascalCase | `GameManager`, `WorldStateManager` |
| Sinais | snake_case, tempo passado | `boss_defeated`, `fatigue_changed` |
| Ações de Input | snake_case | `attack_light`, `clean_fatigue` |

## Physics Layers (2D)

Definidos centralmente em `GameConstants` para que Combat Foundation
(Fase 2) e Enemy Design (Fase 3) usem os mesmos números desde o início:

```
1  LAYER_WORLD
2  LAYER_PLAYER
3  LAYER_ENEMY
4  LAYER_PLAYER_HITBOX
5  LAYER_PLAYER_HURTBOX
6  LAYER_ENEMY_HITBOX
7  LAYER_ENEMY_HURTBOX
8  LAYER_INTERACTABLE
```
