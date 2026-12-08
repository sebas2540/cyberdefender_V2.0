class_name FondoCyber
extends Control
## Fondo animado: rejilla en perspectiva, lluvia de código, barrido y líneas de monitor.
## Lo usan el menú, la pantalla de inicio de turno, los incidentes y la evaluación final.

const CARACTERES := "01<>/{}[]#$%&*+=ABCDEF0123456789"
const PASO := 22.0
const ALTO_LETRA := 18.0

@export var color_base := Tema.ACENTO
@export var color_fondo := Color(0.02, 0.03, 0.07)
@export var densidad := 1.0
@export var velocidad := 1.0

var _cols: Array = []
var _t := 0.0
var _fuente: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fuente = Tema.mono()
	resized.connect(_crear_columnas)
	_crear_columnas()


func _crear_columnas() -> void:
	_cols.clear()
	var n := int(size.x / PASO * densidad * 0.5)
	for i in n:
		_cols.append(_nueva_columna(randf_range(-size.y, size.y)))


func _nueva_columna(y: float) -> Dictionary:
	var largo := randi_range(6, 16)
	var txt := ""
	for _i in largo:
		txt += CARACTERES[randi() % CARACTERES.length()]
	return {
		"x": snappedf(randf_range(0.0, maxf(size.x, 1.0)), PASO),
		"y": y,
		"v": randf_range(60.0, 170.0),
		"txt": txt,
		"a": randf_range(0.25, 0.8),
	}


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta * velocidad
	for i in _cols.size():
		var c: Dictionary = _cols[i]
		c["y"] = float(c["y"]) + float(c["v"]) * delta * velocidad
		var txt: String = c["txt"]
		if float(c["y"]) - txt.length() * ALTO_LETRA > size.y:
			_cols[i] = _nueva_columna(randf_range(-300.0, -40.0))
		elif randf() < 0.03:
			var k := randi() % txt.length()
			c["txt"] = txt.substr(0, k) + CARACTERES[randi() % CARACTERES.length()] + txt.substr(k + 1)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), color_fondo)

	# Resplandor central.
	var centro := Vector2(size.x * 0.5, size.y * 0.42)
	for i in 6:
		draw_circle(centro, size.y * (0.78 - i * 0.11), Color(color_base, 0.02))

	# Rejilla en perspectiva que avanza hacia el jugador.
	var horizonte := size.y * 0.6
	var fase := fmod(_t * 0.6, 1.0)
	for i in 14:
		var k := (float(i) + fase) / 14.0
		var y := horizonte + (size.y - horizonte) * k * k
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(color_base, 0.04 + 0.2 * k), 1.0)
	var fuga := Vector2(size.x * 0.5, horizonte)
	for i in range(-12, 13):
		draw_line(fuga, Vector2(size.x * 0.5 + i * size.x * 0.09, size.y), Color(color_base, 0.13), 1.0)
	draw_line(Vector2(0, horizonte), Vector2(size.x, horizonte), Color(color_base, 0.35), 2.0)

	# Lluvia de código.
	for c in _cols:
		var s: String = c["txt"]
		var a: float = c["a"]
		var x: float = c["x"]
		for j in s.length():
			var y: float = float(c["y"]) - j * ALTO_LETRA
			if y < -20.0 or y > size.y + 20.0:
				continue
			var col := Color(color_base, a * 0.55 * (1.0 - float(j) / s.length()))
			if j == 0:
				col = Color(1, 1, 1, a * 0.85)
			draw_char(_fuente, Vector2(x, y), s[j], 15, col)

	# Barrido de luz.
	var yb := fmod(_t * 110.0, size.y + 200.0) - 100.0
	draw_rect(Rect2(0, yb, size.x, 70), Color(color_base, 0.025))

	# Líneas de monitor.
	var yl := 0.0
	while yl < size.y:
		draw_rect(Rect2(0, yl, size.x, 1), Color(0, 0, 0, 0.16))
		yl += 3.0

	# Viñeta.
	for i in 10:
		var g := 6.0 * (10 - i)
		var a2 := 0.035
		draw_rect(Rect2(0, 0, size.x, g), Color(0, 0, 0, a2))
		draw_rect(Rect2(0, size.y - g, size.x, g), Color(0, 0, 0, a2))
		draw_rect(Rect2(0, 0, g, size.y), Color(0, 0, 0, a2))
		draw_rect(Rect2(size.x - g, 0, g, size.y), Color(0, 0, 0, a2))
