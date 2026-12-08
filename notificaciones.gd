class_name Notificaciones
extends Control
## Pila de avisos que entran por la derecha, sobre la barra de tareas, y se van solos.
## Se usa con Fx.notificar(titulo, texto, icono, color).

const MAXIMO := 4
const MARGEN_INFERIOR := 60.0

var _activas: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_reordenar.bind(false))


func mostrar(titulo: String, texto: String = "", icono: String = "ℹ",
		color: Color = Tema.ACENTO, dur: float = 3.8) -> void:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var est := Tema.caja(Color(Tema.PANEL_2, 0.97), color, 8, 0, 12, 10)
	est.border_width_left = 4
	est.shadow_color = Color(0, 0, 0, 0.45)
	est.shadow_size = 12
	p.add_theme_stylebox_override("panel", est)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(fila)
	var ico := Label.new()
	ico.text = icono
	ico.add_theme_font_size_override("font_size", 24)
	ico.add_theme_color_override("font_color", color)
	ico.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fila.add_child(ico)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(col)
	var t := Label.new()
	t.text = titulo
	t.theme_type_variation = "Titulo"
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", color)
	col.add_child(t)
	if texto != "":
		var d := Label.new()
		d.text = texto
		d.theme_type_variation = "Suave"
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(260, 0)
		col.add_child(d)

	add_child(p)
	p.reset_size()
	p.position = Vector2(size.x + 20.0, size.y - MARGEN_INFERIOR - p.size.y)
	p.resized.connect(_reordenar.bind(true))
	_activas.push_front(p)
	while _activas.size() > MAXIMO:
		_salir(_activas.pop_back())
	_reordenar(true)
	get_tree().create_timer(dur).timeout.connect(_expirar.bind(p))


func _expirar(p) -> void:
	# Sin tipo: el aviso puede haberse liberado ya (si lo expulsó uno más nuevo).
	if not is_instance_valid(p) or not _activas.has(p):
		return
	_activas.erase(p)
	_salir(p)
	_reordenar(true)


func _salir(p) -> void:
	if not is_instance_valid(p) or (p as Control).is_queued_for_deletion():
		return
	var c := p as Control
	var tw := c.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(p, "position:x", size.x + 30.0, 0.25)
	tw.tween_property(p, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(p.queue_free)


func _reordenar(animar: bool) -> void:
	var y := size.y - MARGEN_INFERIOR
	for item in _activas:
		var c := item as Control
		if not is_instance_valid(c):
			continue
		y -= c.size.y
		var destino := Vector2(size.x - c.size.x - 14.0, y)
		if animar and Fx.animaciones():
			var tw := c.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(c, "position", destino, 0.3)
		else:
			c.position = destino
		y -= 8.0
