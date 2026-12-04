extends CharacterBody2D

signal murio(posicion_muerte)

const TEX_ATTACK2 := preload("res://SpritesDelJuego/CaballeroMaloSprites/Warrior_Attack2.png")
const TEX_GUARD := preload("res://SpritesDelJuego/CaballeroMaloSprites/Warrior_Guard.png")

@export_group("Configuración IA")
@export var speed: float = 85.0
@export var stop_distance: float = 70.0
@export var attack_cooldown: float = 0.8

@export_group("Combate IA")
@export var vida_maxima: int = 10
@export var poder_ataque: int = 1
var salud_actual: int

@onready var sprite: AnimatedSprite2D = $AnimatedSprite
@onready var rango_ataque: Area2D = $RangoAtaque

var player: CharacterBody2D = null
var is_attacking: bool = false
var is_blocking: bool = false
var is_dead: bool = false
var is_spawning: bool = true
var attack_timer: float = 0.0

var _es_veterano: bool = false
var _guard_cooldown: float = 0.0
var _impulso_ataque: Vector2 = Vector2.ZERO
var _flanco: float = 1.0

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
	salud_actual = vida_maxima
	y_sort_enabled = true
	_es_veterano = SaveManager.es_combate_veterano()
	_flanco = -1.0 if randf() < 0.5 else 1.0

	if sprite and sprite.sprite_frames:
		var cuadros := sprite.sprite_frames.duplicate() as SpriteFrames
		cuadros.set_animation_loop("attack", false)
		cuadros.set_animation_loop("death", false)
		if _es_veterano:
			_registrar_animaciones_veterano(cuadros)
		sprite.sprite_frames = cuadros

	if _es_veterano:
		attack_cooldown = 0.52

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

	# En modo cliente: deshabilitar IA completamente
	if _is_client_only():
		set_physics_process(false)
		rango_ataque.set_deferred("monitoring", false)
		net_position = global_position
		return

	# Solo host/solitario
	if not rango_ataque.body_entered.is_connected(_on_rango_ataque_body_entered):
		rango_ataque.body_entered.connect(_on_rango_ataque_body_entered)
	rango_ataque.monitoring = false

	player = _obtener_jugador_mas_cercano()
	if player:
		_actualizar_orientacion(global_position.direction_to(player.global_position))

	_ejecutar_spawn_magico()

func _registrar_animaciones_veterano(cuadros: SpriteFrames) -> void:
	if TEX_ATTACK2 and not cuadros.has_animation("attack2"):
		cuadros.add_animation("attack2")
		cuadros.set_animation_loop("attack2", false)
		cuadros.set_animation_speed("attack2", 16.0)
		for col in range(4):
			var recorte := AtlasTexture.new()
			recorte.atlas = TEX_ATTACK2
			recorte.region = Rect2(col * 192, 0, 192, 192)
			cuadros.add_frame("attack2", recorte)
	if TEX_GUARD and not cuadros.has_animation("guard"):
		cuadros.add_animation("guard")
		cuadros.set_animation_loop("guard", true)
		cuadros.set_animation_speed("guard", 14.0)
		for col in range(6):
			var recorte := AtlasTexture.new()
			recorte.atlas = TEX_GUARD
			recorte.region = Rect2(col * 192, 0, 192, 192)
			cuadros.add_frame("guard", recorte)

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
		if _guard_cooldown > 0:
			_guard_cooldown -= delta

		var distance = global_position.distance_to(player.global_position)
		var direction = global_position.direction_to(player.global_position)

		if is_blocking:
			velocity = Vector2.ZERO
		elif is_attacking:
			velocity = _impulso_ataque
			_impulso_ataque = _impulso_ataque.move_toward(Vector2.ZERO, 650.0 * delta)
		elif _es_veterano and _guard_cooldown <= 0.0 and distance >= 62.0 and distance <= 175.0 and player.get("is_attacking") == true:
			_activar_guardia_contraataque(direction)
		elif distance > stop_distance:
			if _es_veterano:
				var factor_flanco := clampf((distance - stop_distance) / 180.0, 0.0, 0.36)
				var dir_flanco := (direction + direction.orthogonal() * _flanco * factor_flanco).normalized()
				velocity = dir_flanco * (speed * 1.18)
			else:
				velocity = direction * speed
			_update_visuals(direction, "move")
		else:
			velocity = Vector2.ZERO
			if attack_timer <= 0:
				_atacar()
			else:
				_update_visuals(direction, "idle")

		move_and_slide()

	# Sincronizar estado a clientes (host → broadcast)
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
	if is_attacking or is_blocking: return
	sprite.play(anim)
	_actualizar_orientacion(dir)

func _activar_guardia_contraataque(dir: Vector2) -> void:
	if is_attacking or is_blocking or is_dead:
		return
	is_blocking = true
	_guard_cooldown = 2.6
	velocity = Vector2.ZERO
	_actualizar_orientacion(dir)
	if sprite.sprite_frames and sprite.sprite_frames.has_animation("guard"):
		sprite.play("guard")
	sprite.modulate = Color(0.82, 0.92, 1.18)

	await get_tree().create_timer(0.36).timeout
	if is_dead or not is_inside_tree():
		return
	sprite.modulate = Color.WHITE
	is_blocking = false
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= 185.0:
		_atacar(true)

func _aplicar_golpe_en_rango() -> void:
	if is_dead or is_spawning:
		return
	for body in rango_ataque.get_overlapping_bodies():
		if is_instance_valid(body) and body.is_in_group("jugador") and body.has_method("recibir_dano"):
			body.recibir_dano(poder_ataque)

func _atacar(es_contraataque: bool = false) -> void:
	if is_attacking or is_dead: return
	is_attacking = true

	var dir_inicial := Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	if is_instance_valid(player):
		dir_inicial = global_position.direction_to(player.global_position)
		_actualizar_orientacion(dir_inicial)

	if _es_veterano:
		_impulso_ataque = dir_inicial * (230.0 if es_contraataque else 115.0)

	sprite.play("attack")
	_play_sword_sound()

	await get_tree().create_timer(0.18).timeout
	if is_dead or not is_inside_tree():
		return
	rango_ataque.monitoring = true
	_aplicar_golpe_en_rango()

	await sprite.animation_finished
	if is_dead or not is_inside_tree():
		return
	rango_ataque.monitoring = false

	# En modo difícil, encadena un segundo tajo con estocada si el jugador sigue cerca
	if _es_veterano and is_instance_valid(player) and not player.get("is_dead") and global_position.distance_to(player.global_position) <= 145.0:
		var dir_combo := global_position.direction_to(player.global_position)
		_actualizar_orientacion(dir_combo)
		_impulso_ataque = dir_combo * 215.0
		var anim_combo := "attack2" if sprite.sprite_frames and sprite.sprite_frames.has_animation("attack2") else "attack"
		sprite.play(anim_combo)
		_play_sword_sound()

		await get_tree().create_timer(0.14).timeout
		if is_dead or not is_inside_tree():
			return
		rango_ataque.monitoring = true
		_aplicar_golpe_en_rango()

		await sprite.animation_finished
		if is_dead or not is_inside_tree():
			return
		rango_ataque.monitoring = false

	_impulso_ataque = Vector2.ZERO
	is_attacking = false
	attack_timer = attack_cooldown

func recibir_dano(cantidad: int) -> void:
	if is_dead or is_spawning: return
	if _is_client_only(): return  # Solo host aplica daño

	var dano_final := cantidad
	if is_blocking:
		dano_final = maxi(1, int(ceil(float(cantidad) * 0.4)))
		var flash_escudo := create_tween()
		sprite.modulate = Color(0.55, 0.82, 1.35)
		flash_escudo.tween_property(sprite, "modulate", Color(0.82, 0.92, 1.18), 0.16)
	else:
		_efecto_dano()

	salud_actual -= dano_final

	if salud_actual <= 0:
		_morir()

func _morir() -> void:
	if is_dead: return
	is_dead = true
	is_blocking = false
	_impulso_ataque = Vector2.ZERO
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null

	murio.emit(global_position)

	set_collision_layer_value(2, false)
	set_collision_mask_value(1, false)
	rango_ataque.set_deferred("monitoring", false)
	velocity = Vector2.ZERO

	if sprite:
		sprite.modulate = Color.WHITE
		sprite.play("death")

	# Enviar RPC explícito de muerte a los clientes antes de liberar el nodo
	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		_rpc_sync_enemy.rpc(global_position, "death", false, 0, true)

	# Esperar a que termine la animación de muerte
	if sprite:
		await sprite.animation_finished
	else:
		await get_tree().create_timer(0.5).timeout

	queue_free()

func _efecto_dano() -> void:
	var flash_tween = create_tween()
	sprite.modulate = Color.RED
	flash_tween.tween_property(sprite, "modulate", Color.WHITE, 0.2)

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
