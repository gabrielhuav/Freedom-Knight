## ============================================================
##  Capítulo 1 — La aldea en ruinas
##  El caballero vuelve a su aldea y la encuentra arrasada por el
##  ejército del Lord Caballero de la Sombra y por la banda de
##  duendes saqueadores que lo sigue. Conoce a Aldric, un capitán
##  oscuro que desertó esa misma noche, resiste varias hordas de
##  duendes junto al Hermano Tomás y derrota a Grukk, su rey, que
##  confiesa a dónde se llevaron a los aldeanos.
##  Tras rescatarlo, Tomás vende pociones a cambio del oro que
##  sueltan los enemigos.
##
##  Enemigos de este mapa: soldados oscuros y duendes.
## ============================================================
extends CapituloHistoria

const POS_ENTRADA_ALDEA := Vector2(1450, 900)
const POS_ALDRIC := Vector2(2450, 1250)
const POS_MONJE := Vector2(2800, 940)
const POS_CAMINO := Vector2(1900, 1300)
const POS_CAMPAMENTO := Vector2(1150, 1350)

## Alrededor de la entrada de la aldea.
const ENTRADAS_ALDEA: Array = [
	Vector2(2150, 1250), Vector2(2250, 900), Vector2(1950, 1450),
	Vector2(1000, 1250), Vector2(1700, 650),
]
## Alrededor de la casa de Tomás.
const ENTRADAS_CASA: Array = [
	Vector2(3250, 650), Vector2(3300, 1250), Vector2(2900, 1650),
	Vector2(2250, 1550), Vector2(2350, 450),
]
## Entre los arbustos, de camino al campamento.
const ENTRADAS_CAMINO: Array = [
	Vector2(1600, 1700), Vector2(2300, 1650), Vector2(1500, 1000), Vector2(2300, 1050),
]
## Alrededor del campamento de Grukk.
const ENTRADAS_CAMPAMENTO: Array = [
	Vector2(800, 1100), Vector2(1500, 1100), Vector2(800, 1650), Vector2(1500, 1650),
]

## Los soldados de la aldea aguantan algo menos que en otros modos.
var _soldado: Array = [ESC_SOLDADO, {"vida_maxima": 8}]

const ARTICULO_BENDICION: Dictionary = {
	"id": "bendicion", "tipo": "curar", "precio": 8, "nombre": "Bendición de la capilla",
	"descripcion": "Tomás reza por ti y recuperas toda tu vida ahora mismo.",
}

var _posicion_grukk: Vector2 = POS_CAMPAMENTO
var _grukk: Node2D
var _tomas: Node2D


func _ready() -> void:
	numero_capitulo = 1
	z_personajes = 2 # Igual que el caballero en este mapa.
	y_sort_enabled = true
	super._ready()


func _iniciar_capitulo() -> void:
	await _llegada()
	if not vigente(): return
	await _saqueadores()
	if not vigente(): return
	await _conocer_a_aldric()
	if not vigente(): return
	await _buscar_sobrevivientes()
	if not vigente(): return
	await _defender_a_tomas()
	if not vigente(): return
	await _camino_al_campamento()
	if not vigente(): return
	await _rey_de_los_duendes()
	if not vigente(): return
	await _botin_y_revelacion()
	if not vigente(): return
	await completar_capitulo()


func _llegada() -> void:
	await dialogo.reproducir([
		{"quien": "", "texto": "Tras meses defendiendo la frontera, el caballero vuelve a la aldea donde creció."},
		{"quien": yo, "texto": "No se oye la campana, ni a los niños, ni al herrero... ¿Eso es humo?"},
	])
	if not vigente(): return
	objetivo.mostrar("Investiga la aldea")
	await llegar_a(POS_ENTRADA_ALDEA, 220.0)


## Primera pelea: soldados y duendes saqueando, en dos oleadas.
func _saqueadores() -> void:
	await dialogo.reproducir([
		{"quien": SOLDADO, "texto": "¿Y ese de la armadura azul? ¡Un caballero que llegó tarde a la fiesta! ¡A él!"},
		{"quien": "", "texto": "Los duendes se preparan, embisten y huyen. Golpéalos mientras se preparan."},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [_soldado, ESC_DUENDE], "total": 4, "simultaneos": 4},
		{"tipos": [ESC_DUENDE, ESC_DUENDE, _soldado], "total": 6, "simultaneos": 4},
	], ENTRADAS_ALDEA, "Derrota a los saqueadores")


func _conocer_a_aldric() -> void:
	crear_aliado(POS_ALDRIC, false)
	var npc = crear_npc(aliado)
	objetivo.mostrar("Habla con el caballero de armadura oscura")
	await hablar_con(npc)
	if not vigente(): return
	npc.queue_free()
	await dialogo.reproducir([
		{"quien": ALDRIC, "texto": "...Si vienes a terminar el trabajo, hazlo rápido. No pienso defenderme."},
		{"quien": yo, "texto": "Llevas la armadura de los que quemaron mi aldea. Dame una razón para no atacarte."},
		{"quien": ALDRIC, "texto": "No tengo ninguna buena. Me llamo Aldric. Fui capitán de la vanguardia del Lord, y esta noche marché con ellos."},
		{"quien": ALDRIC, "texto": "Nos dijeron que era una aldea de espías. Encontré a un herrero, a unos niños y a un monje tocando la campana."},
		{"quien": ALDRIC, "texto": "Cuando ordenaron encadenarlos y quemar la capilla... bajé la espada. Mis hombres me dieron por muerto."},
		{"quien": yo, "texto": "¿Y crees que eso borra lo que hiciste?"},
		{"quien": ALDRIC, "texto": "No. Por eso no huí. Los soldados se llevaron a la gente, pero Grukk y sus duendes se quedaron a saquear."},
		{"quien": ALDRIC, "texto": "Déjame pelear a tu lado y reparar algo de esto."},
		{"quien": yo, "texto": "Si levantas la espada contra mí o contra mi gente, no habrá segunda oportunidad. Vamos, primero los sobrevivientes."},
		{"quien": "", "texto": "Aldric se une a ti. Atacará por su cuenta a cualquier enemigo cercano."},
	])
	if not vigente(): return
	activar_aliado()


func _buscar_sobrevivientes() -> void:
	var monje = crear_monje(POS_MONJE)
	_tomas = monje
	var npc = crear_npc(monje, 110.0)
	objetivo.mostrar("Busca sobrevivientes entre las casas")
	await hablar_con(npc)
	if not vigente(): return
	await dialogo.reproducir([
		{"quien": TOMAS, "texto": "¡Atrás, criaturas! Tengo un bastón y... ¡Bendita sea la luz, eres tú!"},
		{"quien": TOMAS, "texto": "Encadenaron a todos y se los llevaron al norte. ¡Y tú! ¡Tú eras el capitán que daba las órdenes!"},
		{"quien": ALDRIC, "texto": "Lo era, hermano. Y vi su campana. Fue lo que me hizo bajar la espada."},
		{"quien": TOMAS, "texto": "...Entonces no sonó en vano. Ven, muchacho, una oración te pondrá en pie."},
	])
	if not vigente(): return
	curar_jugador()
	await _tienda_de_tomas(monje)
	if not vigente(): return
	await dialogo.reproducir([
		{"quien": TOMAS, "texto": "¿Oyen esas risitas? ¡Los duendes vuelven por lo que queda de la capilla! ¡Son muchísimos!"},
	])


## Tomás abre su tienda: la primera vez el jugador entra para aprender a comprar.
func _tienda_de_tomas(monje: Node2D) -> void:
	await dialogo.reproducir([
		{"quien": TOMAS, "texto": "Esos ladrones van soltando las monedas que robaron. Recógelas peleando: son de la aldea."},
		{"quien": TOMAS, "texto": "Yo salvé unas pociones de la capilla. Tráeme oro y te las cambio. Bébelas en plena pelea, no esperes a estar en el suelo."},
	])
	if not vigente(): return
	crear_tienda(monje, TOMAS, "Pociones de la capilla, hijo. Que la luz te acompañe.",
		[ARTICULO_POCION, ARTICULO_BENDICION])
	objetivo.mostrar("Habla con Tomás para comprar provisiones")
	objetivo.fijar_destino(monje)
	await esperar_tienda()
	if not vigente(): return
	objetivo.quitar_destino()


## Horda creciente: tres oleadas cada vez más grandes alrededor de la casa.
func _defender_a_tomas() -> void:
	await hordas([
		{"tipos": [ESC_DUENDE], "total": 6, "simultaneos": 4},
		{"tipos": [ESC_DUENDE, ESC_DUENDE, _soldado], "total": 9, "simultaneos": 5},
		{"tipos": [ESC_DUENDE, ESC_DUENDE, ESC_DUENDE, _soldado], "total": 12, "simultaneos": 6},
	], ENTRADAS_CASA, "Protege la casa de Tomás")
	if not vigente(): return
	curar_jugador()
	await dialogo.reproducir([
		{"quien": DUENDE, "texto": "¡Retirada! ¡Retirada! ¡Hay que avisarle a Grukk!"},
		{"quien": TOMAS, "texto": "¡Huyen hacia la casa quemada del oeste! Allí tienen su campamento."},
		{"quien": ALDRIC, "texto": "Grukk guarda allí todo lo que roba. Si lo atrapamos, nos dirá la ruta de los prisioneros."},
	])


## Emboscada en el camino: los duendes salen de los arbustos.
func _camino_al_campamento() -> void:
	objetivo.mostrar("Ve al campamento de los duendes")
	await llegar_a(POS_CAMINO, 260.0)
	if not vigente(): return
	await hordas([
		{"tipos": [ESC_DUENDE, ESC_DUENDE, _soldado], "total": 7, "simultaneos": 5},
	], ENTRADAS_CAMINO, "Sobrevive a la emboscada")
	if not vigente(): return
	objetivo.mostrar("Ve al campamento de los duendes")
	await llegar_a(POS_CAMPAMENTO, 280.0)


func _rey_de_los_duendes() -> void:
	await dialogo.reproducir([
		{"quien": GRUKK, "texto": "¿Quién entra al palacio de Grukk? ¡El caballero azul y el capitán traidor!"},
		{"quien": ALDRIC, "texto": "Tu corona está hecha de cucharas robadas, Grukk. ¿A dónde llevaron a los aldeanos?"},
		{"quien": GRUKK, "texto": "¡Grukk no habla con comida! ¡Guardia real, a ellos!"},
	])
	if not vigente(): return
	await hordas([
		{"tipos": [ESC_DUENDE, ESC_DUENDE, _soldado], "total": 8, "simultaneos": 5},
	], ENTRADAS_CAMPAMENTO, "Derrota a la guardia de Grukk")
	if not vigente(): return

	await dialogo.reproducir([
		{"quien": GRUKK, "texto": "¡Todo lo tiene que hacer Grukk! ¡Prepárate, caballero!"},
		{"quien": ALDRIC, "texto": "¡Cuando brille en rojo, va a embestir! ¡Apártate y golpéalo después!"},
	])
	if not vigente(): return
	var grukk = crear_enemigo(ESC_JEFE_DUENDE, POS_CAMPAMENTO + Vector2(0, 250), {"vida_maxima": 34, "se_rinde": true})
	_grukk = grukk
	marcar_jefe(grukk, GRUKK)
	grukk.invoco.connect(registrar_enemigo)
	# Guardar dónde cae Grukk para soltar ahí lo que robó.
	grukk.murio.connect(func(posicion): _posicion_grukk = posicion)
	await esperar_enemigos([grukk], "Derrota a Grukk")
	if not vigente(): return
	# Los duendes que queden sin su rey se dispersan.
	for enemigo in get_tree().get_nodes_in_group("enemigos"):
		if enemigo is Duende and enemigo.has_method("desvanecer_y_morir"):
			enemigo.desvanecer_y_morir()


func _botin_y_revelacion() -> void:
	await dialogo.reproducir([
		{"quien": GRUKK, "texto": "¡Ay, ay! ¡Basta! ¡Grukk se rinde! ¡Grukk habla!"},
		{"quien": GRUKK, "texto": "Se los llevaron a las Tierras Oscuras, por el paso de piedra negra. ¡Pero el Guardián de las Sombras vigila el paso!"},
		{"quien": ALDRIC, "texto": "Una criatura que el Lord despertó con magia negra. Nunca ha perdido un combate."},
		{"quien": yo, "texto": "Siempre hay una primera vez."},
		{"quien": GRUKK, "texto": "¡Locos! ¡Tomen la armadura del cuartel, pero dejen ir a Grukk!"},
	])
	if not vigente(): return
	if is_instance_valid(_grukk):
		_grukk.huir(_posicion_grukk + Vector2(-700, 250))
	var armadura = soltar_botin("armadura_cuero", _posicion_grukk)
	objetivo.mostrar("Recoge la armadura (Enter o botón de mano)")
	await esperar_recoger(armadura)
	if not vigente(): return
	objetivo.mostrar("Equípala desde la mochila cuando quieras")
	await esperar(2.5)
	if not vigente(): return
	# Tomás deja su casa (y su tienda) para despedirlos en el campamento.
	if is_instance_valid(_tomas):
		_tomas.queue_free()
	var monje = crear_monje(POS_CAMPAMENTO + Vector2(220, -60))
	await dialogo.reproducir([
		{"quien": TOMAS, "texto": "Yo cuidaré lo que queda de la capilla. Cuando vuelvan, la campana estará sonando."},
		{"quien": ALDRIC, "texto": "El paso de piedra negra está a un día de marcha. Si salimos ahora, aún podemos alcanzarlos."},
		{"quien": yo, "texto": "Entonces no perdamos tiempo. Nadie se queda atrás."},
	])
	if not vigente(): return
	monje.queue_free()
