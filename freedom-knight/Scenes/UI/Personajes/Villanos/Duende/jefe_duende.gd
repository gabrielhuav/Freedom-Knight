## ============================================================
##  jefe_duende.gd — Freedom Knight
##  Grukk, cabecilla de los duendes saqueadores. Mini jefe:
##  más grande y resistente, avisa sus embestidas (brilla en
##  rojo antes de lanzarse) y, al perder vida, llama a su banda.
## ============================================================
class_name JefeDuende
extends Duende

## Se emite por cada duende que el jefe llama, para que el mapa lo cuente.
signal invoco(duende: Node2D)

const ESC_DUENDE: String = "res://Scenes/UI/Personajes/Villanos/Duende/duende.tscn"

## Fracciones de vida en las que llama refuerzos.
@export var umbrales_invocacion: Array[float] = [0.66, 0.33]
@export var duendes_por_invocacion: int = 3
## Si es verdadero, al quedarse sin vida se rinde en vez de morir
## (se queda en el sitio para hablar y luego `huir()`).
@export var se_rinde: bool = false

var _umbrales_pendientes: Array[float] = []
var _invocando: bool = false
var _escena_duende: PackedScene
var _escala_base: Vector2 = Vector2.ONE


func _init() -> void:
	speed = 115.0
	vida_maxima = 30
	poder_ataque = 2
	distancia_embestida = 230.0
	velocidad_embestida = 560.0
	tiempo_preparacion = 0.65
	tiempo_embestida = 0.32
	tiempo_huida = 0.7
	attack_cooldown = 0.9


func _ready() -> void:
	super._ready()
	_umbrales_pendientes = umbrales_invocacion.duplicate()
	_escena_duende = load(ESC_DUENDE)
	_escala_base = sprite.scale


func _physics_process(delta: float) -> void:
	if _invocando:
		return
	var preparando_antes = _estado == Estado.PREPARA
	super._physics_process(delta)
	# Aviso visual: brilla en rojo mientras prepara la embestida.
	if _estado == Estado.PREPARA and not preparando_antes:
		var t = create_tween()
		t.tween_property(sprite, "self_modulate", Color(1.6, 0.5, 0.5), tiempo_preparacion * 0.8)
	elif _estado != Estado.PREPARA and preparando_antes:
		sprite.self_modulate = Color.WHITE


func recibir_dano(cantidad: int) -> void:
	if is_dead or is_spawning:
		return
	if _is_client_only(): return  # Solo host aplica daño
	salud_actual -= cantidad
	_efecto_dano()
	if salud_actual <= 0:
		_morir()
		return
	# A diferencia de los duendes, un golpe no interrumpe su embestida.
	var fraccion = float(salud_actual) / float(vida_maxima)
	if not _umbrales_pendientes.is_empty() and fraccion <= _umbrales_pendientes[0]:
		_umbrales_pendientes.pop_front()
		_invocar()


func _invocar() -> void:
	if _invocando:
		return
	_invocando = true
	velocity = Vector2.ZERO
	rango_ataque.set_deferred("monitoring", false)
	is_attacking = false
	sprite.self_modulate = Color.WHITE
	sprite.play("carga")
	# Grito: se infla un momento antes de llamar a su banda.
	var t = create_tween()
	t.tween_property(sprite, "scale", _escala_base * 1.18, 0.25)
	t.tween_property(sprite, "scale", _escala_base, 0.25)
	await t.finished
	if is_dead:
		return
	for i in duendes_por_invocacion:
		var angulo = TAU * float(i) / float(duendes_por_invocacion) + randf() * 0.5
		var duende: Node2D = _escena_duende.instantiate()
		duende.z_index = z_index
		get_parent().add_child(duende)
		duende.global_position = global_position + Vector2.from_angle(angulo) * 110.0
		invoco.emit(duende)
	_cambiar(Estado.HUYE)
	_invocando = false


func _morir() -> void:
	if is_dead:
		return
	if not se_rinde:
		if PlayerRegistry.has_method("crear_explosion"):
			PlayerRegistry.crear_explosion(global_position, 1.5)
		super._morir()
		return
	# Rendición: cuenta como derrotado, pero se queda de rodillas.
	is_dead = true
	_invocando = false
	velocity = Vector2.ZERO
	collision_layer = 0
	collision_mask = 0
	rango_ataque.set_deferred("monitoring", false)
	sprite.self_modulate = Color(0.75, 0.75, 0.75)
	sprite.play("death")
	sprite.pause()
	sprite.frame = 0
	murio.emit(global_position)


## Tras rendirse, escapa corriendo y desaparece.
func huir(hacia: Vector2) -> void:
	sprite.self_modulate = Color.WHITE
	sprite.flip_h = hacia.x < global_position.x
	sprite.play("move")
	var t = create_tween()
	t.tween_property(self, "global_position", hacia, 1.6)
	t.parallel().tween_property(self, "modulate:a", 0.0, 1.6).set_delay(0.6)
	t.tween_callback(queue_free)
