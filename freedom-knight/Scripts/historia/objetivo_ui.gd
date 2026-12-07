## ============================================================
##  objetivo_ui.gd — Freedom Knight (Modo Historia)
##  Muestra el objetivo actual arriba al centro y una flecha que
##  guía al jugador hacia el destino cuando está fuera de pantalla.
## ============================================================
class_name ObjetivoUI
extends CanvasLayer

const COLOR_DORADO := Color(0.95, 0.78, 0.35)
const MARGEN_FLECHA: float = 60.0

var _panel: PanelContainer
var _titulo: Label
var _texto: Label
var _flecha: Control
var _raiz: Control
var _botones: Node = null

## Destino de la flecha: un Vector2 en el mundo o un Node2D a seguir.
var _destino = null


func _ready() -> void:
	layer = 20
	# Debe seguir corriendo con el juego en pausa para esconderse del menú.
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("hud_historia")
	_construir()
	_panel.visible = false


func mostrar(texto: String) -> void:
	_texto.text = texto
	_panel.visible = true
	_panel.pivot_offset = _panel.size / 2.0
	_panel.scale = Vector2(1.15, 1.15)
	_panel.modulate = Color(1, 1, 1, 0)
	var t = create_tween().set_parallel(true)
	t.tween_property(_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_panel, "modulate:a", 1.0, 0.2)


## Cambia el texto sin animación (por ejemplo, un contador 2/3).
func actualizar(texto: String) -> void:
	_texto.text = texto


func ocultar() -> void:
	_panel.visible = false
	quitar_destino()


func fijar_destino(destino) -> void:
	_destino = destino
	_flecha.visible = true


func quitar_destino() -> void:
	_destino = null
	_flecha.visible = false


func _construir() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	var raiz = _raiz

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.offset_left = -260
	_panel.offset_right = 260
	_panel.offset_top = 14
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.05, 0.04, 0.08, 0.78)
	estilo.border_color = Color(COLOR_DORADO, 0.7)
	estilo.border_width_bottom = 2
	estilo.set_corner_radius_all(8)
	estilo.content_margin_left = 16
	estilo.content_margin_right = 16
	estilo.content_margin_top = 6
	estilo.content_margin_bottom = 8
	_panel.add_theme_stylebox_override("panel", estilo)
	raiz.add_child(_panel)

	var columna = VBoxContainer.new()
	columna.add_theme_constant_override("separation", 0)
	columna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(columna)

	_titulo = Label.new()
	_titulo.text = "OBJETIVO"
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_font_size_override("font_size", 12)
	_titulo.add_theme_color_override("font_color", COLOR_DORADO)
	columna.add_child(_titulo)

	_texto = Label.new()
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 18)
	_texto.add_theme_color_override("font_color", Color.WHITE)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 4)
	columna.add_child(_texto)

	_flecha = Control.new()
	_flecha.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flecha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flecha.visible = false
	_flecha.draw.connect(_dibujar_flecha)
	raiz.add_child(_flecha)


func _process(_delta: float) -> void:
	_raiz.visible = not _hud_tapado()
	if _flecha.visible:
		_flecha.queue_redraw()


## El menú de pausa y la mochila viven en una capa más baja; mientras
## estén abiertos, el objetivo se esconde para no taparlos.
func _hud_tapado() -> bool:
	if not is_instance_valid(_botones):
		var escena = get_tree().current_scene
		_botones = escena.find_child("Botones", true, false) if escena else null
		if not is_instance_valid(_botones):
			return false
	var menu = _botones.get("menu_pausa")
	if is_instance_valid(menu) and menu.visible:
		return true
	var inventario = _botones.get_node_or_null("InventarioUI")
	return is_instance_valid(inventario) and inventario.has_method("esta_abierto") and inventario.esta_abierto()


func _posicion_destino() -> Variant:
	if typeof(_destino) == TYPE_VECTOR2:
		return _destino
	# El destino puede ser un nodo ya liberado (p. ej. un objeto recogido):
	# `is` falla con instancias liberadas, así que se comprueba antes.
	if typeof(_destino) == TYPE_OBJECT:
		return _destino.global_position if is_instance_valid(_destino) and _destino is Node2D else null
	return null


func _dibujar_flecha() -> void:
	var mundo = _posicion_destino()
	if mundo == null:
		return
	var tam: Vector2 = _flecha.get_viewport_rect().size
	var pantalla: Vector2 = _flecha.get_viewport().get_canvas_transform() * mundo
	var centro: Vector2 = tam / 2.0
	var area := Rect2(Vector2.ZERO, tam).grow(-MARGEN_FLECHA)
	var oscilacion = sin(Time.get_ticks_msec() / 180.0) * 6.0

	if area.has_point(pantalla):
		# Destino visible: marcador que rebota encima del punto.
		var punta = pantalla + Vector2(0, -70 + oscilacion)
		_triangulo(punta, Vector2.DOWN, 18.0)
		return

	# Destino fuera de pantalla: flecha en el borde apuntando hacia él.
	var dir = (pantalla - centro).normalized()
	var escala_x = (area.size.x / 2.0) / max(abs(dir.x), 0.001)
	var escala_y = (area.size.y / 2.0) / max(abs(dir.y), 0.001)
	var borde = centro + dir * min(escala_x, escala_y)
	_triangulo(borde + dir * oscilacion, dir, 22.0)


func _triangulo(punta: Vector2, dir: Vector2, tam: float) -> void:
	var lado = dir.orthogonal()
	var base = punta - dir * tam * 1.6
	var puntos = PackedVector2Array([punta, base + lado * tam, base - lado * tam])
	var contorno = PackedVector2Array([punta + dir * 3.0, base + lado * (tam + 3.0) - dir * 2.0, base - lado * (tam + 3.0) - dir * 2.0])
	_flecha.draw_colored_polygon(contorno, Color(0, 0, 0, 0.8))
	_flecha.draw_colored_polygon(puntos, COLOR_DORADO)
