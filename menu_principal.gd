extends Control
## Menú principal: fondo animado, logo, título con efecto glitch, entrada escalonada
## de botones y consejos de seguridad que van rotando.
## La lógica de los botones vive en opciones_menu.gd (nodo OpcionesMenu).

const CONSEJOS := [
	"Pasa el cursor sobre un enlace antes de hacer clic: verás su destino real.",
	"Un archivo «.pdf.exe» no es un PDF: es un programa disfrazado.",
	"Si un correo mete prisa o pide secreto, verifica por otro canal.",
	"Tu banco nunca te pedirá tu contraseña por correo.",
	"Las macros (.docm, .xlsm) pueden ejecutar código al abrir el archivo.",
	"Un dominio parecido no es el mismo dominio: empresa-1ocal ≠ empresa.local.",
	"Reportar todo sin mirar también es un error: aprende a reconocer lo legítimo.",
	"El código que te llega al móvil es solo tuyo: no se lo dictes a nadie.",
]


## Escudo con candado y anillos que giran.
class Logo extends Control:
	var _t := 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(130, 130)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	func _process(d: float) -> void:
		_t += d
		queue_redraw()

	func _draw() -> void:
		var c := size / 2.0
		var latido := 1.0 + sin(_t * 2.0) * 0.04
		for i in 3:
			var a0 := _t * (0.8 + i * 0.45) + i * 2.0
			draw_arc(c, 56.0 + i * 6.0, a0, a0 + 2.3, 32, Color(Tema.ACENTO, 0.55 - i * 0.15), 2.0, true)
		for i in 5:
			draw_circle(c, 44.0 - i * 6.0, Color(Tema.ACENTO, 0.03))
		var pts := Tema.puntos_escudo(c, 36.0 * latido)
		draw_colored_polygon(pts, Color(Tema.ACENTO, 0.14))
		var cerrado := pts.duplicate()
		cerrado.append(pts[0])
		draw_polyline(cerrado, Tema.ACENTO, 3.0, true)
		draw_rect(Rect2(c + Vector2(-11.0, -1.0), Vector2(22.0, 17.0)), Tema.ACENTO)
		draw_arc(c + Vector2(0.0, -2.0), 8.0, PI, TAU, 16, Tema.ACENTO, 3.0, true)
		draw_circle(c + Vector2(0.0, 7.0), 2.5, Tema.FONDO)


## Título dibujado con brillo y separación de color (efecto glitch) de vez en cuando.
class TituloGlitch extends Control:
	const TEXTO := "CYBERDEFENDER"
	const TAM := 66
	var _glitch := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	func _ready() -> void:
		var f := Tema.negrita()
		custom_minimum_size = f.get_string_size(TEXTO, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM) + Vector2(30, 14)

	func _process(d: float) -> void:
		if _glitch > 0.0:
			_glitch -= d
		elif randf() < d * 0.4 and Fx.animaciones():
			_glitch = randf_range(0.08, 0.25)
		queue_redraw()

	func _draw() -> void:
		var f := Tema.negrita()
		var base := Vector2(15.0, f.get_ascent(TAM) + 4.0)
		draw_string_outline(f, base, TEXTO, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, 16, Color(Tema.ACENTO, 0.12))
		if _glitch > 0.0:
			var off := randf_range(3.0, 8.0)
			draw_string(f, base + Vector2(-off, 0), TEXTO, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, Color(1, 0.2, 0.45, 0.75))
			draw_string(f, base + Vector2(off, 1), TEXTO, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, Color(0.2, 0.9, 1, 0.75))
		draw_string(f, base, TEXTO, HORIZONTAL_ALIGNMENT_LEFT, -1, TAM, Color(0.93, 0.98, 1.0))
		if _glitch > 0.0:
			var y := randf() * size.y
			draw_rect(Rect2(0, y, size.x, randf_range(3.0, 9.0)), Color(Tema.FONDO, 0.9))


@onready var _columna: VBoxContainer = $Centrador/Columna
@onready var _opciones: VBoxContainer = $Centrador/Columna/OpcionesMenu
@onready var _info: Label = $Centrador/Columna/InfoGuardado
@onready var _pie: Label = $Pie

var _indice_consejo := 0


func _ready() -> void:
	var logo := Logo.new()
	_columna.add_child(logo)
	_columna.move_child(logo, 0)
	var titulo := TituloGlitch.new()
	_columna.add_child(titulo)
	_columna.move_child(titulo, 1)
	var sub := Label.new()
	sub.text = "Simulador de ciberseguridad  ·  Técnico de guardia"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(Tema.ACENTO, 0.85))
	_columna.add_child(sub)
	_columna.move_child(sub, 2)
	var hueco := Control.new()
	hueco.custom_minimum_size = Vector2(0, 8)
	_columna.add_child(hueco)
	_columna.move_child(hueco, 3)

	_info.text = Estado.resumen_guardado()
	_info.theme_type_variation = "Suave"
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_pie.theme_type_variation = "Suave"
	_indice_consejo = randi() % CONSEJOS.size()
	_pie.text = "💡 " + CONSEJOS[_indice_consejo]

	for b in _opciones.get_children():
		if b is Button:
			b.theme_type_variation = "BotonMenu"
			Fx.efecto_hover(b, 1.04)

	Fx.aparecer(logo, 0.6, 0.6)
	Fx.aparecer(titulo, 0.5, 0.85, 0.15)
	Fx.aparecer(sub, 0.4, 0.95, 0.3)
	_entrada_botones()

	var temporizador := Timer.new()
	temporizador.wait_time = 7.0
	temporizador.autostart = true
	temporizador.timeout.connect(_siguiente_consejo)
	add_child(temporizador)


func _entrada_botones() -> void:
	for b in _opciones.get_children():
		if b is Control:
			(b as Control).modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	var i := 0
	for hijo in _opciones.get_children():
		var b := hijo as Control
		if b == null:
			continue
		if not Fx.animaciones():
			b.modulate.a = 1.0
			continue
		var x0 := b.position.x
		b.position.x = x0 - 60.0
		var tw := b.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "position:x", x0, 0.4).set_delay(0.35 + i * 0.07)
		tw.tween_property(b, "modulate:a", 1.0, 0.3).set_delay(0.35 + i * 0.07)
		i += 1


func _siguiente_consejo() -> void:
	_indice_consejo = (_indice_consejo + 1) % CONSEJOS.size()
	var tw := create_tween()
	tw.tween_property(_pie, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): _pie.text = "💡 " + CONSEJOS[_indice_consejo])
	tw.tween_property(_pie, "modulate:a", 1.0, 0.4)
