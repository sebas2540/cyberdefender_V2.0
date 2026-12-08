class_name FondoEscritorio
extends Control
## Fondo del escritorio: degradado, luces que flotan, ondas suaves, rejilla de puntos
## y un escudo como marca de agua. El color cambia según el fondo elegido en la Tienda.

var color := Tema.ACENTO.darkened(0.4):
	set(v):
		color = v
		queue_redraw()

var _orbes: Array = []
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 7:
		_orbes.append({
			"p": Vector2(randf(), randf()),
			"r": randf_range(140.0, 320.0),
			"v": Vector2(randf_range(-0.015, 0.015), randf_range(-0.012, 0.012)),
			"h": randf_range(-0.09, 0.09),
		})


func _process(delta: float) -> void:
	_t += delta
	if Fx.animaciones():
		for o in _orbes:
			var p: Vector2 = o["p"]
			var v: Vector2 = o["v"]
			p += v * delta
			if p.x < -0.1 or p.x > 1.1:
				v.x = -v.x
			if p.y < -0.1 or p.y > 1.1:
				v.y = -v.y
			o["p"] = p
			o["v"] = v
	queue_redraw()


func _draw() -> void:
	var arriba := color.darkened(0.68)
	var abajo := color.darkened(0.3)
	draw_polygon(
		PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([arriba, arriba, abajo, abajo]))

	# Luces suaves.
	for o in _orbes:
		var c := Color.from_hsv(fposmod(color.h + float(o["h"]), 1.0), clampf(color.s + 0.1, 0.0, 1.0), 1.0)
		var p: Vector2 = (o["p"] as Vector2) * size
		var r: float = o["r"]
		for i in 7:
			draw_circle(p, r * (1.0 - i * 0.13), Color(c, 0.022))

	# Rejilla de puntos.
	var punto := Color(1, 1, 1, 0.05)
	var y := 20.0
	while y < size.y:
		var x := 20.0
		while x < size.x:
			draw_rect(Rect2(x, y, 2, 2), punto)
			x += 40.0
		y += 40.0

	# Ondas.
	for k in 3:
		var pts := PackedVector2Array()
		for i in 49:
			var px := size.x * i / 48.0
			var py := size.y * (0.58 + 0.07 * k) + sin(px * 0.006 + _t * (0.35 + k * 0.15) + k) * 26.0
			pts.append(Vector2(px, py))
		draw_polyline(pts, Color(1, 1, 1, 0.045 + 0.02 * k), 2.0, true)

	# Marca de agua.
	var centro := Vector2(size.x * 0.58, size.y * 0.42)
	var escudo := Tema.puntos_escudo(centro, 110.0)
	draw_colored_polygon(escudo, Color(1, 1, 1, 0.025))
	var cerrado := escudo.duplicate()
	cerrado.append(escudo[0])
	draw_polyline(cerrado, Color(1, 1, 1, 0.07), 3.0, true)
	var f := Tema.negrita()
	var texto := "CyberOS"
	var ancho := f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	draw_string(f, Vector2(centro.x - ancho / 2.0, centro.y + 190.0), texto,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, 0.08))
