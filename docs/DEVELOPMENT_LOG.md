# Crucible of Ash — Development Log

Registro cronológico de cada etapa implementada. Entradas mais recentes no topo.

---

## [Fase 1 — Ajustes de Arquitetura] — Pré Main Scene

**Status:** ✅ Concluído

### O que foi feito
- Criada camada `src/core/`:
  - `GameConstants.gd` — valores fixos (resolução, física base, layers 2D,
    limiares de Fadiga de Ferro, enum `RelicType`).
  - `Signals.gd` — barramento central de eventos (Event Bus Pattern).
  - `GameConfig.gd` — configurações modificáveis (áudio, gráficos,
    remapeamento de controles), persistidas via `ConfigFile` em
    `user://config.cfg`.
  - `InputManager.gd` — única porta de entrada para leitura de Input;
    detecta dispositivo ativo (teclado/controller), suporta remap em
    runtime.
- Reordenados os Autoloads no `project.godot`:
  `GameConstants → Signals → GameConfig → InputManager → GameManager →
  WorldStateManager → SaveManager → AudioManager`.
- Refatorados `GameManager.gd` e `WorldStateManager.gd`: sinais locais
  removidos, tudo passa a emitir via `Signals`.
- `SaveManager.gd` passou a usar `GameConstants.SAVE_DIR`/`SAVE_VERSION`
  e `Signals.save_completed`/`load_completed` em vez de sinais locais.
- `AudioManager.gd` agora chama `GameConfig.apply_audio_settings()` no
  boot para refletir volumes salvos.
- Criada documentação contínua: `ARCHITECTURE.md`, `SYSTEMS.md`,
  `DEVELOPMENT_LOG.md` (este arquivo).

### Decisões técnicas
- **GameConfig e InputManager foram adicionados aos Autoloads** mesmo
  não estando na lista numerada original — são singletons por natureza
  (precisam ser acessíveis globalmente por UI, Player e cutscenes) e o
  próprio pedido de arquitetura ("Player nunca deve chamar Input
  diretamente") exige isso.
- **Physics Layers definidos agora, na Fase 1**, mesmo sem hitbox/hurtbox
  ainda implementados — evita retrabalho e colisões de camada por
  descuido quando a Fase 2 (Combat Foundation) começar.
- **Event Bus centralizado em vez de sinais por autoload**: com
  Relíquias Vivas, UI corrompida, NPCs reativos e múltiplos finais
  previstos na Bible, comunicação direta entre sistemas cresceria de
  forma insustentável.

### Como testar
1. Reabra o projeto no Godot 4.3+.
2. Em **Project > Project Settings > Autoload**, confirme a nova ordem
   (8 autoloads, sem ícone de erro).
3. Rode o projeto (F5) — ainda sem cena principal definida é esperado
   (Main.tscn vem na próxima etapa). Nenhum erro de parse deve aparecer
   no console para os scripts de `src/core/` ou `src/autoloads/`.

---

## [Fase 1 — Etapas 1-3] — Estrutura, project.godot, InputMap

**Status:** ✅ Concluído (substituído/expandido pela entrada acima)

### O que foi feito
- Estrutura de pastas profissional (`/src`, `/assets`, `/docs`).
- `project.godot`: resolução base 1920x1080, stretch `canvas_items`/`keep`,
  pixel snapping desativado, gravidade física global 2000 px/s².
- InputMap com 10 ações, cada uma com binding de teclado + controller.
- Primeira versão dos 4 autoloads (`GameManager`, `WorldStateManager`,
  `SaveManager`, `AudioManager`), depois refatorados na entrada acima.

---

## [Etapa 6 — Player Foundation] — Arquitetura Base do Protagonista

**Status:** ✅ Revisada e alinhada

### O que foi implementado
- Criada a cena base do `Player` em `src/player/player/Player.tscn`.
- Criado o `Player.gd` como coordenador de componentes, sem lógica de gameplay.
- Separados os componentes em `MovementComponent`, `HealthComponent`,
  `StaminaComponent`, `InteractionComponent` e `PlayerAudioComponent`.
- `MovementComponent` usa `InputManager` exclusivamente e opera com
  `CharacterBody2D.velocity` para movimento, gravidade e salto.
- `HealthComponent` e `StaminaComponent` emitiram sinais iniciais de evento
  (`Signals.player_health_changed`, `Signals.player_stamina_changed`) com
  preparação para expansão futura.
- `Player` escuta `Signals.player_spawn_requested` para receber spawn via
  `RoomLoader` sem depender do mundo diretamente.

### Fluxo de spawn
- `RoomLoader` emite `player_spawn_requested(position, spawn_id, room_id)`.
- `Player` recebe o sinal e define `global_position`.
- O `Player` emite `player_spawned` para notificar a base de runtime.

### Responsabilidades permitidas e proibidas
- Permitido:
  - `Player.gd`: inicializar componentes, conectar sinais locais, expor
    referência ao `GameManager`, coordenar o ciclo de vida.
  - `MovementComponent`: usar `InputManager` e mover o `CharacterBody2D`.
  - `HealthComponent`/`StaminaComponent`: manter estado base e emitir
    eventos via `Signals`.
- Proibido:
  - `Player.gd` executar movimento, dano, stamina, interação ou input direto.
  - `RoomLoader` acessar `GameManager.player_ref` ou mover o `Player`.
  - Componentes chamarem outros sistemas globais diretamente quando houver
    um evento disponível no `Signals`.

### Dependências arquiteturais
- `Player` depende do `RoomLoader` apenas por sinal (`player_spawn_requested`).
- `MovementComponent` depende de `InputManager` e de `GameConstants`.
- `GameManager.player_ref` continua sendo apenas referência global de runtime.
- Nenhum componente implementa combate, dano, ação de relic ou narrativa agora.

---

## [Etapa 7.1 — Player State Machine] — Arquitetura Base de Estados do Personagem

**Status:** ✅ Arquitetura final validada para a fundação da State Machine

### Arquitetura final da State Machine
- O `PlayerStateMachine` mantém o estado atual do `Player`, troca estados,
  chama `enter()`/`exit()` do estado ativo e executa `physics_update()` do
  estado corrente.
- A máquina não aplica `velocity`, não manipula `CharacterBody2D` e não
  coordena áudio ou animação.
- O fluxo oficial é:

```
InputManager
      |
      v
PlayerStateMachine
      |
      v
Estado Atual
      |
      v
MovementComponent
      |
      v
CharacterBody2D
```

### Relação entre estados e componentes
- `InputManager`: fornece apenas intenção de entrada.
- `PlayerStateMachine`: avalia a intenção e escolhe o próximo estado.
- `PlayerState` (Idle/Run/Jump/Fall/Hurt): apenas decide transições e
  solicita mudança de estado.
- `MovementComponent`: é o único executor físico da locomoção.
- `CharacterBody2D`: recebe o resultado final de `velocity` e de `move_and_slide()`.

### Estados existentes
- `IdleState`: avalia ausência de movimento e salta para `Run` ou `Jump`.
- `RunState`: avalia eixo horizontal e transita para `Idle`, `Jump` ou `Fall`.
- `JumpState`: entende a fase ascendente do salto e troca para `Fall`.
- `FallState`: entende queda e retorna para `Idle` quando o chão é tocado.
- `HurtState`: aplica bloqueio temporário, sem assumir combate completo.

### Fluxo de transição esperado
- `Idle → Run`
- `Run → Idle`
- `Idle → Jump`
- `Run → Jump`
- `Jump → Fall`
- `Fall → Idle`
- `Qualquer estado → Hurt`

### Responsabilidades permitidas
- `PlayerStateMachine`:
  - armazenar o estado atual;
  - trocar estados;
  - chamar `enter()` e `exit()`;
  - executar `physics_update()` do estado corrente.
- `PlayerState`:
  - avaliar condições;
  - emitir intenção da transição;
  - solicitar `change_state()`.
- `MovementComponent`:
  - aplicar `velocity`;
  - controlar gravidade;
  - controlar aceleração e desaceleração;
  - mover o `CharacterBody2D` por meio do conjunto de física.

### Responsabilidades proibidas
- `PlayerStateMachine` não deve:
  - aplicar `velocity`;
  - mover `CharacterBody2D`;
  - controlar animação;
  - tocar áudio.
- `PlayerState` não deve:
  - alterar diretamente `AnimationController`;
  - chamar módulos externos como `AudioManager`, `UI`, `SaveManager` ou
    `WorldStateManager`;
  - acessar sistemas globais para executar gameplay.
- `MovementComponent` não deve assumir transição de estado.

### Sinal de estado
- `Signals.player_state_changed(old_state, new_state)` só deve ser emitido
  quando houver mudança real de estado.
- Caso o estado solicitado seja o mesmo estado atual, a transição é ignorada
  para evitar `Idle → Idle` ou `Run → Run` sem necessidade.

---

## [Etapa 7.3 — Animation Architecture] — Fundação visual isolada

**Status:** ✅ Fundada com isolamento arquitetural

### Arquitetura final da camada visual
- O `AnimationController` é o único ponto que interpreta eventos visuais
  e decide qual estado visual o `Player` deve representar.
- O fluxo preferencial da etapa continua sendo:

```
PlayerStateMachine
      |
      v
Signals.player_state_changed
      |
      v
AnimationController
      |
      v
Animação visual
```

### Regras de integração
- `IdleState`, `RunState`, `JumpState`, `FallState` e `HurtState` não
  devem emitir diretamente `player_idle`, `player_hurt` ou qualquer
  animação visual. Eles apenas mudam comportamento via `PlayerStateMachine`.
- `AnimationController` escuta as mudanças de comportamento pela `Signals`
  e traduz isso em estados visuais (`idle`, `run`, `jump`, `fall`, `hurt`).
- Eventos instantâneos como `player_jumped` continuam sendo válidos quando
  representam ações pontuais de física/feedback, mas não substituem a
  máquina de estados.

### Responsabilidades proibidas
- Nenhum `State` conhece `AnimationController` diretamente.
- Nenhum `State` dispara evento específico para animação.
- Nenhum `MovementComponent`, `HealthComponent` ou `State` deve chamar
  `animation.play(...)` diretamente.

### Preparação para futuro
- A camada visual fica pronta para migração para `AnimationTree`,
  `AnimatedSprite2D`, `Spine 2D` ou qualquer sistema equivalente sem
  alterar o contrato do `Player`.

---

## Próxima entrada planejada: Etapa 7.4 — DodgeComponent
