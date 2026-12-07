## ============================================================
##  barra_enemigo.gd — Freedom Knight (Modo Historia)
##  Nombre y barra de vida flotantes para enemigos importantes
##  que no traen una propia (por ejemplo, el Capitán Brann).
##  Lee `salud_actual` y `vida_maxima` del nodo padre.
## ============================================================
extends Node2D

var nombre: String = ""
var color: Color = Color(0.9, 0.25, 0.2)
var altura: float = -95.0

var _barra: ProgressBar
var _etiqueta: Label


func _ready() -> void:
	z_index = 30
	_etiqueta = Label.new()
	_etiqueta.text = nombre
	_etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiqueta.custom_minimum_size = Vector2(160, 18)
	_etiqueta.position = Vector2(-80, altura - 22)
	_etiqueta.add_theme_font_size_override("font_size", 13)
	_etiqueta.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	_etiqueta.add_theme_color_override("font_outline_color", Color.BLACK)
	_etiqueta.add_theme_constant_override("outline_size", 4)
	add_child(_etiqueta)

	_barra = ProgressBar.new()
	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(110, 9)
	_barra.size = Vector2(110, 9)
	_barra.position = Vector2(-55, altura)
	var fondo = StyleBoxFlat.new()
	fondo.bg_color = Color(0.1, 0.05, 0.05, 0.85)
	fondo.set_border_width_all(1)
	fondo.border_color = Color.BLACK
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = color
	_barra.add_theme_stylebox_override("background", fondo)
	_barra.add_theme_stylebox_override("fill", relleno)
	add_child(_barra)


func _process(_delta: float) -> void:
	var padre = get_parent()
	if not is_instance_valid(padre):
		return
	var maximo = float(padre.get("vida_maxima"))
	var actual = float(padre.get("salud_actual"))
	_barra.max_value = max(maximo, 1.0)
	_barra.value = clampf(actual, 0.0, maximo)
	visible = actual > 0
	# El sprite del padre se voltea, pero la barra debe quedarse derecha.
	scale = Vector2(1.0 / max(padre.scale.x, 0.01), 1.0 / max(padre.scale.y, 0.01))
