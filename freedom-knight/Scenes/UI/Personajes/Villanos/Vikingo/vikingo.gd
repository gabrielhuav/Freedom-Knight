## ============================================================
##  vikingo.gd  — Freedom Knight
##  Enemigo tipo Vikingo. En modo Difícil realiza saltos de hacha
##  para recortar distancia y entra en furia berserker a media vida.
## ============================================================
extends CharacterBody2D

signal murio(posicion_muerte)

@export_group("Configuración IA")
@export var speed: float = 115.0
@export var stop_distance: float = 72.0
@export var attack_cooldown: float = 0.65

@export_group("Combate IA")
@export var vida_maxima: int = 22
@export var poder_ataque: int = 1
var salud_actual: int

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var rango_ataque: Area2D      = $RangoAtaque

var player: CharacterBody2D = null
var is_attacking: bool = false
var is_leaping: bool = false
var is_dead: bool = false
var is_spawning: bool = true
var attack_timer: float = 0.0

var _es_veterano: bool = false
var _en_furia: bool = false
var _leap_cooldown: float = 1.2
var _leap_velocity: Vector2 = Vector2.ZERO
var _base_scale: Vector2 = Vector2(1.4, 1.4)
var _color_base: Color = Color.WHITE

# Sincronización de red (para clientes)
var net_position : Vector2 = Vector2.ZERO
var net_anim     : String  = "idle"
var net_flip     : bool    = false
const INTERP_SPEED : float = 12.0

var sound_espada = preload("res://Sonidos/Efectos/espada.mp3")
var _sfx_player: AudioStreamPlayer2D

func _play_sword_sound() -> void:
	if _sfx_player:
		_sfx_player.play()

func _ready() -> void:
	_sfx_player = AudioStreamPlayer2D.new()
	_sfx_player.stream = sound_espada
	add_child(_sfx_player)

	add_to_group("enemigos")
	add_to_group("vikingos")
	salud_actual = vida_maxima
	y_sort_enabled = true
	_es_veterano = SaveManager.es_combate_veterano()

	if sprite:
		_base_scale = sprite.scale
		sprite.sprite_frames.set_animation_loop("attack", false)
		sprite.sprite_frames.set_animation_loop("death", false)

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

	if _is_client_only():
		set_physics_process(false)
		rango_ataque.set_deferred("monitoring", false)
		net_position = global_position
		return

	if not rango_ataque.body_entered.is_connected(_on_rango_ataque_body_entered):
		rango_ataque.body_entered.connect(_on_rango_ataque_body_entered)
	rango_ataque.monitoring = false

	player = _obtener_jugador_mas_cercano()
	if player:
		_actualizar_orientacion(global_position.direction_to(player.global_position))

	_ejecutar_spawn_magico()

func _is_client_only() -> bool:
	return NetworkManager.is_multiplayer_active() and not NetworkManager.is_server()

func _exit_tree() -> void:
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null

func _ejecutar_spawn_magico() -> void:
	is_spawning = true
	if sprite:
		sprite.play("death")
		var duracion = sprite.sprite_frames.get_frame_count("death") / sprite.sprite_frames.get_animation_speed("death")
		await get_tree().create_timer(duracion * 0.5).timeout
		if is_dead or not is_inside_tree():
			return
		sprite.play("idle")
		sprite.modulate.a = 0.0
		var tween = create_tween()
		tween.tween_property(sprite, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE)
		await tween.finished

	is_spawning = false

func _physics_process(delta: float) -> void:
	if is_dead: return

	if not is_spawning:
		player = _obtener_jugador_mas_cercano()
		if not is_instance_valid(player): return

		if attack_timer > 0:
			attack_timer -= delta
		if _leap_cooldown > 0:
			_leap_cooldown -= delta

		var distance  = global_position.distance_to(player.global_position)
		var direction = global_position.direction_to(player.global_position)

		if is_leaping:
			velocity = _leap_velocity
		elif is_attacking:
			velocity = Vector2.ZERO
		elif _es_veterano and _leap_cooldown <= 0.0 and distance >= 125.0 and distance <= 255.0:
			_ejecutar_salto_hacha(direction)
		elif distance > stop_distance:
			velocity = direction * speed
			_update_visuals(direction, "move")
		else:
			velocity = Vector2.ZERO
			if attack_timer <= 0:
				_atacar()
			else:
				_update_visuals(direction, "idle")

		move_and_slide()

	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		var anim : String = "idle"
		var flip : bool   = false
		if is_instance_valid(sprite):
			anim = str(sprite.animation)
			flip = sprite.flip_h
		_rpc_sync_enemy.rpc(global_position, anim, flip, salud_actual, is_dead)

func _actualizar_orientacion(dir: Vector2) -> void:
	if dir.x != 0:
		sprite.flip_h = dir.x < 0
		rango_ataque.scale.x = -1 if dir.x < 0 else 1

func _update_visuals(dir: Vector2, anim: String) -> void:
	if is_attacking or is_leaping: return
	sprite.play(anim)
	_actualizar_orientacion(dir)

func _aplicar_golpe_en_rango(dano_extra: int = 0) -> void:
	if is_dead or is_spawning:
		return
	for body in rango_ataque.get_overlapping_bodies():
		if is_instance_valid(body) and body.is_in_group("jugador") and body.has_method("recibir_dano"):
			body.recibir_dano(poder_ataque + dano_extra)

func _ejecutar_salto_hacha(dir: Vector2) -> void:
	if is_attacking or is_leaping or is_dead:
		return
	is_leaping = true
	_leap_cooldown = 2.4 if _en_furia else 3.1
	_leap_velocity = Vector2.ZERO
	_actualizar_orientacion(dir)

	# Gesto físico de impulso (agacharse sin trazar ruta en el suelo)
	if is_instance_valid(sprite):
		sprite.play("idle")
		sprite.scale = Vector2(_base_scale.x * 1.15, _base_scale.y * 0.84)
		sprite.modulate = Color(1.38, 0.72, 0.32)

	await get_tree().create_timer(0.22).timeout
	if is_dead or not is_inside_tree():
		return

	var dir_salto := dir
	if is_instance_valid(player):
		dir_salto = global_position.direction_to(player.global_position)
		_actualizar_orientacion(dir_salto)

	if is_instance_valid(sprite):
		var escala_actual := _base_scale * (1.08 if _en_furia else 1.0)
		sprite.scale = escala_actual
		sprite.modulate = _color_base
		sprite.play("attack")
	_play_sword_sound()
	_leap_velocity = dir_salto * (445.0 if _en_furia else 405.0)

	await get_tree().create_timer(0.26).timeout
	if is_dead or not is_inside_tree():
		return

	_leap_velocity = Vector2.ZERO
	rango_ataque.monitoring = true
	_aplicar_golpe_en_rango(1 if _en_furia else 0)

	await get_tree().create_timer(0.14).timeout
	if is_dead or not is_inside_tree():
		return

	rango_ataque.monitoring = false
	is_leaping = false
	attack_timer = attack_cooldown * 0.75

func _atacar() -> void:
	if is_attacking or is_leaping or is_dead: return
	is_attacking = true
	sprite.play("attack")
	_play_sword_sound()

	await get_tree().create_timer(0.15).timeout
	if is_dead or not is_inside_tree():
		return
	rango_ataque.monitoring = true
	_aplicar_golpe_en_rango()

	await sprite.animation_finished
	if is_dead or not is_inside_tree():
		return

	rango_ataque.monitoring = false
	is_attacking = false
	attack_timer = attack_cooldown

func _activar_furia_berserker() -> void:
	if _en_furia:
		return
	_en_furia = true
	speed *= 1.32
	attack_cooldown = 0.42
	_color_base = Color(1.22, 0.72, 0.58)
	if is_instance_valid(sprite):
		var t := create_tween()
		t.tween_property(sprite, "scale", _base_scale * 1.08, 0.18)
		sprite.modulate = _color_base

func recibir_dano(cantidad: int) -> void:
	if is_dead or is_spawning: return
	if _is_client_only(): return

	salud_actual -= cantidad
	if _es_veterano and not _en_furia and salud_actual > 0 and salud_actual <= int(vida_maxima * 0.55):
		_activar_furia_berserker()
	_efecto_dano()

	if salud_actual <= 0:
		_morir()

func _morir() -> void:
	if is_dead: return
	is_dead = true
	is_leaping = false
	_leap_velocity = Vector2.ZERO
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null

	murio.emit(global_position)

	set_collision_layer_value(2, false)
	set_collision_mask_value(1, false)
	rango_ataque.set_deferred("monitoring", false)
	velocity = Vector2.ZERO

	if sprite:
		sprite.scale = _base_scale
		sprite.modulate = Color.WHITE
		sprite.play("death")

	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		_rpc_sync_enemy.rpc(global_position, "death", false, 0, true)

	if sprite:
		await sprite.animation_finished
	else:
		await get_tree().create_timer(0.5).timeout

	queue_free()

func _efecto_dano() -> void:
	var flash_tween = create_tween()
	sprite.modulate = Color(1.0, 0.5, 0.1)
	flash_tween.tween_property(sprite, "modulate", _color_base, 0.2)

func _on_rango_ataque_body_entered(body: Node2D) -> void:
	if is_dead or is_spawning: return
	if body.is_in_group("jugador"):
		if body.has_method("recibir_dano"):
			body.recibir_dano(poder_ataque)

func _obtener_jugador_mas_cercano() -> Node:
	return PlayerRegistry.get_nearest_player_to(global_position)

func desvanecer_y_morir() -> void:
	if is_dead: return
	is_dead = true
	var t = create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(queue_free)

func _process(delta: float) -> void:
	if _is_client_only():
		if is_dead: return
		global_position = global_position.lerp(net_position, INTERP_SPEED * delta)
		if sprite:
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
	set_collision_layer_value(2, false)
	set_collision_mask_value(1, false)
	rango_ataque.set_deferred("monitoring", false)
	if sprite:
		sprite.play("death")
