## ============================================================
##  C1_inicio.gd — Freedom Knight (Modo Historia)
##  Entrada al modo historia. Si hay progreso guardado ofrece
##  continuar o empezar de nuevo; después narra la introducción
##  y carga el capítulo correspondiente.
## ============================================================
extends Control

const ESCENA_MENU: String = "res://Scenes/UI/MainMenu.tscn"
const COLOR_DORADO := Color(0.95, 0.78, 0.35)

const NARRACION: Array[String] = [
	"Durante generaciones, el reino vivió en paz bajo la protección de sus caballeros.",
	"Hasta que llegó el Lord Caballero de la Sombra.",
	"Con un ejército de caballeros oscuros, conquistó castillo tras castillo y quemó cada aldea que se le resistió.",
	"Los pocos caballeros que quedaban huyeron... o se unieron a él.",
	"Pero uno de ellos no se rindió.",
	"Esta es la historia del último caballero libre: el Freedom Knight.",
]

var _fondo: ColorRect
var _texto: Label
var _indicacion: Label
var _opciones: VBoxContainer
var _saltar: Button
var _musica: AudioStreamPlayer
var _indice: int = -1
var _narrando: bool = false
var _cambiando: bool = false
var _ultimo_avance_ms: int = 0


func _ready() -> void:
	# Modo de un jugador: cerrar cualquier sesión de red, igual que el menú Arcade.
	NetworkManager.cleanup()
	PlayerRegistry.clear()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_construir()
	if HistoriaProgreso.hay_progreso():
		_mostrar_opciones()
	else:
		_empezar_narracion()


func _construir() -> void:
	_fondo = ColorRect.new()
	_fondo.color = Color(0.02, 0.02, 0.04)
	_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fondo)

	_texto = Label.new()
	_texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_texto.offset_left = 120
	_texto.offset_right = -120
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 30)
	_texto.add_theme_color_override("font_color", Color(0.93, 0.9, 0.82))
	add_child(_texto)

	_indicacion = Label.new()
	_indicacion.text = "Toca o presiona Enter para continuar"
	_indicacion.anchor_left = 0.0
	_indicacion.anchor_right = 1.0
	_indicacion.anchor_top = 1.0
	_indicacion.anchor_bottom = 1.0
	_indicacion.offset_top = -70
	_indicacion.offset_bottom = -40
	_indicacion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_indicacion.add_theme_font_size_override("font_size", 15)
	_indicacion.add_theme_color_override("font_color", COLOR_DORADO)
	_indicacion.visible = false
	add_child(_indicacion)

	var saltar = _boton("Saltar ▶▶")
	saltar.anchor_left = 1.0
	saltar.anchor_right = 1.0
	saltar.offset_left = -170
	saltar.offset_right = -20
	saltar.offset_top = 20
	saltar.offset_bottom = 64
	saltar.custom_minimum_size = Vector2(150, 44)
	saltar.pressed.connect(_ir_al_capitulo.bind(1))
	saltar.name = "Saltar"
	add_child(saltar)
	_saltar = saltar

	_opciones = VBoxContainer.new()
	_opciones.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_opciones.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_opciones.grow_vertical = Control.GROW_DIRECTION_BOTH
	_opciones.custom_minimum_size = Vector2(460, 0)
	_opciones.add_theme_constant_override("separation", 16)
	_opciones.visible = false
	add_child(_opciones)

	_musica = AudioStreamPlayer.new()
	_musica.stream = load("res://Sonidos/Musica/1 - El inicio.wav")
	_musica.volume_db = -6.0
	add_child(_musica)
	_musica.play()


func _boton(texto: String) -> Button:
	var boton = Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(0, 56)
	boton.add_theme_font_size_override("font_size", 20)
	for estado in ["normal", "hover", "pressed", "focus"]:
		var estilo = StyleBoxFlat.new()
		estilo.bg_color = Color(1, 1, 1, 0.08 if estado == "normal" else 0.18)
		estilo.border_color = COLOR_DORADO if estado in ["hover", "focus"] else Color(1, 1, 1, 0.25)
		estilo.set_border_width_all(2)
		estilo.set_corner_radius_all(8)
		boton.add_theme_stylebox_override(estado, estilo)
	return boton


# ─────────────────────────────────────────────────────────────
#  CONTINUAR / NUEVA HISTORIA
# ─────────────────────────────────────────────────────────────
func _mostrar_opciones() -> void:
	_vaciar_opciones()
	get_node("Saltar").visible = false
	_opciones.visible = true
	_opciones.add_child(_titulo_opciones("MODO HISTORIA"))

	var capitulo = HistoriaProgreso.capitulo_guardado()
	var continuar: Button = null
	if HistoriaProgreso.historia_completada():
		_opciones.add_child(_aviso_opciones("¡Completaste todos los capítulos disponibles!\nLa historia continuará pronto."))
	else:
		continuar = _boton("Continuar: Capítulo %d — %s" % [capitulo, HistoriaProgreso.titulo_capitulo(capitulo)])
		continuar.pressed.connect(_ir_al_capitulo.bind(capitulo))
		_opciones.add_child(continuar)

	var nueva = _boton("Nueva historia")
	nueva.pressed.connect(func(): _pedir_confirmacion.call_deferred())
	_opciones.add_child(nueva)

	var volver = _boton("Volver al menú")
	volver.pressed.connect(func(): _cambiar_escena(ESCENA_MENU))
	_opciones.add_child(volver)

	# Navegación con teclado / mando. Con la historia completada no hay
	# «Continuar» y se enfoca «Volver al menú».
	(continuar if continuar else volver).grab_focus.call_deferred()


## «Nueva historia» borra el avance guardado, así que primero se confirma.
func _pedir_confirmacion() -> void:
	_vaciar_opciones()
	_opciones.add_child(_titulo_opciones("¿EMPEZAR DE NUEVO?"))
	var texto := "Se borrará tu historia completada, con tu nivel, oro y objetos."
	if not HistoriaProgreso.historia_completada():
		var capitulo = HistoriaProgreso.capitulo_guardado()
		texto = "Se borrará tu avance (Capítulo %d — %s), con tu nivel, oro y objetos." \
			% [capitulo, HistoriaProgreso.titulo_capitulo(capitulo)]
	_opciones.add_child(_aviso_opciones(texto))

	var confirmar = _boton("Sí, empezar de nuevo")
	confirmar.pressed.connect(_nueva_historia)
	_opciones.add_child(confirmar)
	var cancelar = _boton("Cancelar")
	cancelar.pressed.connect(func(): _mostrar_opciones.call_deferred())
	_opciones.add_child(cancelar)
	cancelar.grab_focus.call_deferred()


func _vaciar_opciones() -> void:
	for hijo in _opciones.get_children():
		_opciones.remove_child(hijo)
		hijo.queue_free()


func _titulo_opciones(texto: String) -> Label:
	var titulo = Label.new()
	titulo.text = texto
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 34)
	titulo.add_theme_color_override("font_color", COLOR_DORADO)
	return titulo


func _aviso_opciones(texto: String) -> Label:
	var aviso = Label.new()
	aviso.text = texto
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 17)
	return aviso


func _nueva_historia() -> void:
	_opciones.visible = false
	get_node("Saltar").visible = true
	_empezar_narracion()


# ─────────────────────────────────────────────────────────────
#  NARRACIÓN
# ─────────────────────────────────────────────────────────────
func _empezar_narracion() -> void:
	HistoriaProgreso.reiniciar()
	_narrando = true
	_indice = -1
	_siguiente()


func _siguiente() -> void:
	_indice += 1
	_ultimo_avance_ms = Time.get_ticks_msec()
	if _indice >= NARRACION.size():
		_narrando = false
		_ir_al_capitulo(1)
		return
	_indicacion.visible = false
	var t = create_tween()
	if _indice > 0:
		t.tween_property(_texto, "modulate:a", 0.0, 0.35)
	t.tween_callback(func(): _texto.text = NARRACION[_indice])
	t.tween_property(_texto, "modulate:a", 1.0, 0.8)
	t.tween_callback(func(): _indicacion.visible = true)


func _input(event: InputEvent) -> void:
	if not _narrando:
		return
	# Los toques/clics sobre "Saltar" son para el botón, no para avanzar
	# el texto (si no, _input se los quedaba y el botón nunca respondía).
	if _sobre_saltar(event):
		return
	var avanzar = event.is_action_pressed("interact") or event.is_action_pressed("attack") \
		or event.is_action_pressed("ui_accept") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and event.pressed)
	if avanzar and Time.get_ticks_msec() - _ultimo_avance_ms > 300:
		get_viewport().set_input_as_handled()
		_siguiente()


func _sobre_saltar(event: InputEvent) -> bool:
	if not (event is InputEventMouseButton or event is InputEventScreenTouch):
		return false
	if not is_instance_valid(_saltar) or not _saltar.visible:
		return false
	return _saltar.get_global_rect().has_point(event.position)


func _ir_al_capitulo(capitulo: int) -> void:
	var escena = HistoriaProgreso.escena_capitulo(capitulo)
	_cambiar_escena(escena if escena != "" else ESCENA_MENU)


func _cambiar_escena(ruta: String) -> void:
	if _cambiando:
		return
	_cambiando = true
	_narrando = false
	var t = create_tween()
	t.tween_property(self, "modulate", Color.BLACK, 0.5)
	await t.finished
	get_tree().change_scene_to_file(ruta)
