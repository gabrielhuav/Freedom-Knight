# Freedom Knight — Story Mode: Phase 1

**Status: design proposal with a standalone playable prototype.**

> This proposal is kept as a design reference. It is not the Story Mode implemented in the game: the Story Mode in `freedom-knight/` tells a different story. The prototype runs on desktop with Godot 4.6.3; Android testing and integration with the game remain pending.

[Stage 1-1](#stage-1-1--reconocimiento) · [Stage 1-2](#stage-1-2--camino-al-campamento) · [Stage 1-3](#stage-1-3--el-centro-del-campamento) · [Stage 1-4](#stage-1-4--la-ruta-de-escape) · [Temporary ending](#temporary-ending) · [Prototype](#playable-prototype-work-in-progress)

## Objective and process

The first phase defines the narrative of the Kingdom of Harmony and divides the opening chapter into four stages. Each stage was planned with three visual mockups: narrative, gameplay and completion. The design establishes a medieval aesthetic with parchment and purple banners, mobile controls, health, objectives, stars and rewards. A final temporary screen indicates future expansion.

## Stage 1-1 — Reconocimiento

**Narrative:** El Inicio del Conflicto: the Kingdom of Harmony has lived in peace through music, but a mysterious dissonance threatens its balance. The knight and allies must discover its origin.

**Gameplay concept:** Open grassy area, three guards, mobile joystick, attack and guard controls, health hearts and objectives panel.

**Objectives:** Derrota a todos los guardias (3 targets); Avanza hacia el campamento.

**Completion concept:** three-star maximum, retry/continue, maximum planned reward of 50 coins and 1 gem.

### Narrative screen

![Stage 1-1 — Narrative screen](prototype/assets/Etapa1DelModoHistoria_Parrafo.jpeg)

### Gameplay concept

![Stage 1-1 — Gameplay concept](prototype/assets/Etapa1DelModoHistoria_Juego.jpeg)

### Completion screen

![Stage 1-1 — Completion screen](prototype/assets/Etapa1DelModoHistoria_FinDeLaEtapa.jpeg)

## Stage 1-2 — Camino al Campamento

**Narrative:** After repelling the first attack, the knight follows the intruders' trail to a forest camp to discover information about the dissonance.

**Gameplay concept:** Forest path, fences, five guards, a tent and a preview of the next stage.

**Objectives:** Derrota a todos los enemigos (5 targets); Llega al campamento.

**Completion concept:** three-star maximum, retry/continue, maximum planned reward of 75 coins and 2 gems.

### Narrative screen

![Stage 1-2 — Narrative screen](prototype/assets/Etapa2DelModoHistoria_Parrafo.jpeg)

### Gameplay concept

![Stage 1-2 — Gameplay concept](prototype/assets/Etapa2DelModoHistoria_Juego.jpeg)

### Completion screen

![Stage 1-2 — Completion screen](prototype/assets/Etapa2DelModoHistoria_FinDeLaEtapa.jpeg)

## Stage 1-3 — El Centro del Campamento

**Narrative:** The knight reaches the enemy camp, where a commander coordinates the troops. The knight must confront them and discover their plans.

**Gameplay concept:** Campfire, tents, watchtowers, guards and a stronger commander. Only the commander counts toward the combat objective.

**Objectives:** Derrota al comandante (1 target); Libera el camino hacia la salida.

**Completion concept:** three-star maximum, retry/continue, maximum planned reward of 100 coins and 3 gems.

### Narrative screen

![Stage 1-3 — Narrative screen](prototype/assets/Etapa3DelModoHistoria_Parrafo.jpeg)

### Gameplay concept

![Stage 1-3 — Gameplay concept](prototype/assets/Etapa3DelModoHistoria_Juego.jpeg)

### Completion screen

![Stage 1-3 — Completion screen](prototype/assets/Etapa3DelModoHistoria_FinDeLaEtapa.jpeg)

## Stage 1-4 — La Ruta de Escape

**Narrative:** After the commander falls, the knight uses the confusion to escape with the information discovered, while enemies regroup to stop the escape.

**Gameplay concept:** Forest at dusk, bridge, river, seven enemies including guards and magical enemies. The result design previews Ancient Ruins (Stage 1-5), not implemented in this phase.

**Objectives:** Derrota a todos los enemigos (7 targets); Llega al punto de huida.

**Completion concept:** three-star maximum, retry/continue, maximum planned reward of 150 coins and 5 gems.

### Narrative screen

![Stage 1-4 — Narrative screen](prototype/assets/Etapa4DelModoHistoria_Parrafo.jpeg)

### Gameplay concept

![Stage 1-4 — Gameplay concept](prototype/assets/Etapa4DelModoHistoria_Juego.jpeg)

### Completion screen

![Stage 1-4 — Completion screen](prototype/assets/Etapa4DelModoHistoria_FinDeLaEtapa.jpeg)

## Temporary ending

The chapter ends after Stage 1-4 with “¡Más etapas próximamente!”. The fifth stage is a future expansion, not part of the current prototype.

![Temporary ending — More stages coming soon](prototype/assets/FinDeLasEtapas.jpeg)

## Progression foundation

Narrative → real-time prototype combat → results → next narrative → temporary ending.

- The player moves, attacks nearby enemies and blocks attacks while guard energy remains.
- Enemy defeat and approaching the exit are actual game events. Complete at least one of the two objectives to finish; reaching the exit with partial combat progress earns two stars, both objectives earn three. Stage 1-3 counts only the commander.
- Pause/resume, retry, defeat and stage progression are handled in the prototype. Rewards are calculated for display only; no inventory or persistence is connected.

## Playable prototype (work in progress)

Open `prototype/project.godot` independently in Godot 4.6 and press F5. Use WASD or arrow keys to move, Space to attack, hold Shift to defend, E to interact/finish, and Escape to pause. On a touch display use the joystick and attack, defense and action buttons. The narrative uses the supplied mockups; gameplay is drawn separately using existing Freedom Knight sprite sheets and new arena layouts. Results and stars are calculated from gameplay rather than a fixed image. With Godot 4.6.3 on desktop, the prototype runs the full flow with the keyboard. Touch controls on a device, Android and integration with the game have not been tested.

## Next steps

Verify touch controls and Android, and refine maps and enemy animations. If parts of this proposal are adopted, such as stars and rewards, bring them into the game's Story Mode and its existing player and enemy scenes. No updated APK is included.
