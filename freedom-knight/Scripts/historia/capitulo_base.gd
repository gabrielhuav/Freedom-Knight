## ============================================================
##  capitulo_base.gd — Freedom Knight (Modo Historia)
##  Base común de todos los capítulos: diálogos, objetivos,
##  combates por oleadas, aliados, botín, oro y tiendas, guardado
##  del progreso y pantallas de título y final de capítulo.
##
##  Cada capítulo hereda de esta clase y escribe su historia en
##  `_iniciar_capitulo()` usando las funciones con `await`. Después
##  de cada `await`, el flujo sale con `if not vigente(): return`
##  (ver «Esperas para la historia»).
## ============================================================
class_name CapituloHistoria
extends Node2D

signal enemigo_derrotado(enemigo: Node)
signal tienda_cerrada

const ESC_SOLDADO: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/CaballeroMalo/caballero_malo.tscn")
const ESC_LANCERO: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/Lancero/lancero.tscn")
const ESC_ARQUERO: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/Arquero/Arquero.tscn")
const ESC_VIKINGO: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/Vikingo/vikingo.tscn")
const ESC_GUARDIAN: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/guardian_sombras/guardian_sombras.tscn")
const ESC_DUENDE: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/Duende/duende.tscn")
const ESC_JEFE_DUENDE: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/Duende/jefe_duende.tscn")
const ESC_ALDRIC: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/CaballeroMaloH/Hcaballero_malo.tscn")
const ESC_MONJE: PackedScene = preload("res://Scenes/UI/Personajes/NPC/monje2.tscn")
const SCRIPT_BOTIN: Script = preload("res://Scenes/UI/Objetos/equipo_suelo.gd")
const SCRIPT_BARRA: Script = preload("res://Scripts/historia/barra_enemigo.gd")
const MUSICA: AudioStream = preload("res://Sonidos/Musica/OST-1.wav")
const ESCENA_MENU: String = "res://Scenes/UI/MainMenu.tscn"
## La historia está equilibrada para la dificultad media de Arcade.
const DIFICULTAD_HISTORIA: int = 1

# Nombres de los personajes (también son las claves del diálogo).
const ALDRIC: String = "Aldric"
const TOMAS: String = "Hermano Tomás"
const SOLDADO: String = "Soldado oscuro"
const GRUKK: String = "Grukk, rey de los duendes"
const DUENDE: String = "Duende saqueador"
const GUARDIAN: String = "Guardián de las Sombras"

## Oro que suelta cada enemigo al caer (por escena). El resto da ORO_BASE.
const ORO_BASE: int = 3
const ORO_POR_ENEMIGO: Dictionary = {
	"res://Scenes/UI/Personajes/Villanos/Duende/duende.tscn": 2,
	"res://Scenes/UI/Personajes/Villanos/CaballeroMalo/caballero_malo.tscn": 3,
	"res://Scenes/UI/Personajes/Villanos/Arquero/Arquero.tscn": 4,
	"res://Scenes/UI/Personajes/Villanos/Lancero/lancero.tscn": 4,
	"res://Scenes/UI/Personajes/Villanos/Vikingo/vikingo.tscn": 6,
	"res://Scenes/UI/Personajes/Villanos/Duende/jefe_duende.tscn": 25,
	"res://Scenes/UI/Personajes/Villanos/guardian_sombras/guardian_sombras.tscn": 50,
	"res://Scenes/UI/Personajes/Villanos/dragon/dragon.tscn": 80,
}

## Artículos que pueden vender las tiendas de la historia.
const ARTICULO_POCION: Dictionary = {
	"id": "pocion_vida", "tipo": "pocion", "precio": 15, "nombre": "Poción de vida",
	"descripcion": "Va a tu bolsa (máx. 5). Bébela en combate con el botón de poción o la tecla R: cura 2 corazones.",
}
const ARTICULO_ARMADURA_ACERO: Dictionary = {
	"id": "armadura_acero", "tipo": "equipo", "precio": 120, "nombre": "Armadura de acero",
	"descripcion": "+3 de defensa. Equípala desde la mochila.",
}
const ARTICULO_ESPADA_SOMBRAS: Dictionary = {
	"id": "espada_sombras", "tipo": "equipo", "precio": 160, "nombre": "Espada de las sombras",
	"descripcion": "+4 de ataque. Equípala desde la mochila.",
}

@export var numero_capitulo: int = 1
## z_index que reciben los personajes creados por el capítulo.
@export var z_personajes: int = 0

## El caballero lo lee para su pantalla de derrota.
var enemigos_derrotados: int = 0

var jugador: Node2D
var dialogo: DialogoUI
var objetivo: ObjetivoUI
var aliado: Node2D = null
var bolsa: BolsaHistoria
## Evita que la misma pulsación que cierra la tienda la vuelva a abrir.
var _tienda_cerrada_ms: int = -10000
## Nombre del protagonista (gamertag o "Caballero").
var yo: String = "Caballero"
## Se activa al salir del árbol: menú de pausa → Salir, Game Over o
## cambio de capítulo.
var _saliendo: bool = false
## Donde reaparece el caballero al perder una vida. Avanza con cada
## objetivo cumplido (ver `fijar_reaparicion`).
var _reaparicion: Marker2D
## Enemigos que ya emitieron `murio` (por id), para `esperar_enemigos`.
var _derrotados: Dictionary = {}
## Cuántas veces se cerró una tienda, para `esperar_tienda`.
var _tiendas_cerradas: int = 0


func _enter_tree() -> void:
	# Se fija antes del _ready del HUD y de los enemigos. Si no, la historia
	# heredaba la dificultad de la última partida Arcade (en Difícil: sin
	# guardia y con IA veterana en soldados y jefes).
	SaveManager.modo_juego = "Historia"
	SaveManager.dificultad_juego = DIFICULTAD_HISTORIA


func _exit_tree() -> void:
	_saliendo = true


func _ready() -> void:
	# El modo historia es de un jugador. Igual que el menú Arcade, se cierra
	# cualquier sesión de red; si no, Godot deja un peer "offline" activo y
	# el juego cree que está en multijugador (no deja recoger equipo y, al
	# morir, deja al jugador como espectador en vez de volver al menú).
	NetworkManager.cleanup()
	dialogo = DialogoUI.new()
	dialogo.name = "Dialogo"
	add_child(dialogo)
	objetivo = ObjetivoUI.new()
	objetivo.name = "Objetivo"
	add_child(objetivo)
	bolsa = BolsaHistoria.new()
	bolsa.name = "Bolsa"
	add_child(bolsa)
	_reproducir_musica()
	_preparar.call_deferred()


## Cada capítulo sobrescribe esta función con su historia.
func _iniciar_capitulo() -> void:
	pass


func _preparar() -> void:
	# El caballero termina de inicializarse (y su HUD) dos frames después.
	await siguiente_frame()
	if not vigente(): return
	await siguiente_frame()
	if not vigente(): return
	jugador = PlayerRegistry.get_local_player()
	if not is_instance_valid(jugador):
		push_error("[Historia] No se encontró al jugador en el capítulo %d." % numero_capitulo)
		return
	if SaveManager.nombre_jugador != "":
		yo = SaveManager.nombre_jugador
	_ocultar_boton_guardar()
	fijar_reaparicion(jugador.global_position)
	bolsa.seguir_vidas(jugador)

	# Recuperar nivel, equipo, oro y pociones de capítulos anteriores y
	# guardar el punto de control.
	var guardado = HistoriaProgreso.datos_jugador()
	HistoriaProgreso.aplicar_jugador(jugador, guardado)
	bolsa.aplicar(guardado)
	guardar_progreso()

	_registrar_personajes()
	await mostrar_titulo()
	if not vigente(): return
	_iniciar_capitulo()


# ─────────────────────────────────────────────────────────────
#  PREPARACIÓN
# ─────────────────────────────────────────────────────────────
func _registrar_personajes() -> void:
	dialogo.registrar_personaje(yo, Color(0.55, 0.8, 1.0), retrato_de(jugador))
	dialogo.registrar_personaje(ALDRIC, Color(0.75, 0.65, 1.0), retrato_de_escena(ESC_ALDRIC))
	dialogo.registrar_personaje(TOMAS, Color(0.6, 1.0, 0.6), retrato_de_escena(ESC_MONJE))
	dialogo.registrar_personaje(SOLDADO, Color(1.0, 0.45, 0.4), retrato_de_escena(ESC_SOLDADO))
	dialogo.registrar_personaje(GRUKK, Color(1.0, 0.75, 0.25), retrato_de_escena(ESC_JEFE_DUENDE))
	dialogo.registrar_personaje(DUENDE, Color(0.6, 0.9, 0.35), retrato_de_escena(ESC_DUENDE))
	dialogo.registrar_personaje(GUARDIAN, Color(0.85, 0.5, 1.0), null)


## La partida del modo historia se guarda sola por capítulo; el botón
## "Guardar" del menú de pausa (pensado para Arcade) se oculta aquí.
func _ocultar_boton_guardar() -> void:
	var botones = find_child("Botones", true, false)
	var menu = botones.get("menu_pausa") if botones else null
	if is_instance_valid(menu):
		var guardar = menu.find_child("Guardar", true, false)
		if guardar:
			guardar.visible = false


func _reproducir_musica() -> void:
	var reproductor = AudioStreamPlayer.new()
	reproductor.name = "Musica"
	reproductor.stream = MUSICA
	reproductor.volume_db = -10.0
	reproductor.autoplay = true
	# Sigue sonando durante los diálogos, la tienda y los títulos, que pausan el juego.
	reproductor.process_mode = Node.PROCESS_MODE_ALWAYS
	reproductor.finished.connect(reproductor.play)
	add_child(reproductor)


func retrato_de(nodo: Node) -> Texture2D:
	if not is_instance_valid(nodo):
		return null
	var sprite: AnimatedSprite2D = nodo as AnimatedSprite2D
	if sprite == null:
		var encontrados = nodo.find_children("*", "AnimatedSprite2D", true, false)
		if encontrados.is_empty():
			return null
		sprite = encontrados[0]
	var cuadros: SpriteFrames = sprite.sprite_frames
	if cuadros == null:
		return null
	var animacion: StringName = &"idle"
	if not cuadros.has_animation(animacion):
		var nombres = cuadros.get_animation_names()
		if nombres.is_empty():
			return null
		animacion = nombres[0]
	if cuadros.get_frame_count(animacion) == 0:
		return null
	return cuadros.get_frame_texture(animacion, 0)


func retrato_de_escena(escena: PackedScene) -> Texture2D:
	var temporal = escena.instantiate()
	var textura = retrato_de(temporal)
	temporal.free()
	return textura


# ─────────────────────────────────────────────────────────────
#  PANTALLAS
# ─────────────────────────────────────────────────────────────
func _capa_pantalla() -> CanvasLayer:
	var capa = CanvasLayer.new()
	capa.layer = 95
	capa.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(capa)
	return capa


func _etiqueta(texto: String, tam: int, color: Color) -> Label:
	var etiqueta = Label.new()
	etiqueta.text = texto
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta.add_theme_font_size_override("font_size", tam)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_color_override("font_outline_color", Color.BLACK)
	etiqueta.add_theme_constant_override("outline_size", 6)
	return etiqueta


## Tarjeta "CAPÍTULO N — Título" al empezar. Pausa el juego mientras dura.
func mostrar_titulo() -> void:
	var capa = _capa_pantalla()
	var fondo = ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.75)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)
	var caja = VBoxContainer.new()
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 8)
	fondo.add_child(caja)
	caja.add_child(_etiqueta("CAPÍTULO %d" % numero_capitulo, 26, Color(0.95, 0.78, 0.35)))
	caja.add_child(_etiqueta(HistoriaProgreso.titulo_capitulo(numero_capitulo), 46, Color.WHITE))

	get_tree().paused = true
	dialogo.bloquear_pausa = true
	fondo.modulate.a = 0.0
	var t = capa.create_tween()
	t.tween_property(fondo, "modulate:a", 1.0, 0.6)
	t.tween_interval(2.0)
	t.tween_property(fondo, "modulate:a", 0.0, 0.6)
	await esperar_tween(t)
	if not vigente(): return
	capa.queue_free()
	dialogo.bloquear_pausa = false
	get_tree().paused = false


## Guarda el avance y pasa al siguiente capítulo (o al final por ahora).
func completar_capitulo() -> void:
	if not vigente():
		return
	objetivo.ocultar()
	var siguiente = numero_capitulo + 1
	if _puede_guardar():
		HistoriaProgreso.guardar(siguiente, _estado_guardado())

	var capa = _capa_pantalla()
	var fondo = ColorRect.new()
	fondo.color = Color(0, 0, 0, 1)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)
	var caja = VBoxContainer.new()
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 10)
	fondo.add_child(caja)
	caja.add_child(_etiqueta("¡CAPÍTULO COMPLETADO!", 40, Color(0.95, 0.78, 0.35)))
	caja.add_child(_etiqueta(HistoriaProgreso.titulo_capitulo(numero_capitulo), 24, Color.WHITE))
	var escena_siguiente = HistoriaProgreso.escena_capitulo(siguiente)
	if escena_siguiente == "":
		caja.add_child(_etiqueta("\nLa historia continuará...", 28, Color(0.8, 0.8, 0.95)))

	get_tree().paused = true
	dialogo.bloquear_pausa = true
	fondo.modulate.a = 0.0
	var t = capa.create_tween()
	t.tween_property(fondo, "modulate:a", 1.0, 1.0)
	t.tween_interval(3.0)
	await esperar_tween(t)
	if not vigente(): return
	get_tree().paused = false
	get_tree().change_scene_to_file(escena_siguiente if escena_siguiente != "" else ESCENA_MENU)


# ─────────────────────────────────────────────────────────────
#  PERSONAJES Y COMBATE
# ─────────────────────────────────────────────────────────────
func crear_enemigo(escena: PackedScene, posicion: Vector2, ajustes: Dictionary = {}) -> Node2D:
	var enemigo: Node2D = escena.instantiate()
	enemigo.z_index = z_personajes
	for propiedad in ajustes:
		enemigo.set(propiedad, ajustes[propiedad])
	add_child(enemigo)
	enemigo.global_position = posicion
	if enemigo.has_signal("murio"):
		enemigo.murio.connect(_on_enemigo_murio.bind(enemigo), CONNECT_ONE_SHOT)
	return enemigo


## Cuenta a un enemigo que no creó el capítulo (por ejemplo, los que invoca un jefe).
func registrar_enemigo(enemigo: Node2D) -> void:
	enemigo.z_index = z_personajes
	if enemigo.has_signal("murio"):
		enemigo.murio.connect(_on_enemigo_murio.bind(enemigo), CONNECT_ONE_SHOT)


func _on_enemigo_murio(_posicion, enemigo: Node) -> void:
	enemigos_derrotados += 1
	if is_instance_valid(enemigo):
		_derrotados[enemigo.get_instance_id()] = true
		var oro: int = ORO_POR_ENEMIGO.get(enemigo.scene_file_path, ORO_BASE)
		bolsa.agregar_oro(oro, (enemigo as Node2D).global_position if enemigo is Node2D else null)
	enemigo_derrotado.emit(enemigo)


## Crea una oleada y espera a que todos sus enemigos caigan.
## Cada elemento: [escena, posicion] o [escena, posicion, ajustes].
## El objetivo muestra "texto (x/n)" mientras dura.
func combate(oleada: Array, texto: String) -> void:
	var grupo: Array = []
	for datos in oleada:
		var ajustes: Dictionary = datos[2] if datos.size() > 2 else {}
		grupo.append(crear_enemigo(datos[0], datos[1], ajustes))
	await esperar_enemigos(grupo, texto)


## Espera a que caigan los enemigos de `grupo`. Cuenta su señal `murio`
## (un jefe que se rinde la emite sin desaparecer).
func esperar_enemigos(grupo: Array, texto: String) -> void:
	var ids: Array = []
	for enemigo in grupo:
		ids.append(enemigo.get_instance_id())
	var total := ids.size()
	var caidos := 0
	objetivo.mostrar("%s (0/%d)" % [texto, total])
	while caidos < total:
		await siguiente_frame()
		if not vigente(): return
		var ahora := 0
		for id in ids:
			if _derrotados.has(id):
				ahora += 1
		if ahora != caidos:
			caidos = ahora
			objetivo.actualizar("%s (%d/%d)" % [texto, caidos, total])
	await esperar(0.8)


## Horda: van llegando enemigos desde `puntos` (nunca más de `simultaneos`
## a la vez) hasta derrotar a `total`. `tipos` admite repetidos para dar
## más peso a un enemigo; cada elemento es una escena o [escena, ajustes].
func horda(tipos: Array, total: int, simultaneos: int, puntos: Array, texto: String) -> void:
	await _horda(tipos, total, simultaneos, puntos, texto)
	if not vigente(): return
	await esperar(0.8)


## Hordas crecientes: varias oleadas seguidas, cada una con más enemigos.
## Cada oleada es un diccionario:
##   {"tipos": [...], "total": n, "simultaneos": m}
## Entre oleadas el jugador recupera un poco de vida.
func hordas(oleadas: Array, puntos: Array, texto: String) -> void:
	for i in oleadas.size():
		var oleada: Dictionary = oleadas[i]
		var titulo = texto if oleadas.size() == 1 else "%s — oleada %d/%d" % [texto, i + 1, oleadas.size()]
		await _horda(oleada["tipos"], oleada["total"], oleada.get("simultaneos", 4), puntos, titulo)
		if not vigente(): return
		if i < oleadas.size() - 1:
			curar_jugador(2)
			objetivo.mostrar("¡Prepárate, viene otra oleada!")
			await esperar(2.0)
			if not vigente(): return
	await esperar(0.8)


func _horda(tipos: Array, total: int, simultaneos: int, puntos: Array, texto: String) -> void:
	var vivos: Array = []
	var creados := 0
	var caidos := 0
	var espera_aparicion := 0.0
	objetivo.mostrar("%s (0/%d)" % [texto, total])
	while caidos < total:
		# `process_frame` llega aunque el juego esté en pausa: con el menú,
		# un diálogo o la mochila abiertos no aparecen enemigos nuevos.
		if get_tree().paused:
			await siguiente_frame()
			if not vigente(): return
			continue
		for enemigo in vivos.duplicate():
			if not is_instance_valid(enemigo) or enemigo.get("is_dead"):
				vivos.erase(enemigo)
				caidos += 1
				objetivo.actualizar("%s (%d/%d)" % [texto, caidos, total])
		espera_aparicion -= get_process_delta_time()
		if creados < total and vivos.size() < simultaneos and espera_aparicion <= 0.0:
			var tipo = tipos.pick_random()
			var escena: PackedScene = tipo[0] if tipo is Array else tipo
			var ajustes: Dictionary = tipo[1] if tipo is Array else {}
			var punto: Vector2 = puntos.pick_random() + Vector2(randf_range(-60, 60), randf_range(-60, 60))
			vivos.append(crear_enemigo(escena, punto, ajustes))
			creados += 1
			espera_aparicion = 0.45
		await siguiente_frame()
		if not vigente(): return


## Pone nombre y barra de vida a un enemigo importante.
func marcar_jefe(enemigo: Node2D, nombre: String) -> void:
	var barra = Node2D.new()
	barra.set_script(SCRIPT_BARRA)
	barra.set("nombre", nombre)
	enemigo.add_child(barra)


## Aldric, el caballero oscuro que se une al protagonista.
## Con `activo = false` se queda quieto (para conversar primero).
func crear_aliado(posicion: Vector2, activo: bool = true) -> Node2D:
	var nuevo: Node2D = ESC_ALDRIC.instantiate()
	nuevo.name = "Aldric"
	nuevo.z_index = z_personajes
	# Aguanta más que un soldado normal para acompañar toda la historia.
	nuevo.set("vida_maxima", 60)
	nuevo.set("poder_ataque", 2)
	add_child(nuevo)
	nuevo.global_position = posicion
	nuevo.set_physics_process(activo)
	aliado = nuevo
	return nuevo


func activar_aliado() -> void:
	if is_instance_valid(aliado):
		aliado.set_physics_process(true)


func crear_monje(posicion: Vector2) -> Node2D:
	var monje: Node2D = ESC_MONJE.instantiate()
	monje.z_index = z_personajes
	add_child(monje)
	monje.global_position = posicion
	var globo = monje.get_node_or_null("GloboDialogo")
	if globo:
		globo.visible = false
	var sprite = monje.get_node_or_null("sprite_visual")
	if sprite:
		sprite.play("idle")
	return monje


## Agrega un punto de conversación sobre un personaje.
func crear_npc(sobre: Node2D, radio: float = 95.0) -> NPCHistoria:
	var npc = NPCHistoria.new()
	npc.radio = radio
	sobre.add_child(npc)
	return npc


## Figura quieta de un personaje (solo su sprite, sin su comportamiento),
## por ejemplo un enemigo que en esta escena es vendedor.
func crear_figura(escena: PackedScene, posicion: Vector2, mirar_izquierda: bool = false) -> Node2D:
	var figura = Node2D.new()
	figura.z_index = z_personajes
	add_child(figura)
	figura.global_position = posicion
	var temporal = escena.instantiate()
	var encontrados = temporal.find_children("*", "AnimatedSprite2D", true, false)
	if not encontrados.is_empty():
		var sprite: AnimatedSprite2D = encontrados[0]
		sprite.owner = null
		sprite.get_parent().remove_child(sprite)
		figura.add_child(sprite)
		sprite.flip_h = mirar_izquierda
		if sprite.sprite_frames and sprite.sprite_frames.has_animation(&"idle"):
			sprite.play(&"idle")
	temporal.free()
	return figura


## Convierte a un personaje en tienda: al hablarle se abre la ventana de compra.
## No atiende mientras haya enemigos vivos.
func crear_tienda(sobre: Node2D, vendedor: String, saludo: String, articulos: Array, radio: float = 110.0) -> NPCHistoria:
	var npc = NPCHistoria.new()
	npc.radio = radio
	npc.simbolo_aviso = "$"
	npc.texto_indicacion = "Tienda: Enter o botón de mano"
	sobre.add_child(npc)
	npc.hablar.connect(_abrir_tienda.bind(vendedor, saludo, articulos))
	return npc


func _abrir_tienda(vendedor: String, saludo: String, articulos: Array) -> void:
	if Time.get_ticks_msec() - _tienda_cerrada_ms < 400 or dialogo._activo:
		return
	if _hay_enemigos_vivos():
		bolsa.avisar("¡Ahora no! Primero acaba con los enemigos.", Color(1, 0.7, 0.5))
		return
	var tienda = TiendaUI.new()
	tienda.name = "Tienda"
	tienda.bolsa = bolsa
	tienda.jugador = jugador
	tienda.vendedor = vendedor
	tienda.saludo = saludo
	tienda.articulos = articulos
	tienda.compro.connect(func(_articulo): guardar_progreso())
	tienda.cerrada.connect(func():
		_tienda_cerrada_ms = Time.get_ticks_msec()
		_tiendas_cerradas += 1
		tienda_cerrada.emit())
	add_child(tienda)


func _hay_enemigos_vivos() -> bool:
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if is_instance_valid(enemigo) and not enemigo.get("is_dead"):
			return true
	return false


func soltar_botin(item_id: String, posicion: Vector2) -> Node2D:
	var botin = Node2D.new()
	botin.set_script(SCRIPT_BOTIN)
	botin.set("item_id", item_id)
	botin.name = "Botin_" + item_id
	add_child(botin)
	botin.global_position = posicion
	return botin


# ─────────────────────────────────────────────────────────────
#  ESPERAS PARA LA HISTORIA
# ─────────────────────────────────────────────────────────────
## Reglas de los flujos (las esperas de esta sección ya las cumplen):
##  - Esperar solo `process_frame`, con `siguiente_frame()` o con estas
##    funciones. Al salir por el menú de pausa o tras el Game Over, Godot lo
##    emite después de quitar el capítulo del árbol y antes de liberarlo,
##    así que cada espera alcanza a terminar. Una corrutina que siguiera
##    esperando un temporizador, un tween o una señal cuando se libera la
##    escena se quedaría en memoria, con lo que usa, hasta cerrar el juego.
##  - Después de cada `await`, salir con `if not vigente(): return`. Si el
##    flujo siguiera fuera del árbol, cada paso fallaría y saltaría al
##    siguiente, hasta guardar y cambiar de capítulo.
func siguiente_frame() -> void:
	await get_tree().process_frame


## `true` mientras el capítulo sigue en pantalla.
func vigente() -> bool:
	return not _saliendo and is_inside_tree()


func jugador_vivo() -> bool:
	return is_instance_valid(jugador) and not jugador.get("is_dead")


## Espera a que el jugador llegue cerca de `posicion` (con flecha guía).
func llegar_a(posicion: Vector2, radio: float = 160.0) -> void:
	objetivo.fijar_destino(posicion)
	while not (jugador_vivo() and jugador.global_position.distance_to(posicion) <= radio):
		await siguiente_frame()
		if not vigente(): return
	objetivo.quitar_destino()
	_avanzar_reaparicion()


## Espera a que el jugador hable con un NPC.
func hablar_con(npc: NPCHistoria) -> void:
	objetivo.fijar_destino(npc)
	var hablo := [false]
	npc.hablar.connect(func(): hablo[0] = true, CONNECT_ONE_SHOT)
	while not hablo[0]:
		await siguiente_frame()
		if not vigente(): return
	npc.desactivar()
	objetivo.quitar_destino()
	_avanzar_reaparicion()


## Espera a que el jugador recoja un objeto del suelo.
func esperar_recoger(botin: Node2D) -> void:
	objetivo.fijar_destino(botin)
	while is_instance_valid(botin) and not botin.is_queued_for_deletion():
		await siguiente_frame()
		if not vigente(): return
	objetivo.quitar_destino()
	_avanzar_reaparicion()


## Espera a que el jugador cierre la próxima tienda que abra.
func esperar_tienda() -> void:
	var cerradas := _tiendas_cerradas
	while _tiendas_cerradas == cerradas:
		await siguiente_frame()
		if not vigente(): return


## Espera `segundos` de juego: no cuentan mientras el juego está en pausa.
func esperar(segundos: float) -> void:
	var restante := segundos
	while restante > 0.0:
		await siguiente_frame()
		if not vigente(): return
		if not get_tree().paused:
			restante -= get_process_delta_time()


## Espera a que termine una animación de las pantallas del capítulo.
func esperar_tween(t: Tween) -> void:
	while t.is_valid() and t.is_running():
		await siguiente_frame()
		if not vigente(): return


# ─────────────────────────────────────────────────────────────
#  REAPARICIÓN
# ─────────────────────────────────────────────────────────────
## Mueve el punto donde reaparece el caballero al perder una vida.
func fijar_reaparicion(posicion: Vector2) -> void:
	if not is_instance_valid(_reaparicion):
		_reaparicion = Marker2D.new()
		_reaparicion.name = "PuntoReaparicion"
		add_child(_reaparicion)
	_reaparicion.global_position = posicion


## Al cumplir un objetivo, el caballero está en un lugar al que se puede
## llegar: desde ahí reaparecerá.
func _avanzar_reaparicion() -> void:
	if jugador_vivo():
		fijar_reaparicion(jugador.global_position)


## El caballero lo llama al reaparecer (`caballero.gd`, igual que en Arcade).
## Sin este método reaparecía donde cayó, en plena horda.
func get_current_spawn_shape() -> Node2D:
	return _reaparicion


# ─────────────────────────────────────────────────────────────
#  GUARDADO
# ─────────────────────────────────────────────────────────────
## Guarda el punto de control del capítulo actual con el estado de ahora
## (nivel, equipo, oro y pociones). Se llama al empezar y al comprar.
func guardar_progreso() -> void:
	if _puede_guardar():
		HistoriaProgreso.guardar(numero_capitulo, _estado_guardado())


## Fuera del árbol no se guarda nada. Un capítulo anterior al guardado
## tampoco guarda, para no borrar el avance de la historia.
func _puede_guardar() -> bool:
	return vigente() and is_instance_valid(jugador) \
		and numero_capitulo >= HistoriaProgreso.capitulo_guardado()


func _estado_guardado() -> Dictionary:
	var datos = HistoriaProgreso.capturar_jugador(jugador)
	datos.merge(bolsa.capturar(), true)
	return datos


## Sin cantidad, cura toda la vida.
func curar_jugador(cantidad: int = -1) -> void:
	if jugador_vivo() and jugador.has_method("curar"):
		jugador.curar(int(jugador.get("vida_maxima")) if cantidad < 0 else cantidad)
