# Contexto del proyecto para asistentes de IA

Documento de referencia con el contexto y **todas las rutas absolutas** tal como están
en esta PC. Escrito el 15 ago 2026, actualizado el 7 dic 2026 (versión 1.4) y el
17 dic 2026 (revisión completa del código, sección 8).

> Antes de actuar, verifica cada dato contra `freedom-knight/project.godot` y
> `freedom-knight/export_presets.cfg`, como pide `AGENTS.md`. Si algo no coincide, manda el
> código y hay que corregir este documento.

**Máquina:** PC de escritorio, Windows 11 Pro (10.0.26300 en dic 2026), NVIDIA RTX 2060 SUPER.
Shell principal: PowerShell 5.1. Usuario: `gabri`.

> Las rutas de abajo son específicas de ESTA máquina. Si lees esto en otra PC,
> verifica cada una antes de usarla.

---

## 1. Qué es el proyecto

**Freedom Knight** — videojuego 2D hecho en **Godot 4.6**, publicado en Google Play.

- **GDScript puro.** 50 archivos `.gd` versionados, unas 13 300 líneas (dic 2026), cero C#,
  cero addons. No hace falta .NET SDK.
- **Modos:** Historia (tres capítulos), Arcade en solitario con oleadas, Boss Rush y
  multijugador LAN. Las dificultades Fácil, Medio y Difícil se guardan en
  `SaveManager.dificultad_juego` (0, 1, 2).
- **Renderer:** Forward Plus. Viewport 1200x675, `stretch/mode=canvas_items`.
- **Orientación:** horizontal (`window/handheld/orientation=4`).
- **Escena principal:** `Scenes/UI/MainMenu.tscn` (referida como `uid://ccduinat2mb81`).
- **Autoloads** (declarados en `project.godot`):
  - `SaveManager` → `Managers/SaveManager.gd`
  - `NetworkManager` → `Scripts/NetworkManager.gd`
  - `PlayerRegistry` → `Scripts/PlayerRegistry.gd`

Repo en GitHub: https://github.com/gabrielhuav/Freedom-Knight — rama principal `main`.
Es un proyecto de equipo. Empezó con PRs semanales (`Semana1` a `Semana5`, ya integradas en
`main`); hoy todo cambio entra por Pull Request con las reglas de `AGENTS.md`.

### Estructura

El **proyecto de Godot NO está en la raíz del repo**, está en la subcarpeta `freedom-knight/`.
La raíz tiene los README, las reglas del repo, la documentación y APK históricos.

```
Freedom-Knight/                 <- raíz del repo (~870 MB de APK/AAB versionados)
├── freedom-knight/             <- AQUÍ está el project.godot
│   ├── project.godot
│   ├── export_presets.cfg
│   ├── Scenes/  (Cinematica, Efectos, Historia, Mapa, UI)
│   ├── Scripts/ (ArcadeMenu, C1_inicio, MainMenu, NetworkManager, PlayerRegistry, historia/, mapa/)
│   ├── Managers/ (SaveManager.gd)
│   ├── Imagenes/, SpritesDelJuego/, Sonidos/, Botones_Iconos/
│   └── android/                <- plantilla de compilación de Gradle (NO versionada)
├── docs/                       <- capturas de los README y diseño del modo Historia
├── .github/                    <- CODEOWNERS y el CI "Godot checks" (sección 3)
├── Freedomknight1.0/           <- AAB/APK viejos versionados; no agregar nuevos
├── README.md, README.es.md     <- presentación pública (inglés y español)
├── AGENTS.md, CONTRIBUTING.md  <- reglas para asistentes y colaboradores
└── README for IAS/             <- este documento
```

---

## 2. Rutas absolutas en esta PC

### Proyecto

| Qué | Ruta |
|---|---|
| Raíz del repo | `C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight` |
| **Proyecto Godot** (`--path`) | `C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight\freedom-knight` |
| `project.godot` | `C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight\freedom-knight\project.godot` |
| `export_presets.cfg` | `C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight\freedom-knight\export_presets.cfg` |
| Plantilla Gradle Android | `C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight\freedom-knight\android\build` |
| Salida de exportación (preset) | `C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight\Freedomknight1.0` (versionada: exporta fuera del repo) |
| Partidas reales del juego | `C:\Users\gabri\AppData\Roaming\Godot\app_userdata\Freedom Knight` (`saves\`, `historia.cfg`) |

### Godot

| Qué | Ruta |
|---|---|
| **Godot editor (GUI)** | `C:\Users\gabri\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64.exe` |
| **Godot consola** (para CLI) | `C:\Users\gabri\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe` |
| Plantillas de exportación | `C:\Users\gabri\AppData\Roaming\Godot\export_templates\4.6.3.stable` |
| Ajustes del editor | `C:\Users\gabri\AppData\Roaming\Godot\editor_settings-4.6.tres` |
| Keystore de **debug** | `C:\Users\gabri\AppData\Roaming\Godot\keystores\debug.keystore` |

**Versión exacta instalada:** `4.6.3.stable.official.7d41c59c4`, instalada con
`winget install --id GodotEngine.GodotEngine --version 4.6.3`.

> **Importante — no actualizar a Godot 4.7.** El proyecto declara
> `config/features=PackedStringArray("4.6", "Forward Plus")`. Se eligió 4.6.3 (parche de la
> misma serie) a propósito: abrirlo con 4.7 reescribe `project.godot` y genera conflictos
> en los PRs del equipo. Usar siempre la serie **4.6.x**.

El instalador dejó el alias `godot` en el PATH, pero requiere abrir una **terminal nueva**.

### Cadena de herramientas Android

| Qué | Ruta / valor |
|---|---|
| JDK | `C:\Program Files\Amazon Corretto\jdk21.0.5_11` (OpenJDK 21.0.5 LTS) |
| Android SDK | `D:\Android\Sdk` (ojo: en **D:**, no en la ruta por defecto) |
| Android Studio | `C:\Program Files\Android\Android Studio` |
| aapt2 | `D:\Android\Sdk\build-tools\36.0.0\aapt2.exe` |
| adb | `D:\Android\Sdk\platform-tools\adb.exe` |
| Emulador | `D:\Android\Sdk\emulator\emulator.exe` (el primero toma el serial `emulator-5554`) |
| AVDs (`ANDROID_AVD_HOME`) | `D:\Android\avd`: `EduTycoon_API36_16KB`, `Medium_Phone_API_35`, `Nexus`, `Small_Phone_API_35` |

> **Ojo, hay más de un SDK.** La variable `ANDROID_HOME` apunta a un segundo SDK en
> `G:\Android\Sdk`, y `C:\Users\gabri\AppData\Local\Android\Sdk` también se ha usado para `adb`.
> Godot usa el de `D:`. Comprueba qué SDK toma cada comando.

- **Platforms instaladas:** android-34, android-35, android-36, android-36.1
- **build-tools:** 33.0.1, 34.0.0, 35.0.0, 36.0.0
- **cmdline-tools:** latest
- **NDK: no instalado** — y no hace falta. Godot 4 solo lo necesita para compilar
  plantillas propias o GDExtension nativo, y este proyecto no usa ninguna de las dos.

Godot ya tiene estas rutas configuradas en `editor_settings-4.6.tres`:
`export/android/java_sdk_path` y `export/android/android_sdk_path`.

---

## 3. Comandos

Todos usan el **exe de consola** (el GUI no imprime a stdout). Definir primero:

```powershell
$godot = "C:\Users\gabri\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.6.3-stable_win64_console.exe"
$proj  = "C:\Users\gabri\Documents\GitHub Desktop\Freedom-Knight\freedom-knight"
```

**Abrir el editor:**
```powershell
& $godot -e --path $proj
```

**Correr el juego** (o F5 dentro del editor):
```powershell
& $godot --path $proj
```

**Reimportar assets** (tras un clon limpio; `.godot/` no se versiona):
```powershell
& $godot --headless --path $proj --import
```

**Exportar AAB de debug** (usa el keystore de debug, sin credenciales de release):
```powershell
& $godot --headless --path $proj --export-debug "Android" "C:\ruta\salida\test_debug.aab"
```

### Notas sobre el CLI

- `--install-android-build-template` **no funciona solo**: se cuelga esperando. La ayuda de
  Godot dice "Used in conjunction with --export-release or --export-debug", así que hay que
  pasarlo junto a una exportación. Ya está instalado, no hace falta repetirlo.
- **Godot no termina el proceso cuando se le pasa `--install-android-build-template`**: la
  exportación se completa y el archivo queda bien escrito, pero el proceso se queda vivo a 0%
  de CPU y hay que matarlo a mano. Como la plantilla ya está instalada, omitir ese flag en las
  siguientes exportaciones para evitar el cuelgue.
- La primera compilación de Gradle tarda varios minutos (baja dependencias). Las siguientes
  son de un par de minutos.
- Al cerrar con `--quit-after`, Godot suele imprimir `ObjectDB instances leaked at exit` y
  `N resources still in use at exit`. Es ruido normal de cierre, no un error del juego.

### Pruebas sin tocar las partidas reales

En Windows, `user://` (partidas, logs y ajustes del editor) vive en
`%APPDATA%\Godot\app_userdata\<config/name>`. Antes de cualquier ejecución de Godot fuera del
editor (pruebas headless, emular el CI, sondas), apunta `APPDATA` a una carpeta temporal y usa
una copia del proyecto cuyo `config/name` no sea "Freedom Knight". Al terminar, comprueba que
no apareció nada nuevo en la carpeta real. El 7 dic 2026 una ejecución sin esa redirección
escribió logs en la carpeta real y reescribió `editor_settings-4.6.tres`. Ese archivo guarda
claves del keystore: nunca imprimas sus valores.

```powershell
$env:APPDATA = "$env:TEMP\fk-qa-appdata"; New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
```

### CI: "Godot checks"

`.github/workflows/godot-checks.yml` corre en cada PR a `main` y es el workflow obligatorio
que pide `AGENTS.md`. Usa el binario oficial de Godot 4.6.3 para Linux, con su SHA-256 fijado, y:

1. Exige `config/features=PackedStringArray("4.6", "Forward Plus")` en `project.godot`.
2. Importa el proyecto desde un clon limpio y falla con cualquier `ERROR:` o error de script.
3. Carga cada `.gd` e instancia cada `.tscn` versionado.
4. Arranca la escena principal 120 frames. Solo tolera el aviso de cierre conocido
   `1 resources still in use at exit`.

**Lo que el CI no cubre:** la jugabilidad, la lógica en tiempo de ejecución, Android y LAN. Los
fallos de la sección 8 pasan el CI. Hay que probarlos a mano.

---

## 4. Google Play

- **Package:** `com.richycm.freedomknight`
- **Cuenta de desarrollador:** la cuenta de Google del propietario del repositorio.
- **Canales (7 dic 2026):** producción (20 países) y prueba cerrada — Alpha (16 países), los dos
  con la 1.4 (`versionCode` 6). El siguiente `versionCode` debe ser **7 o mayor**.

### Historial de versiones subidas

| versionName | versionCode | Fecha | Estado |
|---|---|---|---|
| Freedom Knight 1.0.0.1 | 1 | 12 jun 2026 | reemplazada |
| 1.1 | 2 | 19 jun 2026 | reemplazada |
| 1.2 | 3 | 22 jun 2026 | reemplazada |
| 1.3 | 4 | 15 ago 2026 | reemplazada; resolvió el bloqueo de API 36 |
| 1.3.1 | 5 | 20 ago 2026 | reemplazada; declaró los permisos de red (sección 5) |
| **1.4** | **6** | 7 dic 2026 | **publicada en producción y prueba cerrada** |

La 1.4 se envió a revisión en los dos canales el 7 dic 2026, Google la aprobó ese mismo día y
se publicó sola, porque la publicación administrada está desactivada. Ese día Gabriel la
instaló desde Google Play en un teléfono físico y reportó que todo funciona bien.

El `versionCode` sube de uno en uno sin importar el `versionName`; Play exige que sea
estrictamente mayor que cualquiera ya subido, y el número es global para la app, no por canal.

### Las dos advertencias de Play (versionCode 4 y 5) — DECISIÓN: no se corrigen

> **Reaparecen en cada subida.** Salieron idénticas en la 1.3, la 1.3.1 y la 1.4. Están investigadas a fondo dos veces (15 y 20 ago 2026) y la conclusión es la
> misma: **no son corregibles en este proyecto a un costo razonable, y su beneficio real ya
> está cubierto.** No vuelvas a gastar tiempo en ellas; si alguien pregunta, esta sección es la
> respuesta.

**Evidencia decisiva encontrada el 20 ago 2026:** el AAR que Godot distribuye
(`android/build/libs/release/godot-lib.template_release.aar`) **no contiene ningún
`proguard.txt`**, y tampoco hay archivos proguard ni `minifyEnabled` en toda la plantilla de
compilación. Es decir, Godot no publica reglas *keep* para su propio runtime. Como el motor
nativo llama a las clases `org.godotengine.godot.*` por nombre vía JNI, activar R8 sin escribir
esas reglas a mano haría que las renombrara o eliminara, provocando fallos en tiempo de
ejecución imposibles de rastrear.

Además, **la advertencia del archivo de desofuscación no aplica**: su propósito es poder leer
los stack traces cuando el código está ofuscado. Este proyecto no ofusca nada, así que las
trazas de Java ya llegan legibles a Play Console. El beneficio que promete el aviso ya se
tiene.

Sobre los símbolos nativos, el costo de "arreglarlo" sería compilar plantillas de exportación
propias desde el código fuente de Godot: instalar el NDK de Android (**no está instalado**),
Python y SCons, más de una hora de compilación, y un AAB bastante más pesado. Todo para
depurar crashes nativos que en un juego como este casi siempre ocurren en GDScript, donde
Godot ya reporta archivo y línea.

### Detalle técnico de las dos advertencias

Ambas son **recomendaciones, no bloqueos** — Play aceptó el bundle. Se investigaron el
15 ago 2026 y la conclusión es que **no vale la pena perseguirlas**:

**1. "No hay un archivo de desofuscación asociado" (R8/Proguard).**
La plantilla de Godot no activa R8: no hay `minifyEnabled` ni `proguardFiles` en ningún
`buildType` de `android/build/build.gradle`, y no se genera ningún `mapping.txt`. Es decir,
el código **no está ofuscado**, así que no hay nada que desofuscar y el aviso es genérico.
Activar R8 en un proyecto Godot es arriesgado: las clases del runtime de Android se cargan por
reflexión y JNI, y R8 las eliminaría sin avisar.

**2. "Contiene código nativo y no subiste símbolos de depuración".**
`build.gradle` trae `debugSymbolLevel 'NONE'`, pero subirlo a `SYMBOL_TABLE` o `FULL` **no
serviría de nada**: la librería que distribuye Godot ya viene sin símbolos. Verificado sobre
`libgodot_android.so` — no tiene `.symtab`, `.debug_info`, `.debug_line` ni `.gnu_debuglink`,
solo `.dynsym` (la tabla dinámica que hace falta para enlazar). Se confirma también porque las
carpetas `merged_native_libs` y `stripped_native_libs` contienen archivos del mismo tamaño
exacto: la tarea de strip no tuvo nada que quitar.
Para tener símbolos reales habría que compilar plantillas de exportación propias desde el
código fuente de Godot, lo que además dispararía el tamaño del AAB.

Nota adicional: `android/` está en el `.gitignore`, así que cualquier edición a
`android/build/build.gradle` no se versiona y se pierde al reinstalar la plantilla.

### Contenido de la 1.3

Todo lo que entró en el commit `Semana5` (f7cbff4, 26 jun 2026), posterior al lanzamiento de
la 1.2: modo Arcade con oleadas, Boss Rush, tres dificultades, multijugador **LAN** (ENet +
descubrimiento UDP, no online), enemigos Lancero/Vikingo/Dragón/jefe de piso, la gata
compañera que cura cada 5 bajas, tres mapas nuevos, y mejoras a menú de pausa y guardado.

### Contenido de la 1.4

Lo que entró a `main` después de la 1.3.1: sprint, Guardián de las Sombras e inventario de
equipo (#2), poción de velocidad sincronizada en red (#3), bloqueo de la poción de vida con la
salud llena (#4), vidas según la dificultad visibles en pantalla (#8), puntaje en solitario y
enemigos veteranos en Difícil (#9), y el modo Historia con tres capítulos, aliado, tiendas y el
dragón como jefe final (#12, con su diseño y prototipo en #11 y #13). La configuración de
publicación entró en el #14.

Notas de versión publicadas (es-419):

```
Novedades de la 1.4:
• Nuevo modo Historia: tres capítulos con diálogos, un aliado, tienda y un dragón como jefe final.
• Arcade: puntaje en solitario y enemigos más listos en Difícil.
• Las vidas dependen de la dificultad y se ven en pantalla.
• Correcciones de pausa, reaparición, pociones y guardado.
```

### Configuración de compilación (`export_presets.cfg`, preset.0 "Android")

- `gradle_build/use_gradle_build=true`
- `gradle_build/target_sdk="36"`
- `gradle_build/export_format=1` (1 = AAB, 0 = APK)
- `minSdk` = 24 (default de Godot, el campo está vacío)
- `compileSdk` = 36 (viene de la plantilla de Godot 4.6, no se configura a mano)
- **Solo `arm64-v8a`** — armeabi-v7a, x86 y x86_64 están desactivados
- `package/signed=true`, `screen/immersive_mode=true`
- `version/code=6`, `version/name="1.4"` (dic 2026). El siguiente debe ser 7 o mayor.
- `export_path` apunta a `../Freedomknight1.0/FreedomKnight1.4.aab`, dentro de una carpeta
  versionada. Exporta a una ruta fuera del repo (por ejemplo `Descargas`) para no subir
  binarios nuevos.
- **Permisos** (desde la 1.3.1): `internet`, `access_network_state` y `access_wifi_state` en
  `true`. Todos los demás `permissions/*` siguen en `false`. Ver la sección 5.

---

## 5. Bug crítico encontrado: el multijugador LAN no podía funcionar (20 ago 2026)

**Hallazgo.** El manifiesto de la versión **1.3** (`versionCode` 4), la que se subió a Play,
**no declara ni un solo `uses-permission`**. Verificado sobre el manifiesto fusionado que
generó Gradle:

```
android:minSdkVersion="24"  android:targetSdkVersion="36"
android:versionCode="4"     android:versionName="1.3"
(cero entradas uses-permission)
```

**Consecuencia.** En Android, `INTERNET` es obligatorio para abrir cualquier socket. Sin él,
`ENetMultiplayerPeer` y `PacketPeerUDP` fallan en el dispositivo. El multijugador LAN — la
función que se declaró ante Google como el diferenciador del juego en la pregunta 2.2 de la
solicitud de acceso a producción — **no puede funcionar en esa build**, aunque en el editor de
escritorio funcione perfecto.

**El código está bien.** `NetworkManager.gd` usa `ENetMultiplayerPeer` para la partida y
`PacketPeerUDP` con broadcast a `255.255.255.255:8911` para el descubrimiento, y sí llama a
`set_broadcast_enabled(true)` en la línea 196. El fallo estaba únicamente en el preset de
exportación, donde los `permissions/*` vienen todos en `false` por defecto.

**Por qué no se detectó antes.** El menú de Arcade con la opción LAN entró en la 1.3. Las
versiones que los verificadores probaron (1.0.0.1 a 1.2) no exponían la función, así que nadie
llegó a intentarlo. Coincide con lo declarado en la pregunta 1.3 de la solicitud: *"El
multijugador LAN se usó poco"*.

**Corrección aplicada en la 1.3.1:**

| Permiso | Antes | Ahora | Para qué |
|---|---|---|---|
| `internet` | false | **true** | Obligatorio para cualquier socket. Sin esto no arranca nada |
| `access_network_state` | false | **true** | Consultar el estado de la conexión |
| `access_wifi_state` | false | **true** | Leer la información de la red Wi-Fi |

`change_wifi_multicast_state` se dejó en `false` deliberadamente. Haría falta solo si el
descubrimiento por broadcast fallara en algún dispositivo: Android puede filtrar los paquetes
a `255.255.255.255` sin un `MulticastLock`, que requiere ese permiso. Como el broadcast
dirigido suele entregarse sin él, se prefirió no pedir un permiso extra sin necesidad
comprobada. **Si al probar en dos teléfonos el anfitrión no aparece en la lista, ese permiso es
lo primero que hay que activar.**

**Pendiente de verificar en dispositivo real** (sigue así al 17 dic 2026): que con estos tres
permisos el descubrimiento LAN y la partida funcionen entre dos teléfonos en la misma red.

**Riesgo añadido por la revisión del 17 dic 2026.** El socket que escucha
(`_udp_listener`, cerca de la línea 246 de `NetworkManager.gd`) no llama a
`set_broadcast_enabled(true)`; solo lo hace el emisor. Si el anfitrión no aparece en la lista,
revisa esto junto con el permiso `change_wifi_multicast_state`. Otra opción es permitir
escribir la IP a mano.

---

## 6. Historial: migración a API 36 (15 ago 2026)

> **Resuelto.** Desde la 1.3 todas las versiones apuntan a API 36. Esta sección queda como
> referencia de cómo se diagnosticó y validó el cambio.

### El problema que se está resolviendo

Play Console rechaza actualizaciones con:

> La aplicación debe orientarse a Android 16 (nivel de API 36) o versiones posteriores.
> Tu nivel de API objetivo más alto que no cumple con las políticas es Android 15 (nivel 35).

A partir del **30 ago 2026** el target API debe tener un año o menos de antigüedad.

### La causa

El `target_sdk` estaba forzado a `"35"` a mano en el preset. **No era una limitación del
motor**: el APK anterior ya se compilaba con `compileSdkVersion=36`, así que la plantilla
de Godot 4.6 soporta API 36 sin tocar Gradle ni nada más. Era solo ese override.

### Cambios aplicados a `export_presets.cfg`

| Campo | Antes | Ahora |
|---|---|---|
| `gradle_build/target_sdk` | `"35"` | `"36"` |
| `version/code` | `1` | `4` |
| `version/name` | `"Ofcial"` (typo) | `"1.3"` |
| `gradle_build/export_format` | `0` (APK) | `1` (AAB) |
| `export_path` | `FreedomKnightOficial.apk` | `FreedomKnight1.3_api36.aab` |

El nombre de salida lleva sufijo `_api36` para **no sobrescribir** el `FreedomKnight1.3.aab`
que ya existe en `Freedomknight1.0/` — ese es un build viejo que nunca se subió (Play va en 1.2).

### Validación hecha (compilación de debug)

Se exportó un AAB de debug para confirmar que API 36 compila antes de tocar el build firmado.
Resultado: **AAB de 55.2 MB generado correctamente**. El manifiesto fusionado que produjo
Gradle en
`android\build\build\intermediates\merged_manifest\standardDebug\processStandardDebugMainManifest\AndroidManifest.xml`
confirma los valores:

```
android:minSdkVersion="24"
android:targetSdkVersion="36"   <- el requisito de Play, cumplido
android:versionCode="4"
android:versionName="1.3"
```

Esa es la forma fiable de verificar un AAB en esta máquina, ya que `aapt2` no lo puede leer.

### Riesgo conocido a validar en dispositivo real

Al pasar a target 36, **Android 16 elimina la posibilidad de desactivar el modo edge-to-edge**
(el `windowOptOutEdgeToEdgeEnforcement` que todavía servía en API 35). El preset tiene
`screen/edge_to_edge=false` y esa opción deja de tener efecto. Como el juego corre en
`immersive_mode=true` probablemente no se note, pero conviene instalarlo en un teléfono con
Android 15+ y revisar que la UI no se meta bajo la barra de estado o el notch.

### AAB de release generado y verificado

Salida: `C:\Users\gabri\Downloads\FreedomKnight1.3_api36.aab` (53.7 MB, 15 ago 2026 10:21).
Se exportó por CLI con las variables de entorno `GODOT_ANDROID_KEYSTORE_RELEASE_*`, así la
contraseña nunca quedó escrita en `export_credentials.cfg`.

Verificado antes de subir:

| Qué | Valor |
|---|---|
| `targetSdkVersion` | 36 |
| `versionCode` | 4 |
| `versionName` | 1.3 |
| `minSdkVersion` | 24 |
| Firmante | `CN=ricardoc, OU=FreedomKnight, O=FreedomKnight` |
| SHA-1 | `12:98:0A:04:5A:4A:31:9A:81:AA:A5:07:B0:FE:78:A8:23:C8:29:CF` |
| Bloque | `META-INF/MIJUEGO.RSA` |

### Keystore de release

`C:\Users\gabri\Downloads\nueva.keystore`, alias `MiJuego`. La contraseña la tiene el humano.

Contiene **la misma clave** con la que se firmaron las versiones 1.0.0.1 a 1.2 — se confirmó
comparando su SHA-1 contra el del APK ya publicado. **No es una clave nueva**, pese a que el
archivo tenga fecha reciente.

**Valida la contraseña antes de exportar.** Si está mal, Gradle no falla hasta su última tarea
(`signStandardReleaseBundle`, *"keystore password was incorrect"*), después de varios minutos.
Con la contraseña ya en la variable de entorno, `keytool` la comprueba sin exponerla:

```powershell
keytool -list -keystore $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH -alias MiJuego -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
```

El keystore es PKCS12, que guarda el alias en minúsculas (`mijuego`); `keytool` acepta
cualquiera de las dos formas. La 1.4 (7 dic 2026) se firmó así: la contraseña se escribió en un
prompt oculto, vivió solo en la variable de entorno y se borró al terminar.

### Cómo verificar un AAB firmado (sin bundletool)

1. **Manifiesto:** leer el XML fusionado que deja Gradle en
   `android\build\build\intermediates\merged_manifest\standardRelease\processStandardReleaseMainManifest\AndroidManifest.xml`
2. **Firma:** extraer `META-INF/*.RSA` del AAB con `[System.IO.Compression.ZipFile]` y correr
   `keytool -printcert -file <archivo.rsa>`. No pide contraseña.
3. **Referencia:** el certificado esperado se saca de un APK ya publicado con
   `apksigner verify --print-certs <apk>` (esto sí funciona con APK, no con AAB).

---

## 7. Reglas para asistentes de IA

1. **Nunca manejar la contraseña del keystore de release.** El humano tiene el keystore y la
   contraseña. Para exportar firmado desde CLI, indicarle que él defina las variables de
   entorno en su propia terminal y corra el comando — la contraseña no debe pasar por el chat
   ni quedar escrita en ningún archivo:
   `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER`,
   `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`.
   La alternativa es que lo haga desde la UI: Proyecto > Exportar > Android.
2. **No commitear** `*.keystore`, `*.jks`, ni credenciales. El `.gitignore` de
   `freedom-knight/` ya los excluye, junto con `.godot/`, `/android/`, `*.apk`, `*.aab`.
   Ese `.gitignore` no cubre la raíz ni `Freedomknight1.0/`: exporta fuera del repo para no
   versionar binarios nuevos (`AGENTS.md`).
3. **No subir a Play ni publicar nada** sin confirmación explícita del humano.
4. `aapt2 dump badging` funciona con **APK pero no con AAB** ("could not identify format of
   APK"). Para inspectar un AAB hace falta `bundletool`, que no está instalado.
5. `Expand-Archive` de PowerShell rechaza extensiones que no sean `.zip`. Para abrir un `.aab`
   usar `[System.IO.Compression.ZipFile]` de .NET.

### Deuda técnica conocida (no tocar sin permiso del equipo)

- El repo tiene **~870 MB de APK/AAB versionados** (872 MB medidos el 17 dic 2026, en la
  raíz y en `Freedomknight1.0/`; el pack de git ocupa ~665 MB). El `.gitignore` que excluye
  `*.apk` está dentro de `freedom-knight/`, así que no los cubre, y los binarios entraron
  antes. Es lo que hace lento el clonado. Es decisión del equipo si se limpian con un rewrite.
- **Código muerto confirmado el 17 dic 2026.** Ninguna escena ni script referencia estos
  archivos:
  - `freedom-knight/temp_mainmenu.gd`, vacío.
  - `Scenes/Mapa/2.tscn`, que aun así entra en la exportación de Android.
  - `Scenes/UI/Personajes/NPC/monje2.gd`, un stub vacío que `monje2.tscn` no usa.
  - `Scenes/UI/Escenas/spawn_mobs.gd`, que solo tiene comentarios.

  Hay además stubs que sí están en escenas, pero no hacen nada:
  - `Scenes/UI/virtual_joystick.gd`, de una línea. La lógica del joystick está en `canvas_layer.gd`.
  - `mapa_3.gd` y `mapa_4.gd`, la plantilla del editor con un `_process` vacío.
- `escenario_pruebas.gd` (1524 líneas) concentra el Arcade, Boss Rush y LAN, con el cambio de
  mapa copiado tres veces (y una cuarta en `SaveManager.gd`).
- Los cinco enemigos comunes (caballero_malo, Arquero, lancero, vikingo, duende) repiten casi
  igual la sincronización de red, `desvanecer_y_morir` y la aparición mágica. Una clase base
  común habría evitado varios fallos de la sección 8.

---

## 8. Revisión de código del 17 dic 2026

Revisión de solo lectura de los 50 scripts, hecha sobre `main` en `59f8808` (la 1.4 publicada,
más las insignias del README). Se dividió en cuatro áreas: héroe y red, Arcade e interfaz con
guardado, modo Historia, y enemigos, gata y NPCs. Los cuatro de prioridad alta (A1 a A4) se
corrigen en el PR #17, un commit por fallo. El resto sigue abierto: cada arreglo entra por PR,
con pruebas, según `AGENTS.md`.

Leyenda: **C** = confirmado leyendo el código (los marcados con ✔ se volvieron a comprobar a
mano); **P** = plausible, falta reproducirlo. Las líneas son aproximadas a esa fecha y las rutas
son relativas a `freedom-knight/`.

### Prioridad alta

| # | Dónde | Qué pasa | Cómo se dispara | Arreglo sugerido |
|---|---|---|---|---|
| A1 | `Scenes/UI/Escenas/escenario_pruebas.gd` `_cambiar_mapa` y `_spawnear_jefe_dragon` (~1124-1210) | **C ✔** Ponen `jefe_activo = true`, limpian enemigos, esperan 3 s y solo crean al jefe si hay alguien vivo. Si no, `jefe_activo` se queda en `true` y los `_mantener_*` ya no generan enemigos: la partida queda sin enemigos ni avance | En Arcade solo, morir cerca de la baja 50 o 75 | Crear al jefe de todos modos, o volver a `jefe_activo = false` y reintentar en `reanudar_tras_reaparicion` |
| A2 | `Scenes/UI/Personajes/Heroe/caballero.gd` `_physics_process` (~177) y `_execute_attack` (~398) | **C ✔** En LAN la pausa no detiene el árbol; el caballero llama a `_update_animations(Vector2.ZERO)`, que cambia `attack` por `idle`. El `await sprite.animation_finished` no vuelve nunca: `is_attacking` y la hitbox quedan activos | Atacar y pausar en menos de 0.4 s en LAN. En Difícil no hay guardia que lo destrabe | No animar mientras `is_attacking` o `is_dead` en pausa, y un temporizador de respaldo que cierre el ataque |
| A3 | `Scenes/UI/canvas_layer.gd` `_notification` (~266) | **C ✔** El botón atrás de Android abre la pausa sin pasar por los bloqueos de diálogo, tienda, títulos o el diálogo de guardar. Al cerrarse el diálogo, el juego sigue con el menú abierto y el héroe congelado; si estaba el diálogo de guardar, `escribiendo_texto` queda en `true` y bloquea la entrada | Atrás durante un diálogo, la tienda o el diálogo de guardar | Ignorar la notificación con el árbol en pausa o una UI de historia activa, o inyectar la acción `menu` para que apliquen las guardas de `_input` |
| A4 | `Scenes/UI/Personajes/Villanos/Lancero/lancero.gd` `_atacar` (~124) | **C ✔** Tras `await` de 0.3 s activa `rango_ataque.monitoring` sin revisar `is_dead`; el cadáver hiere durante la animación de muerte (~2 s) | Matar al lancero al inicio de su estocada | `if is_dead or not is_inside_tree(): return` tras cada `await` (como en vikingo) y en el handler |

### Prioridad media

| # | Dónde | Qué pasa |
|---|---|---|
| M1 | `escenario_pruebas.gd` (~365, ~775), `mapa_3/4` | **C** Solo `mapa_2` registra `ZonaSpawn`. En los mapas 3 y 4 el multiplicador vuelve a 1.0 y los topes a los del mapa 1: al avanzar, los enemigos se debilitan y reaparecen en zonas del mapa 1 |
| M2 | `escenario_pruebas.gd` (~123, ~814, ~924) | **C** En Boss Rush no se llama a `configurar_vidas_arcade` (siempre 3 vidas, sin etiqueta) y los jefes no escalan con la dificultad: Fácil y Medio juegan igual |
| M3 | `ArcadeMenu.gd` (~599) y escenas | **C** En LAN nunca se fija ni se sincroniza la dificultad: cada equipo usa la última que quedó (incluida la de Historia). Con Difícil sobrante, ese jugador no puede guardarse |
| M4 | `canvas_layer.gd` (~170) | **C** Con el menú o el inventario abiertos se descarta el evento de soltar el joystick; al volver, el caballero sigue caminando solo |
| M5 | `canvas_layer.gd` (~164), `ArcadeMenu.gd` (~754), `MainMenu.gd` (~91) | **C** `interact` comparte Enter y el botón A con `ui_accept` y se emite `pressed` sin consumir el evento: los botones se activan dos veces (dos diálogos de guardar, el panel LAN abre y cierra, "Ser Host" se ejecuta dos veces) |
| M6 | `caballero_remoto.gd` (~161) | **C** El host sobrescribe la salud del cliente con la que reporta el cliente por canal no fiable: se pierden golpes y un cliente puede fijarse la salud |
| M7 | `caballero_remoto.gd` (~167) | **C** El daño de un cliente se calcula con el nivel e ignora `fuerza`: las mejoras de fuerza no sirven en LAN |
| M8 | Enemigos y jefes (`create_timer` en dragon, guardian_sombras, caballero_malo, vikingo, jefe_piso, lancero, gata) y `escenario_pruebas.gd` | **C** `get_tree().create_timer(t)` sigue corriendo en pausa: los ataques preparados dañan al héroe con el juego en pausa o durante un diálogo, y las oleadas siguen. Usar `create_timer(t, false)`, como ya hace `Hcaballero_malo.gd` |
| M9 | `caballero_malo.gd`, `lancero.gd`, `vikingo.gd` en `_morir` y `desvanecer_y_morir` | **C** (✔ en vikingo) Al morir apagan la capa 2, pero están en la 3: la espada sigue tocándolos y `caballero.gd` (~679) da 1 XP por golpe aunque no hagan daño |
| M10 | `Scripts/historia/dialogo_ui.gd` (~220, ~260) | **C** Con la emulación táctil y de ratón activas, un toque llega dos veces: termina de escribir la línea y salta a la siguiente |
| M11 | `Scripts/historia/capitulo_base.gd` (~536) y `equipo_suelo.gd` | **C** Comprar en la tienda guarda a mitad de capítulo, pero el capítulo reinicia desde el principio: se duplica el botín y se pueden acumular oro y XP. `agregar_equipo` no evita duplicados |
| M12 | `escenario_pruebas.gd` (~885), `MenuPausa.gd`, `SaveManager.gd` | **C** Guardar durante un jefe salta contenido al cargar: el índice de mapa sube antes de vencerlo y `dragon_spawned` y `guardian_spawned` se guardan en `true` |
| M13 | `inventario_ui.gd` (~41, ~75) | **C** La tecla `I` durante un diálogo o la tienda quita la pausa (`cerrar()` siempre pone `paused = false`) |
| M14 | `NetworkManager.gd` (~246) | **P** El socket que escucha no activa el broadcast; ver la sección 5 |

### Prioridad baja (resumen)

- **Guardado:** `SaveManager.gd` escribe sin archivo temporal, así que un cierre a mitad de escritura pierde la partida. Además:
  - `validate_filename()` puede hacer que dos nombres choquen.
  - `guardar_config()` escribe en disco en cada baja una vez superado el récord.
  - `partida_actual` no se limpia al empezar una partida nueva.
- **LAN:** el game over puede dispararse dos veces, y su temporizador sobrevive al cambio de escena (`NetworkManager.gd` ~304). Además:
  - El cadáver de un cliente conserva la colisión en el host.
  - "Conectando..." se queda colgado si `join_game()` falla.
  - "Ser Host" conecta la señal dos veces.
  - `create_server` acepta 5 jugadores y el host puede empezar solo.
  - Todos los caballeros remotos salen del mismo color (`_apply_player_color` corre antes de `setup`).
  - La guarda de primera sincronización no funciona.
  - Los enemigos sincronizan a 60 Hz sin filtro de pares (la gata ya limita a 20 Hz).
  - La muerte de un enemigo viaja en un solo paquete no fiable.
  - El dragón y el jefe de piso se liberan solos en el cliente.
- **Android:** el botón atrás no hace nada en `MainMenu` ni en `ArcadeMenu`, porque `quit_on_go_back = false` aplica a toda la app. Tampoco se maneja `NOTIFICATION_APPLICATION_PAUSED`.
- **Historia:**
  - Carrera entre tweens en `C1_inicio.gd` (~212): se puede saltar una línea o leer fuera de rango.
  - La pantalla de muerte (capa 100) tapa los diálogos (capa 90), y un capítulo puede completarse después del GAME OVER.
  - En `dialogo_ui.gd` (~233) hay un frame sin bloqueo de pausa al cerrar.
- **Enemigos:**
  - Grukk puede perder una oleada de invocación (`jefe_duende.gd` ~363).
  - La gata confía en el `p_peer_id` que envía el cliente y busca la animación `"attack"`, pero en la escena se llama `"atack"`.
  - `Arquero.gd` tiene un handler sin conectar, y su fórmula de flecha anula el +1 de Difícil.
  - `lancero_veterano` no sincroniza en red ni está en el `MultiplayerSpawner`. Hoy no importa, porque Difícil no existe en LAN.
  - `_aplicar_golpe_en_rango` de caballero_malo y vikingo probablemente no detecta nada, por correr en el mismo frame en que se activa el área (**P**).
- **Varios:**
  - `escenario_pruebas.gd`: la etiqueta de los clientes dice "Enemigos Derrotados" también en Boss Rush; el dragón usa 75 bajas fijas y no revisa `jefe_activo`; `guardian_spawned` se marca antes de comprobar que haya alguien vivo.
  - Los `await` de `caballero.gd` (~516, ~624, ~647) se reanudan sobre la instancia ya liberada si la escena cambia.

### Revisado y sin problemas

- Cada `_morir` tiene su guarda `is_dead`, así que `murio` se emite una vez. Las bajas, el puntaje y la curación de la gata no se cuentan dos veces.
- Los clientes no corren la IA y piden el daño al host. Las esperas del modo Historia usan `siguiente_frame()` + `vigente()`.
- El oro de la tienda no puede quedar negativo. Los capítulos se desbloquean bien, y Aldric no recibe daño.

### Orden sugerido para arreglar

1. A1 a A4: corregidos en el PR #17 (pendiente de aprobación al 17 dic 2026).
2. M8 (timers en pausa) y M5 (doble activación): son cambios mecánicos que tocan muchos archivos.
3. LAN en bloque (A2, M3, M6, M7, M14): probar en dos teléfonos físicos.
4. Arcade (M1, M2, M12) y Historia (M10, M11, M13).

Al cerrar cada punto, márcalo aquí con el número de PR.
