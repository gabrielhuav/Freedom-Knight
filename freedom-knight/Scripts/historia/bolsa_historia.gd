## ============================================================
##  bolsa_historia.gd — Freedom Knight (Modo Historia)
##  Oro y pociones del caballero durante la historia.
##  - Los enemigos sueltan oro al caer (lo reparte el capítulo).
##  - Muestra el oro y las vidas bajo los corazones, y un botón de
##    poción (también la acción `potion`: R o Y en el mando) para
##    curarse en pleno combate.
##  - Se guarda con el progreso de la historia.
## ============================================================
class_name BolsaHistoria
extends CanvasLayer

signal cambio

const TEX_MONEDA: Texture2D = preload("res://SpritesDelJuego/UI/moneda.png")
const TEX_POCION: Texture2D = preload("res://SpritesDelJuego/Pociones/PocionDeVida.png")
const SONIDO_POCION: AudioStream = preload("res://Sonidos/Efectos/TomarPocion.mp3")
const COLOR_ORO := Color(1.0, 0.82, 0.3)

## Vida que recupera una poción de la bolsa (2 corazones).
const CURACION_POCION: int = 4
const MAX_POCIONES: int = 5
const TAM_BOTON: float = 96.0

var oro: int = 0
var pociones: int = 0

var _raiz: Control
var _fila_oro: HBoxContainer
var _texto_oro: Label
var _boton_pocion: TouchScreenButton
var _texto_pociones: Label
var _texto_vidas: Label
var _sonido: AudioStreamPlayer


func _ready() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS
	_construir()
	_refrescar()


# ─────────────────────────────────────────────────────────────
#  ORO Y POCIONES
# ─────────────────────────────────────────────────────────────
## Suma oro; con `en_mundo` muestra "+N" flotando donde cayó el enemigo.
func agregar_oro(cantidad: int, en_mundo = null) -> void:
	if cantidad <= 0:
		return
	oro += cantidad
	_refrescar()
	cambio.emit()
	if typeof(en_mundo) == TYPE_VECTOR2:
		_texto_flotante("+%d" % cantidad, en_mundo, COLOR_ORO)
	if _fila_oro:
		_fila_oro.pivot_offset = _fila_oro.size / 2.0
		var t = create_tween()
		t.tween_property(_fila_oro, "scale", Vector2(1.2, 1.2), 0.08)
		t.tween_property(_fila_oro, "scale", Vector2.ONE, 0.12)


func puede_pagar(precio: int) -> bool:
	return oro >= precio


func gastar(precio: int) -> bool:
	if not puede_pagar(precio):
		return false
	oro -= precio
	_refrescar()
	cambio.emit()
	return true


func agregar_pocion() -> bool:
	if pociones >= MAX_POCIONES:
		return false
	pociones += 1
	_refrescar()
	cambio.emit()
	return true


## Bebe una poción de la bolsa si hace falta.
func usar_pocion() -> void:
	var jugador = PlayerRegistry.get_local_player()
	if not is_instance_valid(jugador) or jugador.get("is_dead"):
		return
	if pociones <= 0:
		_texto_flotante("No tienes pociones", jugador.global_position + Vector2(0, -90), Color(1, 0.6, 0.5))
		return
	if int(jugador.get("salud_actual")) >= int(jugador.get("vida_maxima")):
		_texto_flotante("Tu vida está llena", jugador.global_position + Vector2(0, -90), Color(0.8, 0.95, 1.0))
		return
	pociones -= 1
	jugador.curar(CURACION_POCION)
	_sonido.play()
	_texto_flotante("+%d vida" % CURACION_POCION, jugador.global_position + Vector2(0, -90), Color(0.5, 1.0, 0.5))
	_refrescar()
	cambio.emit()


## Aviso corto sobre el jugador (por ejemplo, "Ahora no").
func avisar(texto: String, color: Color = Color.WHITE) -> void:
	var jugador = PlayerRegistry.get_local_player()
	if is_instance_valid(jugador):
		_texto_flotante(texto, jugador.global_position + Vector2(0, -90), color)


func capturar() -> Dictionary:
	return {"oro": oro, "pociones": pociones}


func aplicar(datos: Dictionary) -> void:
	oro = max(0, int(datos.get("oro", 0)))
	pociones = clampi(int(datos.get("pociones", 0)), 0, MAX_POCIONES)
	_refrescar()


## Muestra las vidas del caballero, igual que el contador de Arcade.
## Cada capítulo empieza con las vidas completas.
func seguir_vidas(jugador: Node) -> void:
	if not is_instance_valid(jugador) or not jugador.has_signal("vidas_actualizadas"):
		return
	if not jugador.vidas_actualizadas.is_connected(_mostrar_vidas):
		jugador.vidas_actualizadas.connect(_mostrar_vidas)
	_mostrar_vidas(int(jugador.get("vidas_actuales")), int(jugador.get("vidas_maximas")))


func _mostrar_vidas(actuales: int, maximas: int) -> void:
	if _texto_vidas:
		_texto_vidas.text = "Vidas restantes: %d / %d" % [actuales, maximas]


# ─────────────────────────────────────────────────────────────
#  INTERFAZ
# ─────────────────────────────────────────────────────────────
func _process(_delta: float) -> void:
	# Mientras hay diálogo, tienda, mochila o menú de pausa, se esconde.
	_raiz.visible = not get_tree().paused


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or SaveManager.escribiendo_texto:
		return
	# Acción propia: Q pertenece a `menu` y abría la pausa en vez de curar.
	if event.is_action_pressed("potion"):
		usar_pocion()
		get_viewport().set_input_as_handled()


func _construir() -> void:
	_sonido = AudioStreamPlayer.new()
	_sonido.stream = SONIDO_POCION
	add_child(_sonido)

	_raiz = Control.new()
	_raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)

	# Oro: arriba a la derecha, debajo de los corazones.
	_fila_oro = HBoxContainer.new()
	_fila_oro.anchor_left = 1.0
	_fila_oro.anchor_right = 1.0
	_fila_oro.offset_left = -170
	_fila_oro.offset_right = -24
	_fila_oro.offset_top = 84
	_fila_oro.offset_bottom = 120
	_fila_oro.alignment = BoxContainer.ALIGNMENT_END
	_fila_oro.add_theme_constant_override("separation", 6)
	_fila_oro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_fila_oro)
	var moneda = TextureRect.new()
	moneda.texture = TEX_MONEDA
	moneda.custom_minimum_size = Vector2(32, 32)
	moneda.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	moneda.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	moneda.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	moneda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fila_oro.add_child(moneda)
	_texto_oro = _etiqueta(22, COLOR_ORO)
	_fila_oro.add_child(_texto_oro)

	# Vidas: debajo del oro, con el mismo estilo que el contador de Arcade.
	_texto_vidas = _etiqueta(20, Color(1.0, 0.9, 0.5))
	_texto_vidas.name = "VidasRestantes"
	_texto_vidas.anchor_left = 1.0
	_texto_vidas.anchor_right = 1.0
	_texto_vidas.offset_left = -300
	_texto_vidas.offset_right = -24
	_texto_vidas.offset_top = 122
	_texto_vidas.offset_bottom = 150
	_texto_vidas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_raiz.add_child(_texto_vidas)

	# Botón de poción: TouchScreenButton (como los demás botones del HUD)
	# para que funcione aunque el otro dedo esté en el joystick.
	var esquina = Control.new()
	esquina.anchor_left = 1.0
	esquina.anchor_right = 1.0
	esquina.anchor_top = 1.0
	esquina.anchor_bottom = 1.0
	esquina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(esquina)
	var fondo = Panel.new()
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.25, 0.14, 0.08, 0.85)
	estilo.border_color = Color(0.64, 0.47, 0.20)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(int(TAM_BOTON / 2.0))
	fondo.add_theme_stylebox_override("panel", estilo)
	fondo.position = Vector2(-380, -460)
	fondo.size = Vector2(TAM_BOTON, TAM_BOTON)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	esquina.add_child(fondo)
	_boton_pocion = TouchScreenButton.new()
	_boton_pocion.texture_normal = TEX_POCION
	var escala = (TAM_BOTON * 0.78) / TEX_POCION.get_width()
	_boton_pocion.scale = Vector2(escala, escala)
	_boton_pocion.position = fondo.position + Vector2(TAM_BOTON * 0.11, TAM_BOTON * 0.11)
	var forma = CircleShape2D.new()
	forma.radius = TEX_POCION.get_width() / 2.0
	_boton_pocion.shape = forma
	_boton_pocion.shape_centered = true
	_boton_pocion.pressed.connect(usar_pocion)
	esquina.add_child(_boton_pocion)
	_texto_pociones = _etiqueta(20, Color.WHITE)
	_texto_pociones.position = fondo.position + Vector2(TAM_BOTON - 30, TAM_BOTON - 30)
	esquina.add_child(_texto_pociones)
	var tecla = _etiqueta(13, Color(0.9, 0.9, 0.9))
	tecla.text = "Poción [R]"
	tecla.position = fondo.position + Vector2(10, TAM_BOTON + 2)
	esquina.add_child(tecla)


func _etiqueta(tam: int, color: Color) -> Label:
	var etiqueta = Label.new()
	etiqueta.add_theme_font_size_override("font_size", tam)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.add_theme_color_override("font_outline_color", Color.BLACK)
	etiqueta.add_theme_constant_override("outline_size", 5)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiqueta


func _refrescar() -> void:
	if _texto_oro:
		_texto_oro.text = str(oro)
	if _texto_pociones:
		_texto_pociones.text = "x%d" % pociones
	if _boton_pocion:
		_boton_pocion.modulate = Color(1, 1, 1, 1) if pociones > 0 else Color(1, 1, 1, 0.4)


func _texto_flotante(texto: String, en_mundo: Vector2, color: Color) -> void:
	var escena = get_tree().current_scene
	if not is_instance_valid(escena):
		return
	var etiqueta = _etiqueta(18, color)
	etiqueta.text = texto
	etiqueta.z_index = 50
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.custom_minimum_size = Vector2(160, 24)
	etiqueta.position = en_mundo - Vector2(80, 40)
	escena.add_child(etiqueta)
	var t = etiqueta.create_tween().set_parallel(true)
	t.tween_property(etiqueta, "position:y", etiqueta.position.y - 45, 0.9)
	t.tween_property(etiqueta, "modulate:a", 0.0, 0.9).set_delay(0.35)
	t.chain().tween_callback(etiqueta.queue_free)
