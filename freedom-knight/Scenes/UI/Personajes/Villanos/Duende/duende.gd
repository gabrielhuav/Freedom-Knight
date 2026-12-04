## ============================================================
##  duende.gd — Freedom Knight
##  Duende saqueador: enemigo pequeño, rápido y frágil que ataca
##  "pica y huye": se acerca, se prepara, embiste con su daga y
##  retrocede antes de volver a intentarlo.
##
##  Sigue la misma interfaz que el resto de villanos (señal
##  `murio`, grupo "enemigos", capa 3, `recibir_dano`, `is_dead`,
##  `is_spawning`, `salud_actual`, `vida_maxima`,
##  `desvanecer_y_morir` y sincronización host → clientes), así
##  que cualquier mapa o modo puede usarlo igual que a un soldado.
##  Sprites: SpritesDelJuego/Duende (cuadros de 128x128).
## ============================================================
class_name Duende
extends CharacterBody2D

signal murio(posicion_muerte)

enum Estado { PERSIGUE, PREPARA, EMBISTE, HUYE }

@export_group("Configuración IA")
@export var speed: float = 140.0
## Distancia desde la que se lanza a embestir.
@export var distancia_embestida: float = 135.0
@export var velocidad_embestida: float = 430.0
@export var tiempo_preparacion: float = 0.35
@export var tiempo_embestida: float = 0.2
@export var tiempo_huida: float = 0.55
@export var attack_cooldown: float = 0.5

@export_group("Combate IA")
@export var vida_maxima: int = 4
@export var poder_ataque: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite
@onready var rango_ataque: Area2D = $RangoAtaque

var salud_actual: int
var is_dead: bool = false
var is_spawning: bool = true
var is_attacking: bool = false

var _estado: Estado = Estado.PERSIGUE
var _tiempo_estado: float = 0.0
var _cooldown: float = 0.0
var _direccion_ataque: Vector2 = Vector2.RIGHT
var _ya_golpeo: bool = false
## Cada duende rodea al jugador por un lado distinto para no amontonarse.
var _angulo_flanco: float = 0.0

# Sincronización de red (para clientes)
var net_position: Vector2 = Vector2.ZERO
var net_anim: String = "idle"
var net_flip: bool = false
const INTERP_SPEED: float = 12.0

var sound_espada = preload("res://Sonidos/Efectos/espada.mp3")
var _sfx_player: AudioStreamPlayer2D


func _ready() -> void:
	_sfx_player = AudioStreamPlayer2D.new()
	_sfx_player.stream = sound_espada
	_sfx_player.pitch_scale = 1.35
	_sfx_player.volume_db = -4.0
	add_child(_sfx_player)

	add_to_group("enemigos")
	salud_actual = vida_maxima
	y_sort_enabled = true
	_angulo_flanco = randf_range(-0.9, 0.9)

	# FÍSICA: Capa 3, solo choca con mapa (Capa 1)
	set_collision_layer_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_layer_value(3, true)
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, false)
	set_collision_mask_value(3, false)

	# COMBATE: Rango detecta jugador (Capa 2)
	rango_ataque.set_collision_layer_value(1, false)
	rango_ataque.set_collision_mask_value(1, false)
	rango_ataque.set_collision_mask_value(2, true)
	rango_ataque.set_collision_mask_value(3, false)
	rango_ataque.monitoring = false

	# En modo cliente: deshabilitar IA completamente
	if _is_client_only():
		set_physics_process(false)
		net_position = global_position
		is_spawning = false
		return

	if not rango_ataque.body_entered.is_connected(_on_rango_ataque_body_entered):
		rango_ataque.body_entered.connect(_on_rango_ataque_body_entered)
	_aparecer()


func _is_client_only() -> bool:
	return NetworkManager.is_multiplayer_active() and not NetworkManager.is_server()


func _aparecer() -> void:
	is_spawning = true
	sprite.modulate.a = 0.0
	var t = create_tween()
	t.tween_property(sprite, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE)
	await t.finished
	is_spawning = false


# ─────────────────────────────────────────────────────────────
#  IA (solo host / un jugador)
# ─────────────────────────────────────────────────────────────
func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_spawning:
		_actualizar_ia(delta)
		move_and_slide()

	# Sincronizar estado a clientes (host → broadcast)
	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		_rpc_sync_enemy.rpc(global_position, str(sprite.animation), sprite.flip_h, salud_actual, is_dead)


func _actualizar_ia(delta: float) -> void:
	var jugador = PlayerRegistry.get_nearest_player_to(global_position)
	if not is_instance_valid(jugador) or jugador.get("is_dead"):
		velocity = Vector2.ZERO
		sprite.play("idle")
		return

	_tiempo_estado += delta
	_cooldown = max(0.0, _cooldown - delta)
	var hacia_jugador = global_position.direction_to(jugador.global_position)
	var distancia = global_position.distance_to(jugador.global_position)

	match _estado:
		Estado.PERSIGUE:
			if distancia <= distancia_embestida and _cooldown <= 0.0:
				_cambiar(Estado.PREPARA)
				velocity = Vector2.ZERO
				_mirar(hacia_jugador)
				sprite.play("carga")
			else:
				# Se acerca en curva, por su flanco, para rodear al jugador.
				var giro = _angulo_flanco * clamp(distancia / 400.0, 0.0, 1.0)
				var direccion = hacia_jugador.rotated(giro)
				velocity = direccion * speed
				_mirar(direccion)
				sprite.play("move")
		Estado.PREPARA:
			velocity = Vector2.ZERO
			_mirar(hacia_jugador)
			if _tiempo_estado >= tiempo_preparacion:
				_embestir(hacia_jugador)
		Estado.EMBISTE:
			velocity = _direccion_ataque * velocidad_embestida
			if _tiempo_estado >= tiempo_embestida:
				_terminar_embestida()
		Estado.HUYE:
			var huida = -hacia_jugador.rotated(_angulo_flanco)
			velocity = huida * speed * 0.9
			_mirar(hacia_jugador)
			sprite.play("move")
			if _tiempo_estado >= tiempo_huida:
				_cambiar(Estado.PERSIGUE)


func _cambiar(nuevo: Estado) -> void:
	_estado = nuevo
	_tiempo_estado = 0.0


func _mirar(direccion: Vector2) -> void:
	if absf(direccion.x) > 0.05:
		var izquierda = direccion.x < 0
		sprite.flip_h = izquierda
		rango_ataque.scale.x = -1 if izquierda else 1


func _embestir(direccion: Vector2) -> void:
	_cambiar(Estado.EMBISTE)
	is_attacking = true
	_direccion_ataque = direccion
	_ya_golpeo = false
	sprite.play("golpe")
	if _sfx_player:
		_sfx_player.play()
	rango_ataque.monitoring = true


func _terminar_embestida() -> void:
	rango_ataque.set_deferred("monitoring", false)
	is_attacking = false
	_cooldown = attack_cooldown
	_angulo_flanco = randf_range(-0.9, 0.9)
	_cambiar(Estado.HUYE)


func _on_rango_ataque_body_entered(body: Node2D) -> void:
	if is_dead or is_spawning or _ya_golpeo:
		return
	if body.is_in_group("jugador") and body.has_method("recibir_dano"):
		_ya_golpeo = true
		body.recibir_dano(poder_ataque)


# ─────────────────────────────────────────────────────────────
#  DAÑO Y MUERTE
# ─────────────────────────────────────────────────────────────
func recibir_dano(cantidad: int) -> void:
	if is_dead or is_spawning:
		return
	if _is_client_only(): return  # Solo host aplica daño
	salud_actual -= cantidad
	_efecto_dano()
	if salud_actual <= 0:
		_morir()
	elif _estado == Estado.PREPARA:
		# Un golpe a tiempo interrumpe la embestida y lo hace huir.
		_terminar_embestida()


func _efecto_dano() -> void:
	var t = create_tween()
	sprite.modulate = Color.RED
	t.tween_property(sprite, "modulate", Color.WHITE, 0.2)


func _morir() -> void:
	if is_dead:
		return
	is_dead = true
	murio.emit(global_position)
	velocity = Vector2.ZERO
	set_collision_layer_value(3, false)
	set_collision_mask_value(1, false)
	rango_ataque.set_deferred("monitoring", false)
	sprite.play("death")

	# Enviar RPC explícito de muerte a los clientes antes de liberar el nodo
	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		_rpc_sync_enemy.rpc(global_position, "death", sprite.flip_h, 0, true)

	await sprite.animation_finished
	queue_free()


func desvanecer_y_morir() -> void:
	if is_dead:
		return
	is_dead = true
	var t = create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(queue_free)


# ─────────────────────────────────────────────────────────────
#  RED (clientes)
# ─────────────────────────────────────────────────────────────
func _process(delta: float) -> void:
	if not _is_client_only() or is_dead:
		return
	global_position = global_position.lerp(net_position, INTERP_SPEED * delta)
	if sprite.animation != net_anim:
		sprite.play(net_anim)
	sprite.flip_h = net_flip


@rpc("authority", "unreliable_ordered")
func _rpc_sync_enemy(pos: Vector2, anim: String, flip: bool, salud: int, dead: bool) -> void:
	if NetworkManager.is_server(): return
	net_position = pos
	net_anim = anim
	net_flip = flip
	if salud < salud_actual:
		_efecto_dano()
	salud_actual = salud
	if dead and not is_dead:
		_morir_client()
	is_dead = dead


func _morir_client() -> void:
	is_dead = true
	set_collision_layer_value(3, false)
	set_collision_mask_value(1, false)
	rango_ataque.set_deferred("monitoring", false)
	sprite.play("death")
