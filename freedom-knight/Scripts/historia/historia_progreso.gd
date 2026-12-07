## ============================================================
##  historia_progreso.gd — Freedom Knight (Modo Historia)
##  Guarda en qué capítulo va el jugador y el estado del caballero
##  (nivel, experiencia, fuerza y equipo) para conservarlo entre
##  capítulos. Usa su propio archivo para no mezclarse con las
##  partidas del modo Arcade.
## ============================================================
class_name HistoriaProgreso
extends RefCounted

const RUTA: String = "user://historia.cfg"
const SECCION: String = "historia"

const CAPITULOS: Dictionary = {
	1: {"titulo": "La aldea en ruinas", "escena": "res://Scenes/Mapa/1.tscn"},
	2: {"titulo": "Las Tierras Oscuras", "escena": "res://Scenes/Historia/capitulo_2.tscn"},
	3: {"titulo": "Las Tierras de Fuego", "escena": "res://Scenes/Historia/capitulo_3.tscn"},
}
const ULTIMO_CAPITULO: int = 3


static func _abrir() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(RUTA) # Si no existe, se queda vacío.
	return cfg


## Capítulo en el que va el jugador. 1 si nunca ha jugado.
## ULTIMO_CAPITULO + 1 significa que terminó la historia disponible.
static func capitulo_guardado() -> int:
	var cap = _abrir().get_value(SECCION, "capitulo", 1)
	return clampi(int(cap), 1, ULTIMO_CAPITULO + 1)


static func historia_completada() -> bool:
	return capitulo_guardado() > ULTIMO_CAPITULO


## También cuenta el capítulo 1 una vez empezado: su punto de control guarda
## al caballero. `reiniciar()` lo deja vacío hasta que el capítulo empieza.
static func hay_progreso() -> bool:
	return capitulo_guardado() > 1 or not datos_jugador().is_empty()


static func datos_jugador() -> Dictionary:
	var datos = _abrir().get_value(SECCION, "jugador", {})
	return datos if typeof(datos) == TYPE_DICTIONARY else {}


static func guardar(capitulo: int, jugador: Dictionary) -> void:
	var cfg := _abrir()
	cfg.set_value(SECCION, "capitulo", capitulo)
	cfg.set_value(SECCION, "jugador", jugador)
	var err = cfg.save(RUTA)
	if err != OK:
		push_warning("[Historia] No se pudo guardar el progreso (error %d)." % err)


static func reiniciar() -> void:
	guardar(1, {})


static func titulo_capitulo(capitulo: int) -> String:
	return CAPITULOS.get(capitulo, {}).get("titulo", "")


static func escena_capitulo(capitulo: int) -> String:
	return CAPITULOS.get(capitulo, {}).get("escena", "")


## Copia del estado del caballero que se conserva entre capítulos.
static func capturar_jugador(jugador: Node) -> Dictionary:
	if not is_instance_valid(jugador):
		return {}
	var datos := {
		"nivel": jugador.get("nivel"),
		"experiencia": jugador.get("experiencia"),
		"fuerza": jugador.get("fuerza"),
	}
	if jugador.has_method("obtener_estado_equipo"):
		datos["equipo"] = jugador.obtener_estado_equipo()
	return datos


static func aplicar_jugador(jugador: Node, datos: Dictionary) -> void:
	if not is_instance_valid(jugador) or datos.is_empty():
		return
	if datos.has("nivel"):
		jugador.set("nivel", max(1, int(datos["nivel"])))
	if datos.has("experiencia"):
		jugador.set("experiencia", max(0, int(datos["experiencia"])))
	if datos.has("fuerza"):
		jugador.set("fuerza", max(0, int(datos["fuerza"])))
	# Misma fórmula de velocidad que usa el caballero al subir de nivel.
	var nivel: int = jugador.get("nivel")
	if nivel > 1:
		jugador.set("speed", min(600.0, float(jugador.get("velocidad_base")) + nivel * 5.0))
	if datos.has("equipo") and typeof(datos["equipo"]) == TYPE_DICTIONARY and jugador.has_method("restaurar_estado_equipo"):
		jugador.restaurar_estado_equipo(datos["equipo"])
	elif jugador.has_method("_recalcular_estadisticas_equipo"):
		jugador._recalcular_estadisticas_equipo()
	if jugador.has_method("_actualizar_ui_nivel"):
		jugador._actualizar_ui_nivel()
