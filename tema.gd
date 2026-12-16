class_name Tema
## Paleta y tema visual global (estilo "CyberOS": cristal oscuro con acentos neón).
## Estado aplica crear() a la ventana raíz, así todo el juego comparte el mismo aspecto.
## Variaciones disponibles (theme_type_variation):
##   Botones: BotonAcento, BotonOk, BotonPeligro, BotonChip, BotonChipActivo, BotonMenu,
##            BotonTarea, BotonEnlace, BotonVentana, BotonCerrar
##   Etiquetas: Titulo, TituloGrande, Suave, Mono
##   Paneles: PanelTarjeta, PanelHundido

const FONDO := Color(0.039, 0.059, 0.110)
const PANEL := Color(0.067, 0.102, 0.180)
const PANEL_2 := Color(0.090, 0.137, 0.239)
const PANEL_3 := Color(0.118, 0.176, 0.302)
const BORDE := Color(0.169, 0.239, 0.388)
const ACENTO := Color(0.133, 0.827, 0.933)
const ACENTO_2 := Color(0.655, 0.545, 0.980)
const OK := Color(0.204, 0.827, 0.600)
const PELIGRO := Color(0.973, 0.443, 0.443)
const AVISO := Color(0.984, 0.749, 0.141)
const TEXTO := Color(0.886, 0.910, 0.941)
const TEXTO_SUAVE := Color(0.580, 0.639, 0.722)
const PISTA := Color(0.490, 0.827, 0.988)
const TRANSPARENTE := Color(0, 0, 0, 0)

static var _tema: Theme = null
static var _fuente: Font = null
static var _negrita: Font = null
static var _mono: Font = null


# ---------------- Fuentes del sistema (con respaldo para emojis y símbolos) ----------------
static func fuente() -> Font:
	if _fuente == null:
		_fuente = _sistema(["Segoe UI", "Inter", "Roboto", "Noto Sans", "Arial"], 400)
	return _fuente


static func negrita() -> Font:
	if _negrita == null:
		_negrita = _sistema(["Segoe UI", "Inter", "Roboto", "Noto Sans", "Arial"], 700)
	return _negrita


static func mono() -> Font:
	if _mono == null:
		_mono = _sistema(["Cascadia Mono", "Consolas", "JetBrains Mono", "Courier New", "monospace"], 400)
	return _mono


static func _sistema(nombres: Array, peso: int) -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(nombres)
	f.font_weight = peso
	var emoji := SystemFont.new()
	emoji.font_names = PackedStringArray(["Segoe UI Emoji", "Apple Color Emoji", "Noto Color Emoji"])
	var simbolos := SystemFont.new()
	simbolos.font_names = PackedStringArray(["Segoe UI Symbol", "Noto Sans Symbols 2", "DejaVu Sans"])
	var respaldo: Array[Font] = [emoji, simbolos]
	f.fallbacks = respaldo
	return f


# ---------------- Utilidades de estilo ----------------
## Estilo visual del juego: esquinas rectas y colores sólidos (sin transparencias).
## Un color semitransparente se convierte en el tono opaco equivalente sobre el panel.
static func solido(c: Color, base: Color = PANEL) -> Color:
	if c.a <= 0.001:
		return c                     # transparente a propósito (sin fondo / sin borde)
	if c.a >= 0.999:
		return Color(c, 1.0)
	var r := base.lerp(Color(c, 1.0), c.a)
	r.a = 1.0
	return r


## Caja con esquinas rectas y colores sólidos. "radio" se conserva por compatibilidad,
## pero ya no se usa: todas las esquinas del juego son rectas.
static func caja(fondo: Color, borde: Color = TRANSPARENTE, _radio: int = 0,
		ancho: int = 0, mh: float = 10.0, mv: float = 5.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = solido(fondo)
	s.border_color = solido(borde)
	s.set_border_width_all(ancho)
	s.set_corner_radius_all(0)
	s.anti_aliasing = false
	s.content_margin_left = mh
	s.content_margin_right = mh
	s.content_margin_top = mv
	s.content_margin_bottom = mv
	s.corner_detail = 6
	return s


static func vacia(mh: float = 10.0, mv: float = 5.0) -> StyleBoxEmpty:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = mh
	s.content_margin_right = mh
	s.content_margin_top = mv
	s.content_margin_bottom = mv
	return s


static func hex(c: Color) -> String:
	return c.to_html(false)


## Puntos de un escudo centrado en "c" (lo usan el logo y el fondo del escritorio).
static func puntos_escudo(c: Vector2, r: float) -> PackedVector2Array:
	var base := [Vector2(-1.0, -1.05), Vector2(0.0, -1.25), Vector2(1.0, -1.05), Vector2(1.0, -0.1),
		Vector2(0.62, 0.68), Vector2(0.0, 1.18), Vector2(-0.62, 0.68), Vector2(-1.0, -0.1)]
	var pts := PackedVector2Array()
	for p in base:
		pts.append(c + (p as Vector2) * r)
	return pts


# ---------------- Tema global ----------------
static func crear() -> Theme:
	if _tema != null:
		return _tema
	var t := Theme.new()
	t.default_font = fuente()
	t.default_font_size = 15

	# Textos
	t.set_color("font_color", "Label", TEXTO)
	t.set_color("default_color", "RichTextLabel", TEXTO)
	t.set_font("bold_font", "RichTextLabel", negrita())
	t.set_font("mono_font", "RichTextLabel", mono())
	t.set_constant("line_separation", "RichTextLabel", 3)

	t.set_type_variation("Titulo", "Label")
	t.set_font("font", "Titulo", negrita())
	t.set_font_size("font_size", "Titulo", 19)
	t.set_type_variation("TituloGrande", "Label")
	t.set_font("font", "TituloGrande", negrita())
	t.set_font_size("font_size", "TituloGrande", 28)
	t.set_type_variation("Suave", "Label")
	t.set_color("font_color", "Suave", TEXTO_SUAVE)
	t.set_font_size("font_size", "Suave", 13)
	t.set_type_variation("Mono", "Label")
	t.set_font("font", "Mono", mono())
	t.set_color("font_color", "Mono", PISTA)
	t.set_font_size("font_size", "Mono", 14)

	# Botones
	_boton(t, "Button", PANEL_3, BORDE, 6, TEXTO)
	_boton(t, "BotonAcento", Color(0.05, 0.36, 0.42), ACENTO, 6, Color.WHITE)
	_boton(t, "BotonOk", Color(0.06, 0.30, 0.22), OK, 6, Color.WHITE)
	_boton(t, "BotonPeligro", Color(0.38, 0.10, 0.12), PELIGRO, 6, Color.WHITE)
	_boton(t, "BotonChip", PANEL_2, BORDE, 14, TEXTO, 12.0, 4.0)
	_boton(t, "BotonChipActivo", Color(0.05, 0.30, 0.36), ACENTO, 14, Color.WHITE, 12.0, 4.0)
	_boton(t, "BotonMenu", Color(PANEL_2, 0.85), BORDE, 10, TEXTO, 18.0, 10.0)
	t.set_font_size("font_size", "BotonMenu", 20)
	t.set_stylebox("focus", "BotonMenu", caja(TRANSPARENTE, ACENTO, 10, 2))
	_boton(t, "BotonTarea", Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.08), 6, TEXTO, 10.0, 4.0)
	t.set_stylebox("pressed", "BotonTarea", caja(Color(ACENTO, 0.22), ACENTO, 6, 1, 10.0, 4.0))
	t.set_stylebox("hover_pressed", "BotonTarea", caja(Color(ACENTO, 0.30), ACENTO, 6, 1, 10.0, 4.0))

	t.set_type_variation("BotonEnlace", "Button")
	for e in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		t.set_stylebox(e, "BotonEnlace", vacia(0, 2))
	t.set_color("font_color", "BotonEnlace", PISTA)
	t.set_color("font_hover_color", "BotonEnlace", ACENTO)
	t.set_color("font_pressed_color", "BotonEnlace", Color.WHITE)
	t.set_color("font_disabled_color", "BotonEnlace", Color(PISTA, 0.5))

	t.set_type_variation("BotonVentana", "Button")
	t.set_stylebox("normal", "BotonVentana", vacia(8, 2))
	t.set_stylebox("hover", "BotonVentana", caja(PANEL_3, TRANSPARENTE, 5, 0, 8, 2))
	t.set_stylebox("pressed", "BotonVentana", caja(BORDE, TRANSPARENTE, 5, 0, 8, 2))
	t.set_stylebox("focus", "BotonVentana", StyleBoxEmpty.new())
	t.set_color("font_color", "BotonVentana", TEXTO_SUAVE)
	t.set_color("font_hover_color", "BotonVentana", Color.WHITE)

	t.set_type_variation("BotonCerrar", "Button")
	t.set_stylebox("normal", "BotonCerrar", vacia(8, 2))
	t.set_stylebox("hover", "BotonCerrar", caja(PELIGRO.darkened(0.25), TRANSPARENTE, 5, 0, 8, 2))
	t.set_stylebox("pressed", "BotonCerrar", caja(PELIGRO.darkened(0.45), TRANSPARENTE, 5, 0, 8, 2))
	t.set_stylebox("focus", "BotonCerrar", StyleBoxEmpty.new())
	t.set_color("font_color", "BotonCerrar", TEXTO_SUAVE)
	t.set_color("font_hover_color", "BotonCerrar", Color.WHITE)

	for tipo in ["CheckBox", "CheckButton"]:
		for e in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			t.set_stylebox(e, tipo, vacia(4, 4))
		t.set_color("font_color", tipo, TEXTO)
		t.set_color("font_hover_color", tipo, Color.WHITE)
		t.set_color("font_pressed_color", tipo, TEXTO)
		t.set_color("font_hover_pressed_color", tipo, Color.WHITE)
		t.set_color("font_focus_color", tipo, TEXTO)
		t.set_color("font_disabled_color", tipo, Color(TEXTO_SUAVE, 0.5))

	# Menús emergentes y tooltips
	t.set_stylebox("panel", "PopupMenu", caja(PANEL_2, BORDE, 8, 1, 6, 6))
	t.set_stylebox("hover", "PopupMenu", caja(Color(ACENTO, 0.2), TRANSPARENTE, 4, 0))
	var sep := StyleBoxLine.new()
	sep.color = BORDE
	sep.thickness = 1
	t.set_stylebox("separator", "PopupMenu", sep)
	t.set_color("font_color", "PopupMenu", TEXTO)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_color("font_disabled_color", "PopupMenu", Color(TEXTO_SUAVE, 0.5))
	t.set_constant("v_separation", "PopupMenu", 8)
	t.set_stylebox("panel", "TooltipPanel", caja(PANEL_2, ACENTO, 6, 1, 8, 6))
	t.set_color("font_color", "TooltipLabel", TEXTO)

	# Listas
	t.set_stylebox("panel", "ItemList", caja(Color(0.05, 0.08, 0.15), BORDE, 6, 1, 4, 4))
	t.set_stylebox("focus", "ItemList", StyleBoxEmpty.new())
	t.set_stylebox("selected", "ItemList", caja(Color(ACENTO, 0.18), Color(ACENTO, 0.6), 4, 1))
	t.set_stylebox("selected_focus", "ItemList", caja(Color(ACENTO, 0.18), Color(ACENTO, 0.6), 4, 1))
	t.set_stylebox("hovered", "ItemList", caja(Color(1, 1, 1, 0.05), TRANSPARENTE, 4, 0))
	t.set_stylebox("hovered_selected", "ItemList", caja(Color(ACENTO, 0.24), Color(ACENTO, 0.7), 4, 1))
	t.set_stylebox("hovered_selected_focus", "ItemList", caja(Color(ACENTO, 0.24), Color(ACENTO, 0.7), 4, 1))
	t.set_stylebox("cursor", "ItemList", StyleBoxEmpty.new())
	t.set_stylebox("cursor_unfocused", "ItemList", StyleBoxEmpty.new())
	t.set_color("font_color", "ItemList", TEXTO)
	t.set_color("font_hovered_color", "ItemList", Color.WHITE)
	t.set_color("font_selected_color", "ItemList", Color.WHITE)
	t.set_color("font_hovered_selected_color", "ItemList", Color.WHITE)
	t.set_color("guide_color", "ItemList", TRANSPARENTE)
	t.set_constant("v_separation", "ItemList", 10)
	t.set_constant("h_separation", "ItemList", 6)

	# Barras, deslizadores y scroll
	t.set_stylebox("background", "ProgressBar", caja(Color(0.03, 0.05, 0.10), BORDE, 4, 1, 0, 0))
	t.set_stylebox("fill", "ProgressBar", caja(ACENTO, TRANSPARENTE, 4, 0, 0, 0))
	t.set_color("font_color", "ProgressBar", TEXTO)
	t.set_stylebox("slider", "HSlider", caja(PANEL_3, BORDE, 4, 1, 0, 3))
	t.set_stylebox("grabber_area", "HSlider", caja(ACENTO, TRANSPARENTE, 4, 0, 0, 3))
	t.set_stylebox("grabber_area_highlight", "HSlider", caja(ACENTO.lightened(0.2), TRANSPARENTE, 4, 0, 0, 3))
	for tipo in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", tipo, caja(Color(0, 0, 0, 0.2), TRANSPARENTE, 5, 0, 4, 4))
		t.set_stylebox("scroll_focus", tipo, caja(Color(0, 0, 0, 0.2), TRANSPARENTE, 5, 0, 4, 4))
		t.set_stylebox("grabber", tipo, caja(BORDE, TRANSPARENTE, 5, 0, 4, 4))
		t.set_stylebox("grabber_highlight", tipo, caja(ACENTO.darkened(0.35), TRANSPARENTE, 5, 0, 4, 4))
		t.set_stylebox("grabber_pressed", tipo, caja(ACENTO, TRANSPARENTE, 5, 0, 4, 4))

	# Paneles
	t.set_stylebox("panel", "PanelContainer", caja(PANEL_2, BORDE, 8, 1))
	t.set_stylebox("panel", "Panel", caja(PANEL_2, BORDE, 8, 1))
	t.set_type_variation("PanelTarjeta", "PanelContainer")
	t.set_stylebox("panel", "PanelTarjeta", caja(PANEL_2, BORDE, 8, 1, 12, 10))
	t.set_type_variation("PanelHundido", "PanelContainer")
	t.set_stylebox("panel", "PanelHundido", caja(Color(0.05, 0.08, 0.15), BORDE, 6, 1, 14, 12))

	var linea_h := StyleBoxLine.new()
	linea_h.color = BORDE
	linea_h.thickness = 1
	t.set_stylebox("separator", "HSeparator", linea_h)
	t.set_constant("separation", "HSeparator", 10)
	var linea_v := StyleBoxLine.new()
	linea_v.color = Color(1, 1, 1, 0.12)
	linea_v.thickness = 1
	linea_v.vertical = true
	t.set_stylebox("separator", "VSeparator", linea_v)

	t.set_stylebox("normal", "LineEdit", caja(Color(0.05, 0.08, 0.15), BORDE, 6, 1, 8, 6))
	t.set_stylebox("focus", "LineEdit", caja(TRANSPARENTE, ACENTO, 6, 1, 8, 6))
	t.set_color("font_color", "LineEdit", TEXTO)

	# Pestañas (Guía)
	t.set_stylebox("panel", "TabContainer", caja(PANEL, BORDE, 6, 1, 14, 12))
	var pestana_sel := caja(PANEL_3, ACENTO, 6, 0, 14, 6)
	pestana_sel.border_width_top = 2
	pestana_sel.corner_radius_bottom_left = 0
	pestana_sel.corner_radius_bottom_right = 0
	t.set_stylebox("tab_selected", "TabContainer", pestana_sel)
	t.set_stylebox("tab_unselected", "TabContainer", caja(PANEL_2, TRANSPARENTE, 6, 0, 14, 6))
	t.set_stylebox("tab_hovered", "TabContainer", caja(PANEL_3, TRANSPARENTE, 6, 0, 14, 6))
	t.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("tabbar_background", "TabContainer", StyleBoxEmpty.new())
	t.set_color("font_selected_color", "TabContainer", Color.WHITE)
	t.set_color("font_unselected_color", "TabContainer", TEXTO_SUAVE)
	t.set_color("font_hovered_color", "TabContainer", TEXTO)

	# Diálogos (confirmación de nueva partida)
	t.set_stylebox("panel", "AcceptDialog", caja(PANEL, TRANSPARENTE, 0, 0, 16, 14))
	for e in ["embedded_border", "embedded_unfocused_border"]:
		var borde := caja(PANEL_2, ACENTO, 10, 1, 0, 0)
		borde.expand_margin_left = 6
		borde.expand_margin_right = 6
		borde.expand_margin_bottom = 6
		borde.expand_margin_top = 34
		t.set_stylebox(e, "Window", borde)
	t.set_color("title_color", "Window", TEXTO)
	t.set_font("title_font", "Window", negrita())
	t.set_constant("title_height", "Window", 30)

	_tema = t
	return t


static func _boton(t: Theme, tipo: String, fondo: Color, borde: Color, radio: int,
		color_texto: Color, mh: float = 12.0, mv: float = 6.0) -> void:
	if tipo != "Button":
		t.set_type_variation(tipo, "Button")
	t.set_stylebox("normal", tipo, caja(fondo, borde, radio, 1, mh, mv))
	t.set_stylebox("hover", tipo, caja(fondo.lightened(0.12), borde.lightened(0.25), radio, 1, mh, mv))
	t.set_stylebox("pressed", tipo, caja(fondo.darkened(0.25), borde, radio, 1, mh, mv))
	t.set_stylebox("hover_pressed", tipo, caja(fondo.lightened(0.05), borde.lightened(0.25), radio, 1, mh, mv))
	t.set_stylebox("disabled", tipo, caja(Color(fondo, fondo.a * 0.45), Color(borde, 0.25), radio, 1, mh, mv))
	t.set_stylebox("focus", tipo, StyleBoxEmpty.new())
	t.set_color("font_color", tipo, color_texto)
	t.set_color("font_hover_color", tipo, Color.WHITE)
	t.set_color("font_pressed_color", tipo, Color.WHITE)
	t.set_color("font_hover_pressed_color", tipo, Color.WHITE)
	t.set_color("font_focus_color", tipo, color_texto)
	t.set_color("font_disabled_color", tipo, Color(TEXTO_SUAVE, 0.45))
