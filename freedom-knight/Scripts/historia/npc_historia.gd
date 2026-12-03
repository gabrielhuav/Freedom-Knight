## ============================================================
##  npc_historia.gd — Freedom Knight (Modo Historia)
##  Punto de conversación. Se coloca sobre un personaje y, cuando
##  el jugador está cerca, muestra un aviso y emite `hablar` al
##  presionar Interactuar (Enter / botón táctil).
## ============================================================
class_name NPCHistoria
extends Node2D

signal hablar

@export var radio: float = 95.0
## Muestra un "!" sobre el personaje para indicar que tiene algo que decir.
@export var tiene_aviso: bool = true
## Símbolo que flota sobre el personaje ("!" para hablar, "$" para tienda).
@export var simbolo_aviso: String = "!"
@export var texto_indicacion: String = "Hablar: Enter o botón de mano"

var activo: bool = true
var _cerca: bool = false
var _aviso: Label
var _indicacion: Label


func _ready() -> void:
	z_index = 20
	_aviso = Label.new()
	_aviso.text = simbolo_aviso
	_aviso.add_theme_font_size_override("font_size", 34)
	_aviso.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_aviso.add_theme_constant_override("outline_size", 6)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.custom_minimum_size = Vector2(40, 40)
	_aviso.position = Vector2(-20, -115)
	add_child(_aviso)
	var rebote = create_tween().set_loops()
	rebote.tween_property(_aviso, "position:y", -125.0, 0.4).set_trans(Tween.TRANS_SINE)
	rebote.tween_property(_aviso, "position:y", -115.0, 0.4).set_trans(Tween.TRANS_SINE)

	_indicacion = Label.new()
	_indicacion.text = texto_indicacion
	_indicacion.add_theme_font_size_override("font_size", 13)
	_indicacion.add_theme_color_override("font_color", Color.WHITE)
	_indicacion.add_theme_color_override("font_outline_color", Color.BLACK)
	_indicacion.add_theme_constant_override("outline_size", 4)
	_indicacion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_indicacion.custom_minimum_size = Vector2(240, 20)
	_indicacion.position = Vector2(-120, 45)
	_indicacion.visible = false
	add_child(_indicacion)
	_actualizar_visibilidad()


func _process(_delta: float) -> void:
	var jugador = PlayerRegistry.get_local_player()
	var cerca = activo and is_instance_valid(jugador) and not jugador.get("is_dead") \
		and jugador.global_position.distance_to(global_position) <= radio
	if cerca != _cerca:
		_cerca = cerca
		_actualizar_visibilidad()
	if _cerca and not get_tree().paused and Input.is_action_just_pressed("interact"):
		hablar.emit()


func desactivar() -> void:
	activo = false
	_cerca = false
	_actualizar_visibilidad()


func _actualizar_visibilidad() -> void:
	if _aviso:
		_aviso.visible = activo and tiene_aviso and not _cerca
	if _indicacion:
		_indicacion.visible = activo and _cerca
