## ============================================================
##  Capítulo 2 — Las Tierras Oscuras
##  El caballero y Aldric siguen el rastro de los prisioneros a
##  través de las Tierras Oscuras, se abren paso entre las
##  patrullas del Lord y enfrentan al Guardián de las Sombras.
##
##  Enemigos incrementales: los del capítulo 1 (soldados y
##  duendes) más arqueros, lanceros y vikingos, presentados uno
##  a uno antes de mezclarse en una emboscada.
##  Grukk reaparece al inicio como mercader de lo que robó.
## ============================================================
extends CapituloHistoria

const POS_INICIO_ALDRIC := Vector2(-490, 50)
const POS_REZAGADOS := Vector2(-250, 0)
const POS_PATRULLA := Vector2(100, 0)
const POS_DESFILADERO := Vector2(450, 0)
const POS_GUARDIAS := Vector2(820, 0)
const POS_GUARIDA := Vector2(1130, 0)
const POS_GUARDIAN := Vector2(1430, 0)
const POS_GRUKK := Vector2(-330, -190)
const GROSOR_MURO: float = 200.0

const ARTICULO_SOPA: Dictionary = {
	"id": "sopa_grukk", "tipo": "curar", "precio": 12, "nombre": "Sopa de Grukk",
	"descripcion": "Huele raro, pero recuperas toda tu vida ahora mismo.",
}

## Por dónde llegan los enemigos de cada horda (siempre dentro del área).
const ENTRADAS_REZAGADOS: Array = [
	Vector2(250, -280), Vector2(250, 280), Vector2(400, 0), Vector2(-500, -300), Vector2(-500, 300),
]
const ENTRADAS_PATRULLA: Array = [
	Vector2(650, -280), Vector2(650, 280), Vector2(800, 0), Vector2(-150, -300), Vector2(-150, 300),
]
const ENTRADAS_DESFILADERO: Array = [
	Vector2(950, -280), Vector2(950, 280), Vector2(1100, 0),
	Vector2(-50, -280), Vector2(-50, 280), Vector2(-150, 0),
]
const ENTRADAS_GUARDIAS: Array = [
	Vector2(1250, -280), Vector2(1250, 280), Vector2(1400, 0), Vector2(450, -300), Vector2(450, 300),
]

## Área jugable del mapa (se calcula desde la ZonaSpawn del mapa).
var area: Rect2 = Rect2(-553, -370, 2124, 736)


func _ready() -> void:
	numero_capitulo = 2
	super._ready()
	_calcular_area()
	_crear_muros()


func _iniciar_capitulo() -> void:
	crear_aliado(POS_INICIO_ALDRIC, true)
	_limitar_camara()
	await _entrada()
	if not vigente(): return
	await _rezagados()
	if not vigente(): return
	await _patrulla()
	if not vigente(): return
	await _emboscada_desfiladero()
	if not vigente(): return
	await _guardias()
	if not vigente(): return
	await _guardian()
	if not vigente(): return
	await completar_capitulo()


# ─────────────────────────────────────────────────────────────
#  LÍMITES DEL MAPA
# ─────────────────────────────────────────────────────────────
func _calcular_area() -> void:
	var zona = get_node_or_null("Mapa/ZonaSpawn") as CollisionShape2D
	if zona and zona.shape is RectangleShape2D:
		var tam: Vector2 = zona.shape.size * zona.global_transform.get_scale()
		area = Rect2(zona.global_position - tam / 2.0, tam)


## Paredes invisibles alrededor del área jugable (el mapa no trae colisiones).
func _crear_muros() -> void:
	var muros = StaticBody2D.new()
	muros.name = "Muros"
	muros.collision_layer = 1
	muros.collision_mask = 0
	add_child(muros)
	var g = GROSOR_MURO
	var rects = [
		Rect2(area.position.x - g, area.position.y - g, area.size.x + g * 2, g), # arriba
		Rect2(area.position.x - g, area.end.y, area.size.x + g * 2, g),          # abajo
		Rect2(area.position.x - g, area.position.y, g, area.size.y),            # izquierda
		Rect2(area.end.x, area.position.y, g, area.size.y),                     # derecha
	]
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
	var visible_extra = area.grow_individual(320, 260, 320, 200)
	camara.limit_left = int(visible_extra.position.x)
	camara.limit_top = int(visible_extra.position.y)
	camara.limit_right = int(visible_extra.end.x)
	camara.limit_bottom = int(visible_extra.end.y)


# ─────────────────────────────────────────────────────────────
#  HISTORIA
# ─────────────────────────────────────────────────────────────
func _entrada() -> void:
	await dialogo.reproducir([
		{"quien": "", "texto": "Un día de marcha después, el caballero y Aldric cruzan el paso de piedra negra."},
		{"quien": yo, "texto": "Así que estas son las Tierras Oscuras... Aquí no crece nada."},
		{"quien": ALDRIC, "texto": "Mira el suelo: huellas de cadenas, y pisadas pequeñas. Los duendes de Grukk llegaron antes que nosotros."},
	])
	if not vigente(): return
	await _mercader_grukk()
	if not vigente(): return
	objetivo.mostrar("Avanza por las Tierras Oscuras")
	# El caballero aparece a 180 px: con un radio de 180 el objetivo se
	# cumplía solo y la horda empezaba antes de poder comprarle a Grukk.
	# Con 80 tampoco se cumple desde el radio de su tienda (110 px).
	await llegar_a(POS_REZAGADOS, 80.0)


## Grukk, sin corona de rey ni ejército, ahora vende lo que robó.
func _mercader_grukk() -> void:
	var grukk = crear_figura(ESC_JEFE_DUENDE, POS_GRUKK, true)
	await dialogo.reproducir([
		{"quien": GRUKK, "texto": "¡Psst! ¡Caballero azul! ¡No pegues! Grukk ya no es rey... ahora Grukk es comerciante."},
		{"quien": ALDRIC, "texto": "¿Comerciante? Todo eso lo robaste en la aldea."},
		{"quien": GRUKK, "texto": "Robado, encontrado... ¡detalles! Pociones, una armadura de acero, una espada muy brillante. ¡Todo por monedas!"},
		{"quien": yo, "texto": "Más vale que funcionen, Grukk. Volveré si me hace falta algo."},
	])
	if not vigente(): return
	crear_tienda(grukk, GRUKK, "¡Precios de rey para el caballero azul! Bueno... de exrey.",
		[ARTICULO_POCION, ARTICULO_SOPA, ARTICULO_ARMADURA_ACERO, ARTICULO_ESPADA_SOMBRAS])


## Enemigos conocidos: los duendes de Grukk con soldados.
func _rezagados() -> void:
	await hordas([
		{"tipos": [ESC_DUENDE, ESC_DUENDE, ESC_SOLDADO], "total": 5, "simultaneos": 4},
		{"tipos": [ESC_DUENDE, ESC_SOLDADO], "total": 7, "simultaneos": 5},
	], ENTRADAS_REZAGADOS, "Derrota a los rezagados")
	if not vigente(): return
	await dialogo.reproducir([
		{"quien": yo, "texto": "Grukk dijo que el Guardián vigila este paso. Tú lo conoces, ¿verdad?"},
		{"quien": ALDRIC, "texto": "Se llamaba Ser Varek. Fue mi maestro de armas."},
		{"quien": ALDRIC, "texto": "Varek juró lealtad al Lord antes que nadie, y el Lord lo premió con un poder que lo devoró por dentro."},
		{"quien": ALDRIC, "texto": "Cuando se enfurece, su cuerpo brilla y lanza ondas de sombra. Si lo ves brillar, aléjate."},
	])
	if not vigente(): return
	objetivo.mostrar("Sigue el rastro de los prisioneros")
	await llegar_a(POS_PATRULLA, 180.0)


## Nuevo enemigo: arqueros.
func _patrulla() -> void:
	await dialogo.reproducir([
		{"quien": ALDRIC, "texto": "¡Abajo! Arqueros en las rocas. Corre hacia ellos y derríbalos antes de que vuelvan a tensar el arco."},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [ESC_ARQUERO, ESC_SOLDADO], "total": 4, "simultaneos": 4},
		{"tipos": [ESC_ARQUERO, ESC_ARQUERO, ESC_DUENDE, ESC_SOLDADO], "total": 8, "simultaneos": 5},
	], ENTRADAS_PATRULLA, "Derrota a la patrulla")
	if not vigente(): return

	var espada = soltar_botin("espada_hierro", POS_PATRULLA + Vector2(250, 0))
	await dialogo.reproducir([
		{"quien": ALDRIC, "texto": "El sargento llevaba una espada de hierro forjada en la fortaleza. Con ella, cada golpe hará más daño."},
	])
	if not vigente(): return
	objetivo.mostrar("Recoge la espada de hierro (Enter o botón de mano)")
	await esperar_recoger(espada)
	if not vigente(): return
	objetivo.mostrar("Equípala desde la mochila para pegar más fuerte")
	await esperar(2.5)
	if not vigente(): return
	objetivo.mostrar("Sigue avanzando")
	await llegar_a(POS_DESFILADERO, 200.0)


## Nuevo enemigo: lanceros. Gran horda creciente con todo lo visto.
func _emboscada_desfiladero() -> void:
	await dialogo.reproducir([
		{"quien": ALDRIC, "texto": "Es una emboscada. ¡Lanceros! Su lanza llega más lejos que tu espada: no los dejes atacar primero."},
		{"quien": SOLDADO, "texto": "¡Ahí está el traidor! ¡El Lord pagará el doble por su cabeza!"},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [ESC_LANCERO, ESC_DUENDE, ESC_DUENDE], "total": 6, "simultaneos": 4},
		{"tipos": [ESC_LANCERO, ESC_LANCERO, ESC_ARQUERO, ESC_SOLDADO, ESC_DUENDE], "total": 9, "simultaneos": 5},
		{"tipos": [ESC_LANCERO, ESC_LANCERO, ESC_ARQUERO, ESC_SOLDADO, ESC_DUENDE, ESC_DUENDE], "total": 12, "simultaneos": 6},
	], ENTRADAS_DESFILADERO, "Sobrevive a la emboscada")
	if not vigente(): return
	curar_jugador()
	objetivo.mostrar("Avanza hacia la guarida del Guardián")
	await llegar_a(POS_GUARDIAS, 200.0)


## Nuevo enemigo: vikingos.
func _guardias() -> void:
	await dialogo.reproducir([
		{"quien": SOLDADO, "texto": "¡Nadie llega hasta el Guardián! ¡Que pasen los mercenarios del norte!"},
		{"quien": ALDRIC, "texto": "Vikingos. Golpean como un martillo y aguantan mucho. Golpea y aléjate, no cambies golpe por golpe."},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [ESC_VIKINGO, ESC_LANCERO], "total": 4, "simultaneos": 3},
		{"tipos": [ESC_VIKINGO, ESC_VIKINGO, ESC_LANCERO, ESC_ARQUERO, ESC_DUENDE], "total": 8, "simultaneos": 5},
	], ENTRADAS_GUARDIAS, "Derrota a los guardias")
	if not vigente(): return
	curar_jugador()
	await dialogo.reproducir([
		{"quien": ALDRIC, "texto": "¿Sientes ese frío? Es él. Varek... el Guardián está detrás de esas rocas."},
		{"quien": yo, "texto": "Pase lo que pase, Aldric, no estás solo en esto."},
	])
	if not vigente(): return
	objetivo.mostrar("Encuentra al Guardián de las Sombras")
	await llegar_a(POS_GUARIDA, 180.0)


func _guardian() -> void:
	var guardian = crear_enemigo(ESC_GUARDIAN, POS_GUARDIAN)
	_ajustar_guardian(guardian)
	dialogo.registrar_personaje(GUARDIAN, Color(0.85, 0.5, 1.0), retrato_de(guardian))
	await dialogo.reproducir([
		{"quien": GUARDIAN, "texto": "Aldric. Mi mejor alumno. El Lord dice que bajaste la espada ante unos campesinos."},
		{"quien": ALDRIC, "texto": "Tú me enseñaste que un caballero protege a los débiles, Varek. Solo hice lo que me enseñaste."},
		{"quien": GUARDIAN, "texto": "Varek murió cuando aceptó el poder del Lord. Solo queda el Guardián. ¡Y el Guardián no deja pasar a nadie!"},
	])
	if not vigente(): return
	await esperar_enemigos([guardian], "Derrota al Guardián de las Sombras")
	if not vigente(): return
	await dialogo.reproducir([
		{"quien": GUARDIAN, "texto": "La sombra... se apaga... Aldric, perdóname. Los aldeanos están en la fortaleza del Lord, más allá del río de lava."},
		{"quien": GUARDIAN, "texto": "Él no es solo un caballero... Tiene a un dragón... Ten cuidado... muchacho..."},
		{"quien": ALDRIC, "texto": "Descansa, maestro. Esta vez yo terminaré lo que tú empezaste."},
		{"quien": yo, "texto": "Un dragón y una fortaleza de la que nadie ha salido... Entonces seremos los primeros."},
		{"quien": "", "texto": "El camino hacia la fortaleza del Lord Caballero de la Sombra está abierto."},
	])


## En la historia el Guardián es más corto que en Arcade/Boss Rush.
func _ajustar_guardian(guardian: Node) -> void:
	var vida = float(guardian.get("vida_maxima")) * 0.65
	guardian.set("vida_maxima", vida)
	guardian.set("salud_actual", vida)
	var barra = guardian.get("barra_vida")
	if is_instance_valid(barra):
		barra.max_value = vida
		barra.value = vida
