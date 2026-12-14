<p align="center"><a href="README.md">English</a> · <b>Español</b></p>

<p align="center">
  <img src="docs/screenshots/banner.jpg" alt="Arte de título de Freedom Knight: un castillo en pixel art sobre un acantilado bajo un cielo tormentoso" width="100%">
</p>

<p align="center">
  <b>Un RPG de acción en pixel art para Android, hecho con Godot 4.</b><br>
  Recorre una historia de tres capítulos, sobrevive a las oleadas del Arcade, enfrenta jefes uno tras otro o juega en equipo por Wi-Fi local.
</p>

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.richycm.freedomknight"><img alt="Disponible en Google Play" src="https://play.google.com/intl/en_us/badges/static/images/badges/es-419_badge_web_generic.png" height="72"></a>
</p>

<p align="center">
  <img alt="Versión 1.4" src="https://img.shields.io/badge/versi%C3%B3n-1.4-E8A33D?style=for-the-badge">
  <img alt="Godot 4.6.3" src="https://img.shields.io/badge/Godot-4.6.3-478CBF?style=for-the-badge&logo=godotengine&logoColor=white">
  <img alt="Android API 24 a 36" src="https://img.shields.io/badge/Android-API_24%E2%80%9336-3DDC84?style=for-the-badge&logo=android&logoColor=white">
  <a href="LICENSE"><img alt="Licencia MIT" src="https://img.shields.io/badge/licencia-MIT-lightgrey?style=for-the-badge"></a>
  <a href="https://github.com/gabrielhuav/Freedom-Knight/actions/workflows/godot-checks.yml"><img alt="Godot checks" src="https://github.com/gabrielhuav/Freedom-Knight/actions/workflows/godot-checks.yml/badge.svg?branch=main"></a>
</p>

<p align="center">
  <a href="#-capturas">Capturas</a> ·
  <a href="#-modos-de-juego">Modos de juego</a> ·
  <a href="#-historia">Historia</a> ·
  <a href="#-controles">Controles</a> ·
  <a href="#-correr-el-proyecto">Correr el proyecto</a> ·
  <a href="#-arquitectura">Arquitectura</a> ·
  <a href="#-contribuir">Contribuir</a>
</p>

---

## ✨ Lo más destacado

- **Modo Historia** con tres capítulos, diálogos con retratos, un aliado que pelea a tu lado, tiendas y dos grandes jefes: el Guardián de las Sombras y Ascuarión, el dragón del Lord.
- **Arcade**: oleadas sin fin, puntaje y récord en solitario, vidas que dependen de la dificultad y tácticas de veterano para los enemigos en Difícil.
- **Boss Rush**: un jefe tras otro.
- **Multijugador LAN**: crea o únete a una arena cooperativa en la misma red Wi-Fi, sin servidores ni internet.
- **Combate completo**: espada, guardia con escudo, sprint, pociones, niveles, oro y equipo que sueltan los enemigos.
- **Pensado para pantallas táctiles**: joystick virtual y botones en pantalla, con soporte para teclado y control.
- El juego está en **español**.

## 📸 Capturas

Tomadas de la versión 1.4 a la resolución nativa del juego, 1200×675.

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-volcano.png" alt="Capítulo 3: el caballero y Aldric en un volcán cruzado por ríos de lava mientras el duende Grukk espera cerca" width="100%"><br>
      <sub><b>Capítulo 3 · Las Tierras de Fuego</b>: cruzando el volcán con Aldric mientras Grukk los sigue para vender pociones</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-dragon-fight.png" alt="El caballero pelea contra Ascuarión, un dragón rojo, con barra de vida de jefe y el objetivo Derrota a Ascuarión" width="100%"><br>
      <sub><b>Pelea de jefe</b>: Ascuarión, el dragón del Lord, vigila el único puente</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-shadow-guardian.png" alt="Un cuadro de diálogo con el retrato del Guardián de las Sombras frente al jefe gigante encapuchado" width="100%"><br>
      <sub><b>Cada jefe tiene su entrada</b>: Varek, el Guardián de las Sombras, fue el maestro de Aldric</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-shop.png" alt="La tienda de Grukk con poción de vida, sopa picante, armadura de acero y espada de las sombras con sus precios en oro" width="100%"><br>
      <sub><b>Tiendas</b>: gasta el oro que sueltan los enemigos en pociones, comida, armaduras y armas</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-hard.png" alt="El caballero rodeado por cuatro soldados enemigos en la arena del Arcade" width="100%"><br>
      <sub><b>Arcade en Difícil</b>: una sola vida contra enemigos veteranos</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-boss-rush.png" alt="El caballero ataca al Guardián de las Sombras en la arena del Boss Rush" width="100%"><br>
      <sub><b>Boss Rush</b>: el dragón, el Guardián de las Sombras y el jefe de piso, uno tras otro</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>Más capturas</b> (menús, diálogos y selección de dificultad)</summary>
<br>
<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/title-screen.jpg" alt="Menú principal con el logo de Freedom Knight y los botones Modo Historia, Arcade, Continuar Partida y Configuración" width="100%"><br>
      <sub><b>Menú principal</b></sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-chapter-title.png" alt="Tarjeta de título: Capítulo 1, La aldea en ruinas" width="100%"><br>
      <sub><b>Capítulo 1 · La aldea en ruinas</b></sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-dialogue.png" alt="El retrato del caballero y una línea de diálogo que pregunta por qué no suena la campana de la aldea" width="100%"><br>
      <sub><b>Diálogos</b> con retratos y texto que se escribe solo</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/story-dragon-intro.png" alt="El dragón Ascuarión se presenta en un cuadro de diálogo sobre un campo de lava" width="100%"><br>
      <sub><b>La entrada de Ascuarión</b></sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-modes.png" alt="Menú de Arcade con las opciones Solitario, Multijugador y Boss Rush" width="100%"><br>
      <sub><b>Menú de Arcade</b>: Solitario, multijugador LAN y Boss Rush</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/arcade-difficulty.jpg" alt="Selección de dificultad con Fácil, Medio y Difícil sobre el arte del castillo" width="100%"><br>
      <sub><b>Selección de dificultad</b></sub>
    </td>
  </tr>
</table>
</details>

## 🎮 Modos de juego

| Modo | Qué es |
|---|---|
| **Historia** | Tres capítulos con diálogos, objetivos, oleadas de enemigos, tiendas y jefes. El avance se guarda por capítulo, así que puedes continuar desde el menú. |
| **Arcade · Solitario** | Oleadas sin fin en una arena. Sumas puntos y persigues tu récord; la dificultad sube conforme avanzas y aparecen jefes cuando derrotas suficientes enemigos. |
| **Boss Rush** | Un jefe al azar tras otro: el dragón, el Guardián de las Sombras o el jefe de piso. |
| **Arcade · Multijugador LAN** | Un teléfono crea la partida y hasta tres más en la misma red Wi-Fi se unen desde la lista de partidas abiertas. Juegan juntos la arena del Arcade. |

**La dificultad** define tus vidas en el Arcade, que se ven en pantalla: **Fácil** da 3, **Medio** 2 y **Difícil** 1. En las partidas en solitario, Difícil además les da tácticas de veterano a los enemigos.

## 📖 Historia

| Capítulo | Dónde | Qué pasa |
|---|---|---|
| **1 · La aldea en ruinas** | Tu aldea natal | Vuelves de la frontera y la encuentras en ruinas. Rechaza a los saqueadores, conoce a Aldric y al hermano Tomás, y enfrenta a Grukk, el rey de los duendes. |
| **2 · Las Tierras Oscuras** | Bosques oscuros y un desfiladero | Cruza territorio enemigo con Aldric, sobrevive a una emboscada en el desfiladero y derrota a Varek, el Guardián de las Sombras. |
| **3 · Las Tierras de Fuego** | Un volcán | Avanza entre tropas templadas en el fuego y derrota a Ascuarión, el dragón que vigila el camino a la fortaleza del Lord. |

En el camino juntas oro y equipo, y compras pociones, comida, armaduras y armas al hermano Tomás y a Grukk.

## 👆 Controles

| Acción | Táctil | Teclado | Control |
|---|---|---|---|
| Moverse | Joystick virtual | WASD o flechas | Cruceta |
| Sprint | Doble toque en una dirección | Doble toque en una dirección | Doble toque en una dirección |
| Atacar | Botón de espada | Espacio | X (botón izquierdo) |
| Guardia | Botón de escudo | M | — |
| Interactuar, hablar, comprar, siguiente línea | Botón de mano | Enter | A (botón inferior) |
| Tomar una poción | Botón de poción | R | Y (botón superior) |
| Mochila | Ícono de mochila | I | — |
| Pausa | Botón de menú | Esc, Retroceso o Q | Start |

## 🚀 Correr el proyecto

1. Instala **Godot 4.6.3**, la versión estándar (no la .NET). Quédate en la serie 4.6.x: abrir el proyecto con 4.7 reescribe `project.godot`.
   ```powershell
   winget install --id GodotEngine.GodotEngine --version 4.6.3
   ```
2. Clona el repositorio. Es pesado (unos 870 MB) porque guarda en git APK y AAB de versiones viejas.
   ```bash
   git clone https://github.com/gabrielhuav/Freedom-Knight.git
   ```
3. En Godot, importa **`freedom-knight/project.godot`**. El proyecto de Godot vive en la subcarpeta `freedom-knight/`, no en la raíz del repositorio.
4. Presiona **F5**. El juego arranca en el menú principal.

Desde la línea de comandos, con el ejecutable de consola de Godot:

```bash
godot --headless --path freedom-knight --import   # importar los assets tras un clon nuevo
godot --path freedom-knight                       # correr el juego
```

### Compilaciones para Android

`freedom-knight/export_presets.cfg` tiene un preset de **Android** (AAB firmado, `arm64-v8a`, SDK mínimo 24, SDK objetivo 36, paquete `com.richycm.freedomknight`) y otros de **Windows Desktop** y **Web**. Las versiones firmadas leen el keystore de las variables de entorno `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` y `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`, así la contraseña nunca queda escrita en un archivo. Nunca subas keystores, `export_credentials.cfg` ni binarios de exportación nuevos. El proceso completo de publicación está en [`README for IAS/README.md`](README%20for%20IAS/README.md).

## 🧩 Arquitectura

Freedom Knight es **GDScript** puro, sin C# ni addons. Usa el renderer Forward+ y un viewport horizontal de 1200×675 que se estira para llenar cualquier pantalla.

```mermaid
flowchart LR
    M["Menú principal<br/>MainMenu.tscn"] -->|Modo Historia| I["Narración inicial<br/>C1_inicio.tscn"]
    I --> C1["Capítulo 1<br/>Mapa/1.tscn"]
    C1 --> C2["Capítulo 2<br/>Historia/capitulo_2.tscn"]
    C2 --> C3["Capítulo 3<br/>Historia/capitulo_3.tscn"]
    M -->|Continuar| S[("Partidas guardadas<br/>user://saves/")]
    M -->|Arcade| A["Menú de Arcade<br/>ArcadeMenu.tscn"]
    A -->|Solitario · Boss Rush · LAN| E["Arena<br/>escenario_pruebas.tscn"]
```

Tres **autoloads** guardan todo lo que debe sobrevivir a un cambio de escena:

| Autoload | Función |
|---|---|
| `SaveManager` | Estado global (nombre del jugador, modo, dificultad, récord) y partidas guardadas en `user://saves/`. |
| `NetworkManager` | Multijugador LAN de hasta cuatro jugadores: descubrimiento por broadcast UDP en el puerto 8911 y la partida por `ENetMultiplayerPeer` en el puerto 8910. |
| `PlayerRegistry` | Relaciona los peer ID de red con los nodos de cada jugador; los enemigos lo usan para encontrar al jugador más cercano. |

Los capítulos de la historia comparten `Scripts/historia/capitulo_base.gd` (diálogos, objetivos, oleadas, tiendas, botín y puntos de reaparición), y el avance de capítulos se guarda en `user://historia.cfg`.

```text
.
├── freedom-knight/            # proyecto de Godot 4.6 (abre esta carpeta)
│   ├── project.godot          # configuración del motor y autoloads
│   ├── export_presets.cfg     # presets de Android, Windows Desktop y Web
│   ├── Managers/              # SaveManager
│   ├── Scripts/               # menús, red y modo Historia (historia/, mapa/)
│   ├── Scenes/                # UI, personajes, enemigos, mapas y capítulos
│   └── Imagenes/ · SpritesDelJuego/ · Sonidos/ · Botones_Iconos/
├── docs/
│   ├── screenshots/           # imágenes de estos README
│   └── story-mode/            # propuesta de diseño del modo Historia y su prototipo jugable
├── README for IAS/            # documentación técnica para colaboradores y asistentes de IA
├── .github/workflows/         # CI "Godot checks": importación, recursos y arranque
├── AGENTS.md · CONTRIBUTING.md
├── Freedomknight1.0/ · *.apk  # compilaciones históricas guardadas en git (no agregues más)
└── LICENSE                    # MIT
```

## 🤝 Contribuir

- Todo cambio llega a `main` mediante un **Pull Request**; nadie hace push directo a `main`. Los títulos y las descripciones de los PR se escriben en inglés.
- Usa **Godot 4.6.x** y no migres la versión del motor como efecto secundario de editar escenas.
- Prueba las funciones que toques y sus regresiones. Indica qué pruebas fueron automáticas y cuáles se hicieron en un Android físico o por LAN.
- Nunca subas keystores, credenciales ni binarios de exportación nuevos.

Las reglas completas están en [`AGENTS.md`](AGENTS.md) y [`CONTRIBUTING.md`](CONTRIBUTING.md). Si eres nuevo, empieza por la [guía de desarrollo](README%20for%20IAS/onboarding-desarrolladores.md).

## 📚 Documentación

| Documento | Qué contiene |
|---|---|
| [`README for IAS/README.md`](README%20for%20IAS/README.md) | Contexto técnico, herramientas de compilación, publicación en Google Play y reglas para asistentes de IA |
| [`README for IAS/onboarding-desarrolladores.md`](README%20for%20IAS/onboarding-desarrolladores.md) | Guía de desarrollo: instalación, mapa del código, flujo de escenas y trampas conocidas |
| [`README for IAS/acceso-produccion-freedomknight.md`](README%20for%20IAS/acceso-produccion-freedomknight.md) | La solicitud de acceso a producción de Google Play enviada en agosto de 2026 |
| [`README for IAS/plantilla-acceso-produccion-play.md`](README%20for%20IAS/plantilla-acceso-produccion-play.md) | Una plantilla reutilizable para esa solicitud |
| [`docs/story-mode/`](docs/story-mode/README.md) | Propuesta de diseño del modo Historia y su prototipo jugable |

## 📅 Historial de versiones

| Versión | Código | Fecha | Lo principal |
|---|---|---|---|
| **1.4** | 6 | 2026-12-07 | Modo Historia con tres capítulos, puntaje en solitario en Arcade, enemigos más listos en Difícil, vidas en pantalla y correcciones de pausa, reaparición, pociones y guardado |
| 1.3.1 | 5 | 2026-08-20 | Permisos de red para que el multijugador LAN funcione en Android |
| 1.3 | 4 | 2026-08-15 | API objetivo 36, oleadas de Arcade, Boss Rush, tres dificultades, multijugador LAN, enemigos y mapas nuevos, gata compañera |
| Anteriores | 1–3 | 2026-06-12 a 06-22 | Primeras compilaciones en Google Play |

## 📍 Estado y limitaciones conocidas

- **La 1.4 está publicada en Google Play**, en producción y en prueba cerrada (desde el 2026-12-07). La disponibilidad depende del país.
- El modo Historia tiene tres capítulos y el menú todavía lo marca *en desarrollo*.
- El descubrimiento y la partida LAN entre dos teléfonos en la misma red Wi-Fi siguen pendientes de probar en dispositivos físicos. Si el anfitrión nunca aparece en la lista, lo primero que hay que probar es activar el permiso `change_wifi_multicast_state`.
- Desde la API objetivo 36, Android 16 siempre dibuja de borde a borde. El juego corre en modo inmersivo, pero conviene revisar el diseño en teléfonos con Android 15 o superior y notch.
- Los cerca de 870 MB de compilaciones históricas en git hacen lento el clonado. Limpiarlos implica reescribir el historial, y eso lo decide el equipo.

## 👥 Créditos

Freedom Knight lo creó [richycm](https://github.com/richycm) con su equipo, y sigue creciendo con Pull Requests. Gracias a todas las personas que han contribuido:
[richycm](https://github.com/richycm) ·
[gabrielhuav](https://github.com/gabrielhuav) ·
[Dvan88](https://github.com/Dvan88) ·
[Gerard12121](https://github.com/Gerard12121) ·
[juan-blanco04](https://github.com/juan-blanco04) ·
[DiegxMG](https://github.com/DiegxMG) ·
[Chieloni](https://github.com/Chieloni) ·
[EsaulTellez](https://github.com/EsaulTellez) ·
[sofiaortegar01](https://github.com/sofiaortegar01)
y [todas las personas del historial](https://github.com/gabrielhuav/Freedom-Knight/graphs/contributors).

## 📄 Licencia

[MIT](LICENSE) © 2026 Ricardo Carmona Martínez.

## 🔁 Mantener este README al día

Este README tiene un gemelo en inglés, [`README.md`](README.md). Cuando un cambio se nota al jugar:

- Actualiza **los dos** README en el mismo Pull Request. Un dato distinto entre ellos es un bug.
- Agrega la versión al **Historial de versiones** y saca lo ya resuelto de **Estado y limitaciones conocidas**.
- Reemplaza las imágenes afectadas en `docs/screenshots/` (1200×675, capturadas del juego). PNG funciona mejor para el juego y JPEG para el arte pintado.
- Deja los detalles técnicos en `README for IAS/` y enlázalos desde aquí.
