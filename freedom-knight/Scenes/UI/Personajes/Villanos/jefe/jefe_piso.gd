extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D

var player: CharacterBody2D = null

# Sincronización de red (para clientes)
var net_position : Vector2 = Vector2.ZERO
var net_anim     : String  = "correr"
var net_flip     : bool    = false
const INTERP_SPEED : float = 12.0

var speed: float = 65.0
var vida_maxima: float = 120.0
var salud_actual: float = 120.0
var poder_ataque: int = 5

var esta_atacando: bool = false
var is_dead: bool = false

var attack_cooldown: float = 1.5
var attack_timer: float = 0.0

var _es_veterano: bool = false
var _furia_lord: bool = false
var _embate_timer: float = 2.0
var _impulso_jefe: Vector2 = Vector2.ZERO
var _color_reposo: Color = Color.WHITE
var _escala_base_sprite: Vector2 = Vector2.ONE

var barra_vida: ProgressBar = null

signal murio(posicion)

func _usar_ia_lord_veterano() -> bool:
	return _es_veterano

func _ready() -> void:
	add_to_group("jefe")
	add_to_group("enemigos")
	_es_veterano = SaveManager.es_combate_veterano()

	_escalar_stats_jefe()

	set_collision_layer_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_layer_value(3, true)
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, false)
	set_collision_mask_value(3, false)

	_configurar_animaciones()
	if is_instance_valid(animated_sprite):
		_escala_base_sprite = animated_sprite.scale

	if not _is_client_only() and _usar_ia_lord_veterano():
		speed *= 1.20
		attack_cooldown = 1.12

	_crear_barra_vida()

func _escalar_stats_jefe() -> void:
	var player_dmg = 2
	var player_lvl = 1
	var num_jugadores = 1

	var jugadores = PlayerRegistry.get_all_players()
	if jugadores.size() > 0:
		num_jugadores = jugadores.size()
		for p in jugadores:
			if is_instance_valid(p):
				if p.get("nivel") > player_lvl:
					player_lvl = p.get("nivel")
				if p.get("poder_ataque") > player_dmg:
					player_dmg = p.get("poder_ataque")
	else:
		var local_player = PlayerRegistry.get_local_player()
		if is_instance_valid(local_player):
			player_lvl = local_player.get("nivel")
			player_dmg = local_player.get("poder_ataque")

	var mult_jugadores = 0.6 + 0.4 * num_jugadores
	vida_maxima = clampf(player_dmg * 35.0 * mult_jugadores, 70.0, 1000.0)
	salud_actual = vida_maxima

	var defensa_estimada = floor(player_lvl / 3.0)
	poder_ataque = clampi(int(defensa_estimada + 3), 4, 25)

	print("[JEFE ESCALADO] Jugadores: %d | DMG Caballero: %d | LVL Caballero: %d | Vida: %d | Poder Ataque: %d" % [num_jugadores, player_dmg, player_lvl, vida_maxima, poder_ataque])

	if _is_client_only():
		set_physics_process(false)
		net_position = global_position
		return

	player = _obtener_jugador_mas_cercano()

func _configurar_animaciones() -> void:
	var boss_neutro = get_node_or_null("BossNeutro")
	if boss_neutro:
		boss_neutro.visible = false

	animated_sprite.position = Vector2(3, -8)

	var sf = SpriteFrames.new()
	if not sf.has_animation("default"):
		sf.add_animation("default")
	if not sf.has_animation("correr"):
		sf.add_animation("correr")
	if not sf.has_animation("atacar"):
		sf.add_animation("atacar")

	var tex_neutro = load("res://Scenes/UI/Personajes/Villanos/jefe/boss-neutro.png")
	var tex_correr1 = load("res://Scenes/UI/Personajes/Villanos/jefe/correr-1.png")
	var tex_correr2 = load("res://Scenes/UI/Personajes/Villanos/jefe/correr-2.png")
	var tex_correr3 = load("res://Scenes/UI/Personajes/Villanos/jefe/correr-3.png")
	var tex_correr4 = load("res://Scenes/UI/Personajes/Villanos/jefe/correr-4.png")

	var tex_ataque1 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-1.png")
	var tex_ataque2 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-2.png")
	var tex_ataque3 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-3.png")
	var tex_ataque4 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-4.png")
	var tex_ataque5 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-5.png")
	var tex_ataque6 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-6.png")
	var tex_ataque7 = load("res://Scenes/UI/Personajes/Villanos/jefe/ataque-7.png")

	if tex_neutro: sf.add_frame("default", tex_neutro)
	if tex_correr1: sf.add_frame("correr", tex_correr1)
	if tex_correr2: sf.add_frame("correr", tex_correr2)
	if tex_correr3: sf.add_frame("correr", tex_correr3)
	if tex_correr4: sf.add_frame("correr", tex_correr4)

	if tex_ataque1: sf.add_frame("atacar", tex_ataque1)
	if tex_ataque2: sf.add_frame("atacar", tex_ataque2)
	if tex_ataque3: sf.add_frame("atacar", tex_ataque3)
	if tex_ataque4: sf.add_frame("atacar", tex_ataque4)
	if tex_ataque5: sf.add_frame("atacar", tex_ataque5)
	if tex_ataque6: sf.add_frame("atacar", tex_ataque6)
	if tex_ataque7: sf.add_frame("atacar", tex_ataque7)

	sf.set_animation_speed("correr", 6.0)
	sf.set_animation_loop("correr", true)

	sf.set_animation_speed("atacar", 12.0 if _usar_ia_lord_veterano() else 10.0)
	sf.set_animation_loop("atacar", false)

	animated_sprite.sprite_frames = sf

	if sf.has_animation("correr"):
		animated_sprite.play("correr")

func _crear_barra_vida() -> void:
	barra_vida = ProgressBar.new()
	barra_vida.max_value = vida_maxima
	barra_vida.value = salud_actual
	barra_vida.show_percentage = false

	var style_bg = StyleBoxFlat.new()
	style_bg.bg_color = Color(0.2, 0.05, 0.05, 0.7)
	style_bg.set_border_width_all(1)
	style_bg.border_color = Color.BLACK

	var style_fg = StyleBoxFlat.new()
	style_fg.bg_color = Color(0.8, 0.1, 0.1)
	style_fg.set_border_width_all(1)
	style_fg.border_color = Color.BLACK

	barra_vida.add_theme_stylebox_override("background", style_bg)
	barra_vida.add_theme_stylebox_override("fill", style_fg)

	barra_vida.position = Vector2(-75, -280)
	barra_vida.custom_minimum_size = Vector2(150, 10)
	add_child(barra_vida)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	player = _obtener_jugador_mas_cercano()
	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("default") and animated_sprite.animation != "default":
			animated_sprite.play("default")
		return

	if attack_timer > 0:
		attack_timer -= delta
	if _embate_timer > 0:
		_embate_timer -= delta

	var direccion = (player.global_position - global_position).normalized()
	var distancia = global_position.distance_to(player.global_position)
	var stop_distance = 150.0

	if esta_atacando:
		velocity = _impulso_jefe
		_impulso_jefe = _impulso_jefe.move_toward(Vector2.ZERO, 540.0 * delta)
	elif _usar_ia_lord_veterano() and _embate_timer <= 0.0 and distancia >= 165.0 and distancia <= 350.0:
		_ejecutar_embate_oscuro(direccion)
	elif distancia > stop_distance:
		velocity = direccion * speed
		if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("correr") and animated_sprite.animation != "correr":
			animated_sprite.play("correr")
	else:
		velocity = Vector2.ZERO
		if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("default") and animated_sprite.animation != "default":
			animated_sprite.play("default")
		if attack_timer <= 0:
			_atacar_jugador()

	move_and_slide()

	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		var anim = animated_sprite.animation if animated_sprite else "default"
		var flip = animated_sprite.flip_h if animated_sprite else false
		_rpc_sync_enemy.rpc(global_position, anim, flip, salud_actual, is_dead, vida_maxima)

	if direccion.x < 0:
		animated_sprite.flip_h = true
	elif direccion.x > 0:
		animated_sprite.flip_h = false

func _obtener_jugador_mas_cercano() -> CharacterBody2D:
	return PlayerRegistry.get_nearest_player_to(global_position) as CharacterBody2D

func _ejecutar_embate_oscuro(dir_inicial: Vector2) -> void:
	if esta_atacando or is_dead:
		return
	esta_atacando = true
	_embate_timer = 2.6 if _furia_lord else 3.6
	_impulso_jefe = Vector2.ZERO

	# Gesto corporal de carga pesada (sin líneas en el suelo)
	modulate = Color(1.35, 0.45, 0.45)
	if is_instance_valid(animated_sprite):
		animated_sprite.play("default")
		animated_sprite.scale = Vector2(_escala_base_sprite.x * 1.12, _escala_base_sprite.y * 0.88)

	await get_tree().create_timer(0.26).timeout
	if is_dead or not is_inside_tree():
		return

	modulate = _color_reposo
	if is_instance_valid(animated_sprite):
		animated_sprite.scale = _escala_base_sprite

	var dir_embate := dir_inicial
	if is_instance_valid(player):
		dir_embate = (player.global_position - global_position).normalized()
	_impulso_jefe = dir_embate * (410.0 if _furia_lord else 365.0)

	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("atacar"):
		animated_sprite.play("atacar")
		await animated_sprite.animation_finished
	else:
		await get_tree().create_timer(0.45).timeout

	if is_dead or not is_inside_tree():
		return

	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= 210.0:
		if player.has_method("recibir_dano"):
			player.recibir_dano(poder_ataque)

	_impulso_jefe = Vector2.ZERO
	esta_atacando = false
	attack_timer = attack_cooldown * 0.85

func _atacar_jugador() -> void:
	if not is_instance_valid(player) or player.get("is_dead") == true:
		return

	esta_atacando = true
	var dir_tajo := (player.global_position - global_position).normalized()
	if _usar_ia_lord_veterano():
		_impulso_jefe = dir_tajo * (225.0 if _furia_lord else 185.0)

	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation("atacar"):
		animated_sprite.play("atacar")
		await animated_sprite.animation_finished
	else:
		var original_pos = position
		var target_pos = position + dir_tajo * 40.0
		var tween = create_tween()
		tween.tween_property(self, "position", target_pos, 0.12)
		tween.tween_property(self, "position", original_pos, 0.12)
		await tween.finished

	if is_dead or not is_inside_tree():
		return

	var alcance_tajo := 205.0 if _usar_ia_lord_veterano() else 180.0
	if is_instance_valid(player) and global_position.distance_to(player.global_position) <= alcance_tajo:
		if player.has_method("recibir_dano"):
			player.recibir_dano(poder_ataque)

	_impulso_jefe = Vector2.ZERO
	esta_atacando = false
	attack_timer = attack_cooldown

func _activar_furia_lord() -> void:
	if _furia_lord:
		return
	_furia_lord = true
	speed *= 1.28
	attack_cooldown = 0.80
	_color_reposo = Color(1.18, 0.74, 0.74)
	modulate = _color_reposo
	if is_instance_valid(barra_vida):
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color(1.0, 0.28, 0.08)
		estilo.set_border_width_all(1)
		estilo.border_color = Color.BLACK
		barra_vida.add_theme_stylebox_override("fill", estilo)

func recibir_dano(cantidad: int) -> void:
	if is_dead:
		return

	salud_actual -= cantidad

	if is_instance_valid(barra_vida):
		barra_vida.value = salud_actual

	if _usar_ia_lord_veterano() and not _furia_lord and salud_actual > 0 and salud_actual <= vida_maxima * 0.5:
		_activar_furia_lord()

	_efecto_dano()

	if salud_actual <= 0:
		_morir()

func _efecto_dano() -> void:
	var tween = create_tween()
	modulate = Color.RED
	tween.tween_property(self, "modulate", _color_reposo, 0.2)

func _morir() -> void:
	if is_dead:
		return
	is_dead = true
	_impulso_jefe = Vector2.ZERO

	if is_instance_valid(barra_vida):
		barra_vida.queue_free()

	set_collision_layer_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_layer_value(3, false)
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, false)
	set_collision_mask_value(3, false)

	velocity = Vector2.ZERO
	murio.emit(global_position)

	if PlayerRegistry.has_method("crear_explosion"):
		PlayerRegistry.crear_explosion(global_position, 2.5)

	if NetworkManager.is_multiplayer_active() and NetworkManager.is_server():
		_rpc_sync_enemy.rpc(global_position, "default", false, 0, true, vida_maxima)

	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.2)
	await tween.finished
	queue_free()

func _is_client_only() -> bool:
	return NetworkManager.is_multiplayer_active() and not NetworkManager.is_server()

func _process(delta: float) -> void:
	if _is_client_only():
		if is_dead: return
		global_position = global_position.lerp(net_position, INTERP_SPEED * delta)
		if animated_sprite:
			if animated_sprite.animation != net_anim:
				animated_sprite.play(net_anim)
			animated_sprite.flip_h = net_flip

func _morir_client() -> void:
	is_dead = true
	if is_instance_valid(barra_vida):
		barra_vida.queue_free()

	set_collision_layer_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_layer_value(3, false)
	set_collision_mask_value(1, false)
	set_collision_mask_value(2, false)
	set_collision_mask_value(3, false)

	if PlayerRegistry.has_method("crear_explosion"):
		PlayerRegistry.crear_explosion(net_position, 2.5)

	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.2)
	await tween.finished
	queue_free()

@rpc("authority", "unreliable_ordered")
func _rpc_sync_enemy(pos: Vector2, anim: String, flip: bool, salud: float, dead: bool, v_max: float) -> void:
	if NetworkManager.is_server(): return
	net_position = pos
	net_anim = anim
	net_flip = flip

	if salud < salud_actual:
		_efecto_dano()
	salud_actual = salud
	vida_maxima = v_max

	if is_instance_valid(barra_vida):
		if barra_vida.max_value != v_max:
			barra_vida.max_value = v_max
		barra_vida.value = salud_actual

	if dead and not is_dead:
		_morir_client()
