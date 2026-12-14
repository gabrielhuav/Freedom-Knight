<p align="center"><b>English</b> · <a href="README.es.md">Español</a></p>

<p align="center">
  <img src="docs/screenshots/banner.jpg" alt="Freedom Knight title art: a pixel-art castle on a cliff under a stormy sky" width="100%">
</p>

<p align="center">
  <b>A pixel-art action RPG for Android, made with Godot 4.</b><br>
  Fight through a three-chapter story, survive Arcade waves, take on back-to-back bosses, or team up over local Wi-Fi.
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.richycm.freedomknight"><img alt="Get it on Google Play" src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" height="72"></a>
</p>

<p align="center">
  <img alt="Version 1.4" src="https://img.shields.io/badge/version-1.4-E8A33D?style=for-the-badge">
  <img alt="Godot 4.6.3" src="https://img.shields.io/badge/Godot-4.6.3-478CBF?style=for-the-badge&logo=godotengine&logoColor=white">
  <img alt="Android API 24 to 36" src="https://img.shields.io/badge/Android-API_24%E2%80%9336-3DDC84?style=for-the-badge&logo=android&logoColor=white">
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-lightgrey?style=for-the-badge"></a>
  <a href="https://github.com/gabrielhuav/Freedom-Knight/actions/workflows/godot-checks.yml"><img alt="Godot checks" src="https://github.com/gabrielhuav/Freedom-Knight/actions/workflows/godot-checks.yml/badge.svg?branch=main"></a>
</p>

<p align="center">
  <a href="#-screenshots">Screenshots</a> ·
  <a href="#-game-modes">Game modes</a> ·
  <a href="#-story">Story</a> ·
  <a href="#-controls">Controls</a> ·
  <a href="#-run-it-from-source">Run from source</a> ·
  <a href="#-architecture">Architecture</a> ·
  <a href="#-contributing">Contributing</a>
</p>

---

## ✨ Highlights

- **Story Mode** with three chapters, dialogue with character portraits, an ally who fights beside you, shops and two big bosses: the Shadow Guardian and Ascuarión, the Lord's dragon.
- **Arcade**: endless waves, a solo score and high score, lives that depend on the difficulty, and veteran enemy tactics on Hard.
- **Boss Rush**: one boss after another.
- **LAN multiplayer**: host or join a co-op arena on the same Wi-Fi, with no server or internet needed.
- **A full combat kit**: sword, shield guard, sprint, potions, levels, gold and equipment drops.
- **Touch first**: a virtual joystick and on-screen buttons, plus keyboard and gamepad support.
- The in-game text is in **Spanish**.

## 📸 Screenshots

Captured from version 1.4 at the game's native 1200×675 resolution.

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-volcano.png" alt="Chapter 3: the knight and Aldric on a volcano crossed by lava rivers while Grukk the goblin waits nearby" width="100%"><br>
      <sub><b>Chapter 3 · The Fire Lands</b>: crossing the volcano with Aldric while Grukk tags along to sell potions</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-dragon-fight.png" alt="The knight fights Ascuarión, a red dragon, with a boss health bar and the objective Defeat Ascuarión" width="100%"><br>
      <sub><b>Boss fight</b>: Ascuarión, the Lord's dragon, guards the only bridge</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-shadow-guardian.png" alt="A dialogue box with the Shadow Guardian's portrait in front of the giant hooded boss" width="100%"><br>
      <sub><b>Every boss gets an entrance</b>: Varek, the Shadow Guardian, was Aldric's master</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-shop.png" alt="Grukk's shop listing a health potion, spicy soup, steel armor and the Shadow Sword with gold prices" width="100%"><br>
      <sub><b>Shops</b>: spend the gold enemies drop on potions, food, armor and weapons</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-hard.png" alt="The knight surrounded by four enemy soldiers in the Arcade arena" width="100%"><br>
      <sub><b>Arcade on Hard</b>: one life against veteran enemies</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-boss-rush.png" alt="The knight slashes the Shadow Guardian in the Boss Rush arena" width="100%"><br>
      <sub><b>Boss Rush</b>: the dragon, the Shadow Guardian and the floor boss, back to back</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>More screenshots</b> (menus, dialogue and difficulty select)</summary>
<br>
<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/title-screen.jpg" alt="Main menu with the Freedom Knight logo and the Story Mode, Arcade, Continue and Settings buttons" width="100%"><br>
      <sub><b>Main menu</b></sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-chapter-title.png" alt="Title card reading Chapter 1, The Ruined Village" width="100%"><br>
      <sub><b>Chapter 1 · The Ruined Village</b></sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-dialogue.png" alt="The knight's portrait and a dialogue line asking why the village bell is silent" width="100%"><br>
      <sub><b>Dialogue</b> with portraits and typewriter text</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-dragon-intro.png" alt="Ascuarión the dragon introduces itself in a dialogue box over a lava field" width="100%"><br>
      <sub><b>Ascuarión's entrance</b></sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-modes.png" alt="Arcade menu with the Solo, Multiplayer and Boss Rush options" width="100%"><br>
      <sub><b>Arcade menu</b>: Solo, LAN multiplayer and Boss Rush</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-difficulty.jpg" alt="Difficulty select with Easy, Medium and Hard over the castle artwork" width="100%"><br>
      <sub><b>Difficulty select</b></sub>
    </td>
  </tr>
</table>
</details>

## 🎮 Game modes

| Mode | What it is |
|---|---|
| **Story** | Three chapters with dialogue, objectives, waves of enemies, shops and bosses. Progress is saved per chapter, so you can continue from the menu. |
| **Arcade · Solo** | Endless waves in an arena. You earn a score and chase your high score; difficulty rises as you go, and bosses join once you have defeated enough enemies. |
| **Boss Rush** | One random boss after another: the dragon, the Shadow Guardian or the floor boss. |
| **Arcade · LAN multiplayer** | One phone hosts and up to three more on the same Wi-Fi join from a list of open games. You play the Arcade arena together. |

**Difficulty** sets your Arcade lives, shown on screen: **Easy** gives 3, **Medium** 2 and **Hard** 1. In solo games, Hard also gives enemies veteran tactics.

## 📖 Story

| Chapter | Where | What happens |
|---|---|---|
| **1 · La aldea en ruinas** (The Ruined Village) | Your home village | You come back from the border to find it in ruins. Fight off the raiders, meet Aldric and Brother Tomás, and face Grukk, king of the goblins. |
| **2 · Las Tierras Oscuras** (The Dark Lands) | Dark forests and a canyon | Cross enemy land with Aldric, survive an ambush in the canyon and defeat Varek, the Shadow Guardian. |
| **3 · Las Tierras de Fuego** (The Fire Lands) | A volcano | Push through troops hardened in fire and defeat Ascuarión, the dragon guarding the way to the Lord's fortress. |

Along the way you collect gold and equipment and buy potions, food, armor and weapons from Brother Tomás and Grukk.

## 👆 Controls

| Action | Touch | Keyboard | Gamepad |
|---|---|---|---|
| Move | Virtual joystick | WASD or arrow keys | D-pad |
| Sprint | Double-tap a direction | Double-tap a direction | Double-tap a direction |
| Attack | Sword button | Space | X (left face button) |
| Guard | Shield button | M | — |
| Interact, talk, shop, next line | Hand button | Enter | A (bottom face button) |
| Drink a potion | Potion button | R | Y (top face button) |
| Backpack | Backpack icon | I | — |
| Pause | Menu button | Esc, Backspace or Q | Start |

## 🚀 Run it from source

1. Install **Godot 4.6.3**, the standard build (not .NET). Stay on the 4.6.x series: opening the project with 4.7 rewrites `project.godot`.
   ```powershell
   winget install --id GodotEngine.GodotEngine --version 4.6.3
   ```
2. Clone the repository. It is large (about 870 MB) because old APK and AAB builds are kept in git.
   ```bash
   git clone https://github.com/gabrielhuav/Freedom-Knight.git
   ```
3. In Godot, import **`freedom-knight/project.godot`**. The Godot project lives in the `freedom-knight/` subfolder, not at the repository root.
4. Press **F5**. The game starts at the main menu.

From the command line, with the console build of Godot:

```bash
godot --headless --path freedom-knight --import   # import assets after a fresh clone
godot --path freedom-knight                       # run the game
```

### Android builds

`freedom-knight/export_presets.cfg` has an **Android** preset (signed AAB, `arm64-v8a`, min SDK 24, target SDK 36, package `com.richycm.freedomknight`) plus **Windows Desktop** and **Web** presets. Signed releases read the keystore from the `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` and `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` environment variables, so the password never ends up in a file. Never commit keystores, `export_credentials.cfg` or new export binaries. The full release workflow is in [`README for IAS/README.md`](README%20for%20IAS/README.md).

## 🧩 Architecture

Freedom Knight is plain **GDScript**, with no C# and no addons. It uses the Forward+ renderer and a 1200×675 landscape viewport that stretches to fit any screen.

```mermaid
flowchart LR
    M["Main menu<br/>MainMenu.tscn"] -->|Story Mode| I["Intro narration<br/>C1_inicio.tscn"]
    I --> C1["Chapter 1<br/>Mapa/1.tscn"]
    C1 --> C2["Chapter 2<br/>Historia/capitulo_2.tscn"]
    C2 --> C3["Chapter 3<br/>Historia/capitulo_3.tscn"]
    M -->|Continue| S[("Save slots<br/>user://saves/")]
    M -->|Arcade| A["Arcade menu<br/>ArcadeMenu.tscn"]
    A -->|Solo · Boss Rush · LAN| E["Arena<br/>escenario_pruebas.tscn"]
```

Three **autoloads** hold everything that must survive a scene change:

| Autoload | Role |
|---|---|
| `SaveManager` | Global state (player name, game mode, difficulty, high score) and save slots in `user://saves/`. |
| `NetworkManager` | LAN multiplayer for up to four players: UDP broadcast discovery on port 8911 and the match itself over `ENetMultiplayerPeer` on port 8910. |
| `PlayerRegistry` | Maps network peer IDs to player nodes; enemies use it to find the nearest player. |

The Story chapters share `Scripts/historia/capitulo_base.gd` (dialogue, objectives, waves, shops, loot, checkpoints), and chapter progress is saved in `user://historia.cfg`.

```text
.
├── freedom-knight/            # Godot 4.6 project (open this folder)
│   ├── project.godot          # engine settings and autoloads
│   ├── export_presets.cfg     # Android, Windows Desktop and Web presets
│   ├── Managers/              # SaveManager
│   ├── Scripts/               # menus, networking and Story Mode (historia/, mapa/)
│   ├── Scenes/                # UI, characters, enemies, maps and story chapters
│   └── Imagenes/ · SpritesDelJuego/ · Sonidos/ · Botones_Iconos/
├── docs/
│   ├── screenshots/           # images used in these READMEs
│   └── story-mode/            # Story Mode design proposal and playable prototype
├── README for IAS/            # technical docs for contributors and AI assistants (Spanish)
├── .github/workflows/         # "Godot checks" CI: import, resources and startup
├── AGENTS.md · CONTRIBUTING.md
├── Freedomknight1.0/ · *.apk  # historical builds kept in git (do not add new ones)
└── LICENSE                    # MIT
```

## 🤝 Contributing

- Every change reaches `main` through a **pull request**; nobody pushes to `main` directly. PR titles and descriptions are written in English.
- Use **Godot 4.6.x** and don't migrate the engine version as a side effect of editing scenes.
- Test the features you touch and their regressions. Say which checks were automated and which ran on a physical Android device or over LAN.
- Never commit keystores, credentials or new export binaries.

The full rules are in [`AGENTS.md`](AGENTS.md) and [`CONTRIBUTING.md`](CONTRIBUTING.md). New contributors should start with the [developer guide](README%20for%20IAS/onboarding-desarrolladores.md), in Spanish.

## 📚 Documentation

| Document | What it covers |
|---|---|
| [`README for IAS/README.md`](README%20for%20IAS/README.md) | Technical context, build toolchain, Google Play releases and rules for AI assistants |
| [`README for IAS/onboarding-desarrolladores.md`](README%20for%20IAS/onboarding-desarrolladores.md) | Developer guide: setup, code map, scene flow and known pitfalls |
| [`README for IAS/acceso-produccion-freedomknight.md`](README%20for%20IAS/acceso-produccion-freedomknight.md) | The Google Play production-access request sent in August 2026 |
| [`README for IAS/plantilla-acceso-produccion-play.md`](README%20for%20IAS/plantilla-acceso-produccion-play.md) | A reusable template for that request |
| [`docs/story-mode/`](docs/story-mode/README.md) | Story Mode design proposal and its playable prototype |

## 📅 Release history

| Version | Code | Date | Highlights |
|---|---|---|---|
| **1.4** | 6 | 2026-12-07 | Story Mode with three chapters, Arcade solo score, smarter enemies on Hard, lives shown on screen, fixes to pause, respawn, potions and saving |
| 1.3.1 | 5 | 2026-08-20 | Network permissions so LAN multiplayer works on Android |
| 1.3 | 4 | 2026-08-15 | Target API 36, Arcade waves, Boss Rush, three difficulties, LAN multiplayer, new enemies and maps, cat companion |
| Earlier | 1–3 | 2026-06-12 to 06-22 | First Google Play builds |

## 📍 Status and known limitations

- **1.4 is live on Google Play** in production and closed testing (since 2026-12-07). Availability varies by country.
- Story Mode has three chapters, and the menu still labels it *en desarrollo* (in development).
- LAN discovery and play between two phones on the same Wi-Fi still need a check on physical devices. If the host never shows up in the list, the first thing to try is enabling the `change_wifi_multicast_state` permission.
- Since target API 36, Android 16 always draws edge to edge. The game runs in immersive mode, but layouts should still be checked on Android 15+ phones with a notch.
- The roughly 870 MB of historical builds in git make cloning slow. Cleaning them up means rewriting history, which is a team decision.

## 👥 Credits

Freedom Knight was created by [richycm](https://github.com/richycm) and their team, and it keeps growing through pull requests. Thanks to everyone who has contributed:
[richycm](https://github.com/richycm) ·
[gabrielhuav](https://github.com/gabrielhuav) ·
[Dvan88](https://github.com/Dvan88) ·
[Gerard12121](https://github.com/Gerard12121) ·
[juan-blanco04](https://github.com/juan-blanco04) ·
[DiegxMG](https://github.com/DiegxMG) ·
[Chieloni](https://github.com/Chieloni) ·
[EsaulTellez](https://github.com/EsaulTellez) ·
[sofiaortegar01](https://github.com/sofiaortegar01)
and [everyone in the history](https://github.com/gabrielhuav/Freedom-Knight/graphs/contributors).

## 📄 License

[MIT](LICENSE) © 2026 Ricardo Carmona Martínez.

## 🔁 Keeping this README current

This README has a Spanish twin, [`README.es.md`](README.es.md). When a change is visible to players:

- Update **both** READMEs in the same pull request. A fact that differs between them is a bug.
- Add the release to **Release history** and move fixed items out of **Status and known limitations**.
- Replace the affected images in `docs/screenshots/` (1200×675, captured from the game). PNG works best for gameplay and JPEG for painted artwork.
- Keep the technical details in `README for IAS/` and link to them from here.
