class_name Avatar
extends Control
## Círculo con las iniciales del remitente. El color sale del nombre, así cada
## remitente tiene siempre el mismo.

var nombre := "":
	set(v):
		nombre = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(46, 46)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := minf(size.x, size.y) / 2.0
	var c := size / 2.0
	var tono := float(absi(nombre.hash()) % 360) / 360.0
	draw_circle(c, r, Color.from_hsv(tono, 0.5, 0.62))
	draw_arc(c, r - 1.0, 0.0, TAU, 32, Color(1, 1, 1, 0.35), 1.5, true)
	var ini := _iniciales()
	var f := Tema.negrita()
	var fs := int(r * 0.8)
	var ancho := f.get_string_size(ini, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var y := c.y + (f.get_ascent(fs) - f.get_descent(fs)) / 2.0
	draw_string(f, Vector2(c.x - ancho / 2.0, y), ini, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)


func _iniciales() -> String:
	var partes := nombre.replace("(", " ").split(" ", false)
	var s := ""
	for p: String in partes:
		if s.length() >= 2:
			break
		var ch := p.substr(0, 1)
		if ch == ch.to_upper() and ch != ch.to_lower():
			s += ch
	if s == "":
		s = nombre.substr(0, 1).to_upper()
	return s
