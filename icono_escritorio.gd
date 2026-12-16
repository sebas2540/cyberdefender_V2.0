class_name IconoEscritorio
extends Button
## Icono del escritorio: imagen del programa (recursos/iconos), nombre e insignia de avisos.
## Si no hay imagen para ese nombre, usa la baldosa de color con el símbolo.

const IMAGENES := {
	"Correo": preload("res://recursos/iconos/correo.png"),
	"Turno": preload("res://recursos/iconos/turno.png"),
	"Escáner": preload("res://recursos/iconos/escaner.png"),
	"Tienda": preload("res://recursos/iconos/tienda.png"),
	"Logros": preload("res://recursos/iconos/logros.png"),
	"Guía": preload("res://recursos/iconos/guia.png"),
	"Opciones": preload("res://recursos/iconos/opciones.png"),
}

var _baldosa: PanelContainer
var _insignia: PanelContainer
var _lbl_insignia: Label
var _valor := 0


func configurar(simbolo: String, nombre: String, color: Color) -> void:
	custom_minimum_size = Vector2(92, 92)
	focus_mode = Control.FOCUS_NONE
	tooltip_text = nombre
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", Tema.caja(Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.22), 10, 1))
	add_theme_stylebox_override("pressed", Tema.caja(Color(1, 1, 1, 0.18), Color(1, 1, 1, 0.3), 10, 1))
	add_theme_stylebox_override("hover_pressed", Tema.caja(Color(1, 1, 1, 0.18), Color(1, 1, 1, 0.3), 10, 1))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 5)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if IMAGENES.has(nombre):
		var img := TextureRect.new()
		img.texture = IMAGENES[nombre]
		img.custom_minimum_size = Vector2(58, 58)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		img.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(img)
	else:
		_baldosa = PanelContainer.new()
		_baldosa.custom_minimum_size = Vector2(54, 54)
		_baldosa.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_baldosa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_baldosa.add_theme_stylebox_override("panel", Tema.caja(color.darkened(0.6), color, 0, 1, 0, 0))
		col.add_child(_baldosa)
		var s := Label.new()
		s.text = simbolo
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		s.add_theme_font_size_override("font_size", 26)
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_baldosa.add_child(s)

	var n := Label.new()
	n.text = nombre
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.add_theme_font_size_override("font_size", 13)
	n.add_theme_color_override("font_color", Color.WHITE)
	n.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	n.add_theme_constant_override("outline_size", 4)
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(n)

	_insignia = PanelContainer.new()
	_insignia.add_theme_stylebox_override("panel", Tema.caja(Tema.PELIGRO, Color.WHITE, 10, 1, 6, 0))
	_insignia.position = Vector2(62, 4)
	_insignia.visible = false
	_insignia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_insignia)
	_lbl_insignia = Label.new()
	_lbl_insignia.add_theme_font_override("font", Tema.negrita())
	_lbl_insignia.add_theme_font_size_override("font_size", 12)
	_lbl_insignia.add_theme_color_override("font_color", Color.WHITE)
	_lbl_insignia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insignia.add_child(_lbl_insignia)

	Fx.efecto_hover(self, 1.07)


func fijar_insignia(n: int) -> void:
	var antes := _valor
	_valor = n
	_insignia.visible = n > 0
	_lbl_insignia.text = "!" if n >= 99 else str(n)
	if n > antes and is_inside_tree():
		Fx.pulso(_insignia, 1.5)


func fijar_insignia_texto(t: String) -> void:
	_insignia.visible = t != ""
	_lbl_insignia.text = t


func rebotar() -> void:
	if not Fx.animaciones():
		return
	pivot_offset = size / 2.0
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	for i in 2:
		tw.tween_property(self, "position:y", position.y - 10.0, 0.12)
		tw.tween_property(self, "position:y", position.y, 0.14)
