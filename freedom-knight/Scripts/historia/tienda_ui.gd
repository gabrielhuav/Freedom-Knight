## ============================================================
##  tienda_ui.gd — Freedom Knight (Modo Historia)
##  Ventana de tienda: pausa el juego, lista los artículos del
##  vendedor y cobra con el oro de la BolsaHistoria.
##  Cada artículo es un diccionario:
##    {"id", "tipo": "pocion" | "curar" | "equipo", "nombre",
##     "descripcion", "precio"}   (en "equipo", id = id del catálogo)
## ============================================================
class_name TiendaUI
extends CanvasLayer

signal cerrada
signal compro(articulo: Dictionary)

const EquipoAssets = preload("res://Scenes/UI/Objetos/equipo_assets.gd")
const TEX_MONEDA: Texture2D = preload("res://SpritesDelJuego/UI/moneda.png")
const TEX_POCION: Texture2D = preload("res://SpritesDelJuego/Pociones/PocionDeVida.png")
const SONIDO_COMPRA: AudioStream = preload("res://Sonidos/Efectos/TomarPocion.mp3")
const TEX_CORAZON: Texture2D = preload("res://Scenes/Efectos/corazon uno.png")
const COLOR_ORO := Color(1.0, 0.82, 0.3)
## Igual que CAPACIDAD_INVENTARIO del caballero.
const CAPACIDAD_MOCHILA: int = 12

var bolsa: BolsaHistoria
var jugador: Node
var vendedor: String = ""
var saludo: String = ""
var articulos: Array = []

var _ventana: PanelContainer
var _texto_oro: Label
var _lista: VBoxContainer
var _mensaje: Label
var _boton_salir: Button
var _sonido: AudioStreamPlayer
var _pausa_previa: bool = false


func _ready() -> void:
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construir()
	_pausa_previa = get_tree().paused
	get_tree().paused = true
	_refrescar()
	_boton_salir.grab_focus.call_deferred()


func _input(event: InputEvent) -> void:
	# Esc / botón de menú cierran la tienda (y no abren la pausa).
	if event.is_action_pressed("menu") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		cerrar()


func cerrar() -> void:
	if is_queued_for_deletion():
		return
	get_tree().paused = _pausa_previa
	cerrada.emit()
	queue_free()


func _comprar(articulo: Dictionary) -> void:
	var motivo = _motivo_no_disponible(articulo)
	if motivo != "":
		_avisar(motivo, Color(1, 0.6, 0.5))
		return
	var precio: int = int(articulo.get("precio", 0))
	var entregado := false
	var mensaje := ""
	match str(articulo.get("tipo", "")):
		"pocion":
			entregado = bolsa.agregar_pocion()
			mensaje = "Compraste una poción. Úsala en combate con el botón de poción o la tecla R."
		"curar":
			jugador.curar(int(jugador.get("vida_maxima")))
			entregado = true
			mensaje = "Recuperaste toda tu vida."
		"equipo":
			entregado = jugador.agregar_equipo(str(articulo["id"]))
			mensaje = "¡Comprado! Equípalo desde la mochila."
	# Primero se entrega y después se cobra: si la entrega falla, no se pierde oro.
	# `_motivo_no_disponible()` ya comprobó que alcanza el oro.
	if not entregado:
		_avisar("No se pudo completar la compra.", Color(1, 0.6, 0.5))
		return
	bolsa.gastar(precio)
	_avisar(mensaje, Color(0.6, 1, 0.6))
	_sonido.play()
	compro.emit(articulo)
	_refrescar()
	_boton_salir.grab_focus()


## Texto que explica por qué no se puede comprar ("" si sí se puede).
func _motivo_no_disponible(articulo: Dictionary) -> String:
	match str(articulo.get("tipo", "")):
		"pocion":
			if bolsa.pociones >= BolsaHistoria.MAX_POCIONES:
				return "Tu bolsa ya está llena de pociones (%d)." % BolsaHistoria.MAX_POCIONES
		"curar":
			if int(jugador.get("salud_actual")) >= int(jugador.get("vida_maxima")):
				return "Tu vida ya está llena."
		"equipo":
			if _ya_tiene(str(articulo["id"])):
				return "Ya tienes este objeto."
			var inventario: Array = jugador.get("inventario_equipo")
			if inventario.size() >= CAPACIDAD_MOCHILA:
				return "Tu mochila está llena."
	if not bolsa.puede_pagar(int(articulo.get("precio", 0))):
		return "No te alcanza el oro."
	return ""


func _ya_tiene(item_id: String) -> bool:
	var inventario: Array = jugador.get("inventario_equipo")
	return inventario.has(item_id)


# ─────────────────────────────────────────────────────────────
#  INTERFAZ (mismo estilo que la mochila)
# ─────────────────────────────────────────────────────────────
func _construir() -> void:
	_sonido = AudioStreamPlayer.new()
	_sonido.stream = SONIDO_COMPRA
	add_child(_sonido)

	var capa = ColorRect.new()
	capa.color = Color(0.02, 0.025, 0.065, 0.8)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(capa)

	_ventana = PanelContainer.new()
	var fondo = StyleBoxFlat.new()
	fondo.bg_color = Color(0.09, 0.11, 0.18, 0.98)
	fondo.border_color = Color(0.64, 0.47, 0.20)
	fondo.set_border_width_all(3)
	fondo.set_corner_radius_all(12)
	fondo.content_margin_left = 16
	fondo.content_margin_right = 16
	fondo.content_margin_top = 12
	fondo.content_margin_bottom = 12
	_ventana.add_theme_stylebox_override("panel", fondo)
	capa.add_child(_ventana)

	var contenido = VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 8)
	_ventana.add_child(contenido)

	var cabecera = HBoxContainer.new()
	cabecera.add_theme_constant_override("separation", 10)
	contenido.add_child(cabecera)
	var titulo = Label.new()
	titulo.text = "TIENDA — %s" % vendedor.to_upper()
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", Color.GOLD)
	cabecera.add_child(titulo)
	var moneda = TextureRect.new()
	moneda.texture = TEX_MONEDA
	moneda.custom_minimum_size = Vector2(28, 28)
	moneda.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	moneda.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	moneda.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cabecera.add_child(moneda)
	_texto_oro = Label.new()
	_texto_oro.add_theme_font_size_override("font_size", 20)
	_texto_oro.add_theme_color_override("font_color", COLOR_ORO)
	cabecera.add_child(_texto_oro)
	_boton_salir = Button.new()
	_boton_salir.text = "Salir"
	_boton_salir.custom_minimum_size = Vector2(90, 44)
	_boton_salir.pressed.connect(cerrar)
	cabecera.add_child(_boton_salir)

	if saludo != "":
		var texto_saludo = Label.new()
		texto_saludo.text = "«%s»" % saludo
		texto_saludo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto_saludo.add_theme_font_size_override("font_size", 15)
		texto_saludo.add_theme_color_override("font_color", Color(0.85, 0.85, 0.95))
		contenido.add_child(texto_saludo)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contenido.add_child(scroll)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
	scroll.add_child(_lista)

	_mensaje = Label.new()
	_mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mensaje.custom_minimum_size = Vector2(0, 40)
	_mensaje.add_theme_font_size_override("font_size", 15)
	_mensaje.text = "El oro lo sueltan los enemigos al caer."
	contenido.add_child(_mensaje)

	capa.resized.connect(_ajustar_ventana)
	_ajustar_ventana.call_deferred()


func _ajustar_ventana() -> void:
	if not is_instance_valid(_ventana):
		return
	var tam = _ventana.get_viewport_rect().size
	_ventana.size = Vector2(minf(600.0, tam.x - 28.0), minf(480.0, tam.y - 28.0))
	_ventana.position = (tam - _ventana.size) * 0.5


func _refrescar() -> void:
	_texto_oro.text = str(bolsa.oro)
	for hijo in _lista.get_children():
		hijo.queue_free()
	for articulo in articulos:
		_lista.add_child(_fila(articulo))


func _fila(articulo: Dictionary) -> Control:
	var fila = PanelContainer.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.14, 0.16, 0.25, 1)
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 8
	estilo.content_margin_right = 8
	estilo.content_margin_top = 6
	estilo.content_margin_bottom = 6
	fila.add_theme_stylebox_override("panel", estilo)
	var caja = HBoxContainer.new()
	caja.add_theme_constant_override("separation", 10)
	fila.add_child(caja)

	var icono = TextureRect.new()
	icono.texture = _icono(articulo)
	icono.custom_minimum_size = Vector2(48, 48)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if articulo.get("tipo") == "equipo" else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	caja.add_child(icono)

	var textos = VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.add_theme_constant_override("separation", 0)
	caja.add_child(textos)
	var nombre = Label.new()
	nombre.text = str(articulo.get("nombre", ""))
	if articulo.get("tipo") == "pocion":
		nombre.text += "   (tienes %d/%d)" % [bolsa.pociones, BolsaHistoria.MAX_POCIONES]
	nombre.add_theme_font_size_override("font_size", 17)
	textos.add_child(nombre)
	var descripcion = Label.new()
	descripcion.text = str(articulo.get("descripcion", ""))
	descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	descripcion.add_theme_font_size_override("font_size", 13)
	descripcion.add_theme_color_override("font_color", Color(0.78, 0.8, 0.9))
	textos.add_child(descripcion)

	var boton = Button.new()
	boton.custom_minimum_size = Vector2(110, 44)
	boton.icon = TEX_MONEDA
	boton.expand_icon = false
	boton.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var motivo = _motivo_no_disponible(articulo)
	if articulo.get("tipo") == "equipo" and _ya_tiene(str(articulo["id"])):
		boton.text = "Tuyo"
		boton.icon = null
		boton.disabled = true
	else:
		boton.text = " %d" % int(articulo.get("precio", 0))
		# Sigue pulsable para explicar por qué no se puede comprar.
		if motivo != "":
			boton.modulate = Color(1, 1, 1, 0.5)
	boton.tooltip_text = motivo
	boton.pressed.connect(_comprar.bind(articulo))
	caja.add_child(boton)
	return fila


func _icono(articulo: Dictionary) -> Texture2D:
	match str(articulo.get("tipo", "")):
		"equipo":
			return EquipoAssets.obtener_textura(str(articulo["id"]))
		"curar":
			return TEX_CORAZON
	return TEX_POCION


func _avisar(texto: String, color: Color) -> void:
	_mensaje.text = texto
	_mensaje.add_theme_color_override("font_color", color)
