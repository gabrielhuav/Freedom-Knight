## ============================================================
##  Capítulo 3 — Las Tierras de Fuego
##  Tras la caída de Varek, el caballero y Aldric cruzan el
##  volcán que separa las Tierras Oscuras de la fortaleza del
##  Lord. Las tropas de ceniza (versiones más duras de los
##  enemigos ya conocidos) defienden el paso, y al final del
##  camino espera el dragón del Lord, guardián del puente sobre
##  el río de lava.
## ============================================================
extends CapituloHistoria

const ESC_DRAGON: PackedScene = preload("res://Scenes/UI/Personajes/Villanos/dragon/dragon.tscn")
const DRAGON: String = "Ascuarión, dragón del Lord"

const POS_INICIO_ALDRIC := Vector2(-760, -330)
const POS_GRUKK := Vector2(-520, -470)
const POS_PUESTO := Vector2(-250, -150)
const POS_GRIETAS := Vector2(450, -150)
const POS_FORJA := Vector2(1150, -150)
const POS_NIDO := Vector2(1600, -150)
const POS_DRAGON := Vector2(2000, -250)
const GROSOR_MURO: float = 200.0
## Fuentes del tileset de mapa_4: 0 = lava.png, 2 = tileset del volcán.
const FUENTE_LAVA: int = 0
const FUENTE_ROCA: int = 2

## Zona de rocas por la que se camina (el río de lava queda abajo).
const AREA := Rect2(-1000, -790, 3180, 1190)
## Pozas de lava dentro del área: se bloquean con muros invisibles.
const POZAS_LAVA: Array = [
	Rect2(-1024, -144, 224, 160),
	Rect2(80, -544, 256, 144),
	Rect2(800, -736, 320, 256),
]

const ARTICULO_SOPA_PICANTE: Dictionary = {
	"id": "sopa_picante_grukk", "tipo": "curar", "precio": 12, "nombre": "Sopa picante de Grukk",
	"descripcion": "Cocinada sobre lava. Recuperas toda tu vida ahora mismo.",
}

## Tropas de ceniza: más resistentes que las de los capítulos anteriores.
const SOLDADO_CENIZA: Array = [ESC_SOLDADO, {"vida_maxima": 15}]
const ARQUERO_CENIZA: Array = [ESC_ARQUERO, {"vida_maxima": 8}]
const LANCERO_CENIZA: Array = [ESC_LANCERO, {"vida_maxima": 12}]
const VIKINGO_CENIZA: Array = [ESC_VIKINGO, {"vida_maxima": 30, "poder_ataque": 2}]
const DUENDE_CENIZA: Array = [ESC_DUENDE, {"vida_maxima": 6}]

## Por dónde llegan los enemigos de cada horda (siempre dentro del área).
const ENTRADAS_PUESTO: Array = [
	Vector2(150, -300), Vector2(150, 300), Vector2(-450, 320), Vector2(-150, -700), Vector2(300, 0),
]
const ENTRADAS_GRIETAS: Array = [
	Vector2(850, -300), Vector2(850, 300), Vector2(500, -700), Vector2(50, 320), Vector2(1000, 0),
]
const ENTRADAS_FORJA: Array = [
	Vector2(1550, -400), Vector2(1550, 300), Vector2(1300, -700), Vector2(750, 320),
	Vector2(750, -300), Vector2(1700, 0),
]
const ENTRADAS_NIDO: Array = [
	Vector2(1350, -600), Vector2(1350, 320), Vector2(2100, -600), Vector2(2100, 320),
]


func _ready() -> void:
	numero_capitulo = 3
	super._ready()
	_mejorar_lava()
	_crear_muros()


func _iniciar_capitulo() -> void:
	crear_aliado(POS_INICIO_ALDRIC, true)
	_limitar_camara()
	await _entrada()
	if not vigente(): return
	await _puesto_de_ceniza()
	if not vigente(): return
	await _grietas()
	if not vigente(): return
	await _forja()
	if not vigente(): return
	await _dragon()
	if not vigente(): return
	await completar_capitulo()


# ─────────────────────────────────────────────────────────────
#  LAVA Y LÍMITES DEL MAPA
# ─────────────────────────────────────────────────────────────
## La lava de mapa_4 son cuadros repetidos; en la historia se cambia
## por lava animada con bordes naturales (sin tocar la escena, que
## también usa el modo Arcade).
func _mejorar_lava() -> void:
	var capa = get_node_or_null("Mapa") as TileMapLayer
	if capa == null:
		return
	var lava = LavaSuave.new()
	lava.name = "Lava"
	add_child(lava)
	lava.construir(capa, FUENTE_LAVA, _roca_para)
	_crear_brasas()


## Roca del tileset del volcán que sustituye a cada cuadro de lava.
func _roca_para(celda: Vector2i) -> Array:
	var h = absi(celda.x * 73856093 ^ celda.y * 19349663)
	return [FUENTE_ROCA, Vector2i(24 + h % 6, 3 + (h / 6) % 5)]


## Brasas que suben del río de lava.
func _crear_brasas() -> void:
	var brasas = CPUParticles2D.new()
	brasas.name = "Brasas"
	brasas.amount = 70
	brasas.lifetime = 3.5
	brasas.preprocess = 3.5
	brasas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	brasas.emission_rect_extents = Vector2(1650, 140)
	brasas.position = Vector2(620, 620)
	brasas.direction = Vector2(0.2, -1)
	brasas.spread = 25.0
	brasas.gravity = Vector2(0, -12)
	brasas.initial_velocity_min = 25.0
	brasas.initial_velocity_max = 60.0
	brasas.scale_amount_min = 2.0
	brasas.scale_amount_max = 3.5
	var rampa = Gradient.new()
	rampa.set_color(0, Color(1.0, 0.85, 0.35, 1.0))
	rampa.set_color(1, Color(0.9, 0.25, 0.05, 0.0))
	brasas.color_ramp = rampa
	brasas.z_index = -1
	brasas.z_as_relative = false
	add_child(brasas)


## Paredes invisibles alrededor del área y sobre las pozas de lava
## (el mapa no trae colisiones).
func _crear_muros() -> void:
	var muros = StaticBody2D.new()
	muros.name = "Muros"
	muros.collision_layer = 1
	muros.collision_mask = 0
	add_child(muros)
	var g = GROSOR_MURO
	var rects: Array = [
		Rect2(AREA.position.x - g, AREA.position.y - g, AREA.size.x + g * 2, g), # arriba
		Rect2(AREA.position.x - g, AREA.end.y, AREA.size.x + g * 2, g),          # abajo (río de lava)
		Rect2(AREA.position.x - g, AREA.position.y, g, AREA.size.y),            # izquierda
		Rect2(AREA.end.x, AREA.position.y, g, AREA.size.y),                     # derecha
	]
	rects.append_array(POZAS_LAVA)
	for r in rects:
		var forma = CollisionShape2D.new()
		var rect = RectangleShape2D.new()
		rect.size = r.size
		forma.shape = rect
		forma.position = r.get_center()
		muros.add_child(forma)


func _limitar_camara() -> void:
	var camara = jugador.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	var mapa = Rect2(-1088, -848, 3408, 1664)
	var visible_extra = AREA.grow_individual(320, 260, 320, 260).intersection(mapa)
	camara.limit_left = int(visible_extra.position.x)
	camara.limit_top = int(visible_extra.position.y)
	camara.limit_right = int(visible_extra.end.x)
	camara.limit_bottom = int(visible_extra.end.y)


# ─────────────────────────────────────────────────────────────
#  HISTORIA
# ─────────────────────────────────────────────────────────────
func _entrada() -> void:
	await dialogo.reproducir([
		{"quien": "", "texto": "Más allá de la guarida de Varek, la piedra negra se vuelve roja. El aire quema."},
		{"quien": yo, "texto": "Esto es un volcán... ¿De verdad la fortaleza está al otro lado?"},
		{"quien": ALDRIC, "texto": "Al otro lado del río de lava. Solo hay un puente, y el Lord tiene a su dragón vigilándolo."},
		{"quien": ALDRIC, "texto": "Las tropas de aquí se templan en el fuego. Aguantan más golpes que las de las Tierras Oscuras."},
	])
	if not vigente(): return
	await _mercader_grukk()
	if not vigente(): return
	objetivo.mostrar("Cruza el volcán")
	await llegar_a(POS_PUESTO, 180.0)


## Grukk los sigue: el negocio con el caballero azul le salió bien.
func _mercader_grukk() -> void:
	var grukk = crear_figura(ESC_JEFE_DUENDE, POS_GRUKK, true)
	await dialogo.reproducir([
		{"quien": GRUKK, "texto": "¡Caballero azul! ¡Grukk llegó primero! Grukk conoce un atajo... con sólo un poco de quemaduras."},
		{"quien": ALDRIC, "texto": "¿Nos seguiste hasta el volcán?"},
		{"quien": GRUKK, "texto": "¡Grukk sigue a los buenos clientes! Y aquí el caballero va a necesitar muchas pociones. Muchas."},
		{"quien": yo, "texto": "No sé si eso es un consejo o una amenaza, Grukk."},
	])
	if not vigente(): return
	crear_tienda(grukk, GRUKK, "¡Pociones frescas! Bueno... tibias. Aquí todo está tibio.",
		[ARTICULO_POCION, ARTICULO_SOPA_PICANTE, ARTICULO_ARMADURA_ACERO, ARTICULO_ESPADA_SOMBRAS])


## Tropas de ceniza: soldados, duendes y arqueros más resistentes.
func _puesto_de_ceniza() -> void:
	await dialogo.reproducir([
		{"quien": SOLDADO, "texto": "¡Intrusos en el volcán! ¡Que no lleguen al puente!"},
		{"quien": ALDRIC, "texto": "Míralos: armaduras cubiertas de ceniza. Golpea más veces de lo que acostumbras."},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [SOLDADO_CENIZA, DUENDE_CENIZA, DUENDE_CENIZA], "total": 6, "simultaneos": 4},
		{"tipos": [SOLDADO_CENIZA, ARQUERO_CENIZA, DUENDE_CENIZA], "total": 9, "simultaneos": 5},
	], ENTRADAS_PUESTO, "Derrota al puesto de ceniza")
	if not vigente(): return
	await dialogo.reproducir([
		{"quien": yo, "texto": "¿Qué sabes del dragón, Aldric?"},
		{"quien": ALDRIC, "texto": "Lo llaman Ascuarión. El Lord lo encontró dormido dentro del volcán y lo despertó con la misma sombra que devoró a Varek."},
		{"quien": ALDRIC, "texto": "Escupe fuego en un círculo enorme y su mordida alcanza lejos. No te quedes quieto frente a él."},
	])
	if not vigente(): return
	objetivo.mostrar("Sigue hacia el puente")
	await llegar_a(POS_GRIETAS, 200.0)


## Lanceros y arqueros de ceniza entre las grietas de lava.
func _grietas() -> void:
	await dialogo.reproducir([
		{"quien": ALDRIC, "texto": "¡Cuidado con las grietas! Lanceros por delante y arqueros detrás. Rompe su formación."},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [LANCERO_CENIZA, ARQUERO_CENIZA], "total": 6, "simultaneos": 4},
		{"tipos": [LANCERO_CENIZA, LANCERO_CENIZA, ARQUERO_CENIZA, SOLDADO_CENIZA, DUENDE_CENIZA], "total": 10, "simultaneos": 5},
	], ENTRADAS_GRIETAS, "Abre paso entre las grietas")
	if not vigente(): return
	curar_jugador()
	objetivo.mostrar("Avanza hacia la forja del volcán")
	await llegar_a(POS_FORJA, 200.0)


## Gran emboscada creciente con todas las tropas de ceniza.
func _forja() -> void:
	await dialogo.reproducir([
		{"quien": SOLDADO, "texto": "¡El traidor y su amigo! ¡Los mercenarios del norte se encargarán de ustedes!"},
		{"quien": ALDRIC, "texto": "Vikingos de ceniza. Pegan el doble que los de antes. Si te quedas sin vida, bebe una poción."},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [VIKINGO_CENIZA, SOLDADO_CENIZA, DUENDE_CENIZA], "total": 6, "simultaneos": 4},
		{"tipos": [VIKINGO_CENIZA, LANCERO_CENIZA, ARQUERO_CENIZA, SOLDADO_CENIZA], "total": 9, "simultaneos": 5},
		{"tipos": [VIKINGO_CENIZA, VIKINGO_CENIZA, LANCERO_CENIZA, ARQUERO_CENIZA, SOLDADO_CENIZA, DUENDE_CENIZA], "total": 12, "simultaneos": 6},
	], ENTRADAS_FORJA, "Sobrevive a la emboscada de la forja")
	if not vigente(): return
	curar_jugador()
	await dialogo.reproducir([
		{"quien": "", "texto": "El suelo tiembla. Un rugido sube desde el fondo del volcán."},
		{"quien": ALDRIC, "texto": "Ya sabe que estamos aquí. El puente está detrás de ese humo."},
		{"quien": yo, "texto": "Entonces vamos. Los aldeanos llevan demasiado tiempo esperando."},
	])
	if not vigente(): return
	objetivo.mostrar("Llega al puente del río de lava")
	await llegar_a(POS_NIDO, 200.0)


func _dragon() -> void:
	var dragon = crear_enemigo(ESC_DRAGON, POS_DRAGON)
	_ajustar_dragon(dragon)
	dialogo.registrar_personaje(DRAGON, Color(1.0, 0.55, 0.25), retrato_de(dragon))
	await dialogo.reproducir([
		{"quien": DRAGON, "texto": "Pequeños caballeros... El Lord me prometió que vendrían. Me prometió que ardería su valor."},
		{"quien": ALDRIC, "texto": "No eres su sirviente, dragón. La sombra del Lord te controla igual que controló a Varek."},
		{"quien": DRAGON, "texto": "¡Silencio! Nadie cruza mi puente. ¡Nadie sale de este volcán!"},
	])
	if not vigente(): return
	_refuerzos_del_dragon(dragon)
	await esperar_enemigos([dragon], "Derrota a Ascuarión")
	if not vigente(): return
	# Los refuerzos que sigan en pie también tienen que caer.
	var restantes: Array = get_tree().get_nodes_in_group("enemigos").filter(
		func(e): return is_instance_valid(e) and e != dragon and not e.get("is_dead"))
	if not restantes.is_empty():
		await esperar_enemigos(restantes, "Acaba con los últimos guardias")
		if not vigente(): return
	await dialogo.reproducir([
		{"quien": DRAGON, "texto": "La sombra... se va... Por fin... puedo dormir otra vez..."},
		{"quien": ALDRIC, "texto": "No era malo. Solo estaba encadenado, como los aldeanos."},
		{"quien": yo, "texto": "Una cadena menos para el Lord. Mira, Aldric: el puente."},
		{"quien": ALDRIC, "texto": "Y al otro lado, la fortaleza. Esta vez no habrá nadie esperándonos en la entrada."},
		{"quien": "", "texto": "El puente sobre el río de lava está libre. La fortaleza del Lord Caballero de la Sombra espera."},
	])


## A media vida, el dragón ruge y llama a sus guardias de ceniza.
func _refuerzos_del_dragon(dragon: Node) -> void:
	var vida_total = float(dragon.get("vida_maxima"))
	while is_instance_valid(dragon) and not dragon.get("is_dead"):
		if float(dragon.get("salud_actual")) <= vida_total * 0.5:
			await dialogo.reproducir([
				{"quien": DRAGON, "texto": "¡GUARDIAS! ¡Quémenlos!"},
			])
			if not vigente(): return
			for i in 4:
				var tipo: Array = [SOLDADO_CENIZA, LANCERO_CENIZA, ARQUERO_CENIZA, DUENDE_CENIZA][i]
				var punto: Vector2 = ENTRADAS_NIDO[i]
				crear_enemigo(tipo[0], punto, tipo[1])
			return
		await siguiente_frame()
		if not vigente(): return


## En la historia el dragón dura menos que en Arcade/Boss Rush y su
## fuego quita un poco menos (aquí también hay tropas que lo ayudan).
func _ajustar_dragon(dragon: Node) -> void:
	var vida = float(dragon.get("vida_maxima")) * 0.6
	dragon.set("vida_maxima", vida)
	dragon.set("salud_actual", vida)
	dragon.set("poder_ataque", maxi(4, int(dragon.get("poder_ataque")) - 1))
	var barra = dragon.get("barra_vida")
	if is_instance_valid(barra):
		barra.max_value = vida
		barra.value = vida
