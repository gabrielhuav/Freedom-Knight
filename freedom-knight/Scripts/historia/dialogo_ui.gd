## ============================================================
##  dialogo_ui.gd — Freedom Knight (Modo Historia)
##  Cuadro de diálogo reutilizable. Pausa el juego mientras se
##  muestra, escribe el texto letra por letra y avanza con
##  Enter / Espacio / botón de interactuar o tocando la pantalla.
##
##  Uso:
##      await dialogo.reproducir([
##          {"quien": "Aldric", "texto": "Hola."},
##          {"quien": "", "texto": "Narración sin nombre."},
##      ])
## ============================================================
class_name DialogoUI
extends CanvasLayer

## Se emite al cerrar cada diálogo, con el juego ya reanudado.
signal terminado

const VELOCIDAD_LETRAS: float = 45.0 # letras por segundo
const PAUSA_ANTI_REBOTE_MS: int = 180

## Con el diálogo abierto, o con esto activo (títulos del capítulo), la
## acción `menu` (Esc, Retroceso, Q, Start) no abre la pausa.
var bloquear_pausa: bool = false

var _personajes: Dictionary = {} # nombre -> {"color": Color, "retrato": Texture2D}
var _lineas: Array = []
var _indice: int = 0
var _activo: bool = false
var _escribiendo: bool = false
var _letras: float = 0.0
var _inicio_linea_ms: int = 0
var _estado_pausa_previo: bool = false
var _ocultos: Array = []
var _abiertos: int = 0 # diálogos empezados
var _cerrados: int = 0 # diálogos cerrados, con el juego ya reanudado

var _raiz: Control
var _panel: PanelContainer
var _retrato: TextureRect
var _marco_retrato: PanelContainer
var _nombre: Label
var _texto: Label
var _indicador: Label


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construir()
	visible = false


func registrar_personaje(nombre: String, color: Color, retrato: Texture2D = null) -> void:
	_personajes[nombre] = {"color": color, "retrato": retrato}



## Muestra las líneas y espera a que el jugador las lea. Si el diálogo sale
## del árbol (se cerró el capítulo), termina sin seguir esperando: quien lo
## llama debe comprobarlo (en los capítulos, con `vigente()`).
## Igual que los flujos de `CapituloHistoria`, solo espera `process_frame`.
func reproducir(lineas: Array) -> void:
	if lineas.is_empty():
		return
	# Si ya hay un diálogo en pantalla, espera su turno.
	while _abiertos > _cerrados:
		await get_tree().process_frame
		if not is_inside_tree(): return
	_abiertos += 1
	var turno := _abiertos
	_lineas = lineas
	_indice = 0
	_activo = true
	_estado_pausa_previo = get_tree().paused
	get_tree().paused = true
	_ocultar_hud(true)
	visible = true
	_raiz.modulate.a = 0.0
	create_tween().tween_property(_raiz, "modulate:a", 1.0, 0.15)
	_mostrar_linea()
	while _cerrados < turno:
		await get_tree().process_frame
		if not is_inside_tree(): return


# ─────────────────────────────────────────────────────────────
#  CONSTRUCCIÓN DE LA INTERFAZ
# ─────────────────────────────────────────────────────────────
func _construir() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_raiz)

	# Oscurecer un poco la parte de abajo para que el texto resalte.
	var sombra = ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.35)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(sombra)

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 40
	_panel.offset_right = -40
	_panel.offset_top = -200
	_panel.offset_bottom = -24
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.06, 0.05, 0.09, 0.94)
	estilo.border_color = Color(0.85, 0.7, 0.35)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(10)
	estilo.content_margin_left = 18
	estilo.content_margin_right = 18
	estilo.content_margin_top = 14
	estilo.content_margin_bottom = 14
	_panel.add_theme_stylebox_override("panel", estilo)
	_raiz.add_child(_panel)

	var fila = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 18)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(fila)

	_marco_retrato = PanelContainer.new()
	_marco_retrato.custom_minimum_size = Vector2(130, 130)
	_marco_retrato.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_marco_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo_retrato = StyleBoxFlat.new()
	estilo_retrato.bg_color = Color(0.15, 0.13, 0.2)
	estilo_retrato.border_color = Color(0.85, 0.7, 0.35, 0.8)
	estilo_retrato.set_border_width_all(2)
	estilo_retrato.set_corner_radius_all(8)
	_marco_retrato.add_theme_stylebox_override("panel", estilo_retrato)
	fila.add_child(_marco_retrato)

	_retrato = TextureRect.new()
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marco_retrato.add_child(_retrato)

	var columna = VBoxContainer.new()
	columna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columna.add_theme_constant_override("separation", 6)
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(columna)

	_nombre = Label.new()
	_nombre.add_theme_font_size_override("font_size", 22)
	_nombre.add_theme_color_override("font_outline_color", Color.BLACK)
	_nombre.add_theme_constant_override("outline_size", 4)
	columna.add_child(_nombre)

	_texto = Label.new()
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto.add_theme_font_size_override("font_size", 20)
	_texto.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	columna.add_child(_texto)

	_indicador = Label.new()
	_indicador.text = "▼ Toca o presiona Enter"
	_indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_indicador.add_theme_font_size_override("font_size", 13)
	_indicador.add_theme_color_override("font_color", Color(0.85, 0.7, 0.35))
	columna.add_child(_indicador)
	var parpadeo = create_tween().set_loops()
	parpadeo.tween_property(_indicador, "modulate:a", 0.25, 0.5)
	parpadeo.tween_property(_indicador, "modulate:a", 1.0, 0.5)


# ─────────────────────────────────────────────────────────────
#  FLUJO
# ─────────────────────────────────────────────────────────────
func _mostrar_linea() -> void:
	var linea: Dictionary = _lineas[_indice]
	var quien: String = str(linea.get("quien", ""))
	var datos: Dictionary = _personajes.get(quien, {})

	_nombre.text = quien
	_nombre.visible = quien != ""
	_nombre.add_theme_color_override("font_color", datos.get("color", Color(0.85, 0.7, 0.35)))

	var retrato: Texture2D = datos.get("retrato", null)
	_retrato.texture = retrato
	_marco_retrato.visible = retrato != null

	_texto.text = str(linea.get("texto", ""))
	# Las narraciones (sin nombre) van en cursiva visual: color más tenue.
	_texto.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88) if quien != "" else Color(0.8, 0.8, 0.9))
	_texto.visible_characters = 0
	_letras = 0.0
	_escribiendo = true
	_indicador.visible = false
	_inicio_linea_ms = Time.get_ticks_msec()


func _process(delta: float) -> void:
	if not _activo or not _escribiendo:
		return
	_letras += VELOCIDAD_LETRAS * delta
	_texto.visible_characters = int(_letras)
	if _texto.visible_characters >= _texto.get_total_character_count():
		_terminar_escritura()


func _terminar_escritura() -> void:
	_escribiendo = false
	_texto.visible_characters = -1
	_indicador.visible = true


func _avanzar() -> void:
	if Time.get_ticks_msec() - _inicio_linea_ms < PAUSA_ANTI_REBOTE_MS:
		return
	if _escribiendo:
		_terminar_escritura()
		return
	_indice += 1
	if _indice < _lineas.size():
		_mostrar_linea()
	else:
		_cerrar()


func _cerrar() -> void:
	_activo = false
	visible = false
	_ocultar_hud(false)
	# Reanudar en el siguiente frame para que la misma tecla no ataque.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	get_tree().paused = _estado_pausa_previo
	_cerrados += 1
	terminado.emit()


func _input(event: InputEvent) -> void:
	if not (_activo or bloquear_pausa):
		return
	# Este nodo se agrega después del HUD, así que recibe `_input` antes.
	# Si la pausa se abriera aquí, quedaría en una capa oculta y, al cerrar
	# el diálogo, el juego seguiría con el héroe congelado por el menú.
	if event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		return
	if not _activo:
		return
	var avanzar := false
	if event.is_action_pressed("interact") or event.is_action_pressed("attack") or event.is_action_pressed("ui_accept"):
		avanzar = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		avanzar = true
	elif event is InputEventScreenTouch and event.pressed:
		avanzar = true
	if avanzar:
		get_viewport().set_input_as_handled()
		_avanzar()


## Oculta los controles táctiles y el HUD de la historia mientras se habla.
func _ocultar_hud(ocultar: bool) -> void:
	if ocultar:
		_ocultos.clear()
		var escena = get_tree().current_scene
		if escena == null:
			return
		var candidatos: Array = [escena.find_child("Botones", true, false)]
		candidatos.append_array(get_tree().get_nodes_in_group("hud_historia"))
		for nodo in candidatos:
			if is_instance_valid(nodo) and nodo != self and nodo.get("visible") == true:
				nodo.visible = false
				_ocultos.append(nodo)
	else:
		for nodo in _ocultos:
			if is_instance_valid(nodo):
				nodo.visible = true
		_ocultos.clear()
