extends "res://Scenes/UI/Personajes/Villanos/Lancero/lancero.gd"

enum Fase { PERSEGUIR, GESTO, CARGAR, RECUPERAR }
const ALCANCE := 275.0
const RADIO_GOLPE := 30.0
const TIEMPO_GESTO := 0.28
const VELOCIDAD_CARGA := 690.0
const RECUPERACION := 0.85
const TEX_GESTO := preload("res://SpritesDelJuego/Lancero/Lancer_Right_Defence.png")

var fase := Fase.PERSEGUIR
var direccion := Vector2.RIGHT
var restante := 0.0
var _tiempo_acecho := 0.0
var _flanco := 1.0
var _base_sprite_pos := Vector2.ZERO
var _base_sprite_scale := Vector2.ONE

func _ready() -> void:
	super._ready()
	_flanco = -1.0 if randf() < 0.5 else 1.0
	if is_instance_valid(sprite):
		_base_sprite_pos = sprite.position
		_base_sprite_scale = sprite.scale
		_preparar_animacion_gesto()

func _preparar_animacion_gesto() -> void:
	if sprite.sprite_frames == null or TEX_GESTO == null:
		return
	var cuadros := sprite.sprite_frames.duplicate() as SpriteFrames
	if not cuadros.has_animation("gesto"):
		cuadros.add_animation("gesto")
		cuadros.set_animation_loop("gesto", false)
		cuadros.set_animation_speed("gesto", 20.0)
		for col in range(6):
			var recorte := AtlasTexture.new()
			recorte.atlas = TEX_GESTO
			recorte.region = Rect2(col * 320, 0, 320, 320)
			cuadros.add_frame("gesto", recorte)
	sprite.sprite_frames = cuadros

func _restaurar_postura_sprite() -> void:
	if not is_instance_valid(sprite):
		return
	sprite.position = _base_sprite_pos
	sprite.scale = _base_sprite_scale
	sprite.modulate = Color.WHITE

func _physics_process(delta: float) -> void:
	if is_dead or is_spawning:
		return
	player = _obtener_jugador_mas_cercano()
	if not is_instance_valid(player):
		fase = Fase.PERSEGUIR
		_restaurar_postura_sprite()
		return

	_tiempo_acecho += delta

	match fase:
		Fase.PERSEGUIR:
			direccion = global_position.direction_to(player.global_position)
			if direccion.is_zero_approx():
				direccion = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
			var dist := global_position.distance_to(player.global_position)
			if dist <= ALCANCE:
				fase = Fase.GESTO
				restante = TIEMPO_GESTO
				velocity = Vector2.ZERO
				var anim_gesto := "gesto" if sprite.sprite_frames and sprite.sprite_frames.has_animation("gesto") else "idle"
				_update_visuals(direccion, anim_gesto)
				if is_instance_valid(sprite):
					sprite.position = _base_sprite_pos - direccion * 10.0
					sprite.scale = Vector2(_base_sprite_scale.x * 1.14, _base_sprite_scale.y * 0.86)
					sprite.modulate = Color(1.38, 1.26, 1.02)
			else:
				var desvio := direccion.orthogonal() * _flanco * sin(_tiempo_acecho * 4.2) * 0.26
				var dir_mov := (direccion + desvio).normalized()
				velocity = dir_mov * speed * 1.65
				_update_visuals(direccion, "move")
				move_and_slide()
		Fase.GESTO:
			restante -= delta
			if is_instance_valid(sprite):
				var progreso := 1.0 - clampf(restante / TIEMPO_GESTO, 0.0, 1.0)
				sprite.position = _base_sprite_pos - direccion * lerpf(8.0, 15.0, progreso)
			if restante <= 0.0:
				_restaurar_postura_sprite()
				fase = Fase.CARGAR
				restante = ALCANCE
				_update_visuals(direccion, "attack")
		Fase.CARGAR:
			var paso := minf(restante, VELOCIDAD_CARGA * delta)
			var inicio := global_position
			var choque := move_and_collide(direccion * paso)
			restante -= paso
			var cercano := inicio
			if inicio.distance_squared_to(global_position) > 0.0001:
				cercano = Geometry2D.get_closest_point_to_segment(player.global_position, inicio, global_position)
			var impacto := cercano.distance_to(player.global_position) <= RADIO_GOLPE
			if impacto:
				player.recibir_dano(maxi(2, poder_ataque))
			if impacto or choque != null or restante <= 0.0:
				fase = Fase.RECUPERAR
				restante = RECUPERACION
				_update_visuals(direccion, "idle")
		Fase.RECUPERAR:
			restante -= delta
			if restante <= 0.0:
				fase = Fase.PERSEGUIR

func _efecto_dano() -> void:
	var tween := create_tween()
	sprite.modulate = Color.RED
	var destino := Color(1.38, 1.26, 1.02) if fase == Fase.GESTO else Color.WHITE
	tween.tween_property(sprite, "modulate", destino, 0.18)

func _morir() -> void:
	_restaurar_postura_sprite()
	super._morir()
