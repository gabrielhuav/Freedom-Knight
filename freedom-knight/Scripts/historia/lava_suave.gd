## ============================================================
##  lava_suave.gd — Freedom Knight (Modo Historia)
##  Reemplaza la lava en cuadros de un TileMapLayer por lava
##  dibujada con shader (bordes orgánicos, flujo animado, orilla
##  quemada y resplandor). No modifica la escena del mapa: las
##  celdas de lava se cambian por roca solo en esta instancia.
## ============================================================
class_name LavaSuave
extends Node2D

const SHADER: Shader = preload("res://Scripts/historia/lava_suave.gdshader")
## Píxeles de máscara por celda (más = curvas más suaves).
const SUBDIVISION: int = 4

var _sprite: Sprite2D


## `capa`: TileMapLayer con la lava. `fuente_lava`: id de la fuente del
## tileset que es lava. `roca`: Callable(celda: Vector2i) -> [fuente, atlas]
## con la roca que la sustituye.
func construir(capa: TileMapLayer, fuente_lava: int, roca: Callable) -> void:
	var usadas: Rect2i = capa.get_used_rect()
	var lava := {}
	for celda in capa.get_used_cells_by_id(fuente_lava):
		lava[celda] = true
	if lava.is_empty():
		return

	# Pozas = celdas que forman parte de algún bloque 2x2 de lava.
	# El resto (líneas de una celda) son grietas.
	var poza := {}
	for celda in lava:
		for dx in [-1, 0]:
			for dy in [-1, 0]:
				var o = celda + Vector2i(dx, dy)
				if lava.has(o) and lava.has(o + Vector2i(1, 0)) and lava.has(o + Vector2i(0, 1)) and lava.has(o + Vector2i(1, 1)):
					poza[celda] = true

	_quitar_pozas_pequenas(poza, 12)

	# Máscara a una celda por píxel (con 2 celdas de margen).
	var margen := 2
	var w = usadas.size.x + margen * 2
	var h = usadas.size.y + margen * 2
	var base := Image.create(w, h, false, Image.FORMAT_RGBA8)
	base.fill(Color(0, 0, 0, 1))
	for celda in lava:
		var p = celda - usadas.position + Vector2i(margen, margen)
		var es_poza = poza.has(celda)
		base.set_pixelv(p, Color(1.0 if es_poza else 0.0, 0.0 if es_poza else 1.0, 1.0, 1.0))
	# Bordes del mapa: la lava que toca el borde sigue más allá del margen.
	_extender_bordes(base, margen)
	# Las pozas se desenfocan para que el borde tenga una pendiente suave
	# (el ruido del shader lo deforma y deja de verse rectangular).
	_desenfocar_rojo(base, 3)

	# Suavizado: ampliar con interpolación cúbica da curvas en lugar de escalones.
	var mascara: Image = base.duplicate()
	mascara.resize(w * SUBDIVISION, h * SUBDIVISION, Image.INTERPOLATE_CUBIC)
	# Resplandor: versión muy desenfocada (reducir y volver a ampliar).
	var halo: Image = base.duplicate()
	halo.resize(maxi(1, w / 3), maxi(1, h / 3), Image.INTERPOLATE_BILINEAR)
	halo.resize(w * SUBDIVISION, h * SUBDIVISION, Image.INTERPOLATE_CUBIC)

	# Quitar los cuadros de lava del mapa (solo en esta instancia).
	for celda in lava:
		var r: Array = roca.call(celda)
		capa.set_cell(celda, r[0], r[1])

	var tam_celda: Vector2 = Vector2(capa.tile_set.tile_size)
	var escala: Vector2 = capa.global_transform.get_scale()
	var origen: Vector2 = capa.to_global(capa.map_to_local(usadas.position - Vector2i(margen, margen)) - tam_celda / 2.0)
	var tam_mundo: Vector2 = Vector2(w, h) * tam_celda * escala

	_sprite = Sprite2D.new()
	_sprite.texture = ImageTexture.create_from_image(mascara)
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sprite.scale = tam_mundo / Vector2(mascara.get_size())
	var material_lava = ShaderMaterial.new()
	material_lava.shader = SHADER
	material_lava.set_shader_parameter("mascara", _sprite.texture)
	material_lava.set_shader_parameter("resplandor", ImageTexture.create_from_image(halo))
	material_lava.set_shader_parameter("tam_mundo", tam_mundo)
	_sprite.material = material_lava
	add_child(_sprite)
	global_position = origen
	z_index = capa.z_index
	z_as_relative = false


## Las pozas de pocas celdas se ven mejor como parte de la grieta.
func _quitar_pozas_pequenas(poza: Dictionary, minimo: int) -> void:
	var vistos := {}
	for inicio in poza.keys():
		if vistos.has(inicio):
			continue
		var grupo: Array = [inicio]
		vistos[inicio] = true
		var i := 0
		while i < grupo.size():
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var v = grupo[i] + d
				if poza.has(v) and not vistos.has(v):
					vistos[v] = true
					grupo.append(v)
			i += 1
		if grupo.size() < minimo:
			for celda in grupo:
				poza.erase(celda)


## Desenfoque de caja 3x3 sobre el canal rojo, `pasadas` veces.
func _desenfocar_rojo(img: Image, pasadas: int) -> void:
	var w = img.get_width()
	var h = img.get_height()
	var valores := PackedFloat32Array()
	valores.resize(w * h)
	for y in h:
		for x in w:
			valores[y * w + x] = img.get_pixel(x, y).r
	for _p in pasadas:
		var nuevo := PackedFloat32Array()
		nuevo.resize(w * h)
		for y in h:
			for x in w:
				var suma := 0.0
				for dy in range(-1, 2):
					var yy = clampi(y + dy, 0, h - 1)
					for dx in range(-1, 2):
						suma += valores[yy * w + clampi(x + dx, 0, w - 1)]
				nuevo[y * w + x] = suma / 9.0
		valores = nuevo
	for y in h:
		for x in w:
			var c = img.get_pixel(x, y)
			c.r = valores[y * w + x]
			img.set_pixel(x, y, c)


## Copia la fila/columna exterior de celdas hacia el margen.
func _extender_bordes(img: Image, margen: int) -> void:
	var w = img.get_width()
	var h = img.get_height()
	for y in h:
		for i in margen:
			img.set_pixel(i, y, img.get_pixel(margen, y))
			img.set_pixel(w - 1 - i, y, img.get_pixel(w - 1 - margen, y))
	for x in w:
		for i in margen:
			img.set_pixel(x, i, img.get_pixel(x, margen))
			img.set_pixel(x, h - 1 - i, img.get_pixel(x, h - 1 - margen))
