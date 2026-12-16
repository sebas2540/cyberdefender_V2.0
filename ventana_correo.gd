class_name VentanaCorreo
extends VentanaBase
## Bandeja de entrada: lista de casos, pistas, verificación y decisión.
## Las reglas de cada misión viven en Contenido; el progreso, en Estado.
## Premios: racha de aciertos (hasta +50 %) e "investigación completa" (+20 %).

signal incidente_solicitado(caso: Dictionary, motivo: String)
signal caso_resuelto(caso_id: String)
signal bandeja_cambiada

const ZONAS := {
	"remitente": "Remitente",
	"enlace": "Enlace",
	"adjunto": "Adjunto",
	"cuerpo": "Mensaje",
}
const ICONOS_ZONA := {
	"remitente": "👤",
	"enlace": "🔗",
	"adjunto": "📎",
	"cuerpo": "📝",
}

var _extras: Array = []        # encargos repetibles generados en esta sesión
var _actual: Dictionary = {}
var _examinadas := {}          # id -> {zona: true}
var _ultima_zona := ""
var _verificado := {}          # id -> true
var _premios := {}             # id -> {"texto": ..., "notas": [...]}
var _turno_visto := 0
var _id_mostrado := ""

# Paleta clara al estilo de un cliente de correo web (colores sólidos, esquinas rectas).
const G_FONDO := Color("#f6f8fc")
const G_BLANCO := Color("#ffffff")
const G_BUSCAR := Color("#e9eef6")
const G_SEL := Color("#d3e3fd")
const G_REDACTAR := Color("#c2e7ff")
const G_TEXTO := Color("#1f1f1f")
const G_SUAVE := Color("#5f6368")
const G_LINEA := Color("#e0e3e7")
const G_LEIDO := Color("#f2f6fc")
const G_AZUL := Color("#0b57d0")
const G_ROJO := Color("#d93025")
const G_VERDE := Color("#188038")
const G_AMBAR := Color("#b06000")
const G_MORADO := Color("#8430ce")
const G_ESTRELLA := Color("#f4b400")
const CARPETAS := [
	["recibidos", "📥", "Recibidos"],
	["pendientes", "🕑", "Pendientes"],
	["destacados", "⭐", "Destacados"],
	["resueltos", "✔", "Resueltos"],
]

var _carpeta := "recibidos"
var _busqueda := ""

var _lbl_progreso: Label
var _barra_progreso: ProgressBar
var _lbl_cuenta: Label
var _lbl_racha: Label
var _buscar: LineEdit
var _btn_carpetas := {}
var _lbl_no_leidos: Label
var _filas: VBoxContainer
var _lbl_rango: Label
var _btn_extra: Button
var _scroll: ScrollContainer
var _detalle: VBoxContainer
var _avatar: Avatar
var _lbl_nombre: Label
var _lbl_direccion: Label
var _lbl_hora: Label
var _lbl_asunto: Label
var _lbl_cuerpo: Label
var _fila_enlace: HBoxContainer
var _btn_enlace: Button
var _lbl_destino: Label
var _fila_adjunto: VBoxContainer
var _btn_adjunto: Button
var _lbl_info: Label
var _fila_examinar: HFlowContainer
var _panel_pistas: PanelContainer
var _caja_pistas: VBoxContainer
var _panel_chat: PanelContainer
var _lbl_chat: Label
var _btn_verificar: Button
var _btn_legitimo: Button
var _btn_reportar: Button
var _panel_resultado: PanelContainer
var _estilo_resultado: StyleBoxFlat
var _lbl_sello: Label
var _lbl_premio: Label
var _lbl_explicacion: Label


func _construir_contenido() -> void:
	# El correo ocupa toda la ventana, con su propio tema claro.
	var interior := contenido.get_parent() as PanelContainer
	interior.add_theme_stylebox_override("panel", Tema.caja(G_FONDO, Tema.TRANSPARENTE, 0, 0, 0, 0))
	contenido.add_theme_constant_override("separation", 0)
	contenido.theme = _tema_correo()

	# --- Barra superior: logo, buscador y progreso del turno ---
	var sup := MarginContainer.new()
	_margenes(sup, 14, 8, 14, 8)
	contenido.add_child(sup)
	var barra := HBoxContainer.new()
	barra.add_theme_constant_override("separation", 12)
	sup.add_child(barra)
	barra.add_child(_rotulo("☰", 20, G_SUAVE))
	var logo := TextureRect.new()
	logo.texture = preload("res://recursos/iconos/correo.png")
	logo.custom_minimum_size = Vector2(34, 34)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	barra.add_child(logo)
	var nombre_app := _rotulo("Correo", 21, G_SUAVE)
	nombre_app.custom_minimum_size = Vector2(118, 0)
	barra.add_child(nombre_app)
	_buscar = LineEdit.new()
	_buscar.theme_type_variation = "GmBuscar"
	_buscar.placeholder_text = "🔍   Buscar en el correo"
	_buscar.clear_button_enabled = true
	_buscar.custom_minimum_size = Vector2(330, 40)
	_buscar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buscar.text_changed.connect(_al_buscar)
	barra.add_child(_buscar)
	_lbl_racha = _rotulo("", 14, G_AMBAR, true)
	_lbl_racha.tooltip_text = "Aciertos seguidos: cada uno suma +10 % al premio (máx. +50 %)."
	_lbl_racha.mouse_filter = Control.MOUSE_FILTER_PASS
	barra.add_child(_lbl_racha)
	var turno := VBoxContainer.new()
	turno.add_theme_constant_override("separation", 3)
	turno.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	barra.add_child(turno)
	var fila_turno := HBoxContainer.new()
	turno.add_child(fila_turno)
	_lbl_progreso = _rotulo("", 13, G_TEXTO, true)
	_lbl_progreso.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_turno.add_child(_lbl_progreso)
	_lbl_cuenta = _rotulo("", 13, G_SUAVE)
	fila_turno.add_child(_lbl_cuenta)
	_barra_progreso = ProgressBar.new()
	_barra_progreso.show_percentage = false
	_barra_progreso.custom_minimum_size = Vector2(170, 6)
	_barra_progreso.add_theme_stylebox_override("background", Tema.caja(G_LINEA, Tema.TRANSPARENTE, 0, 0, 0, 0))
	_barra_progreso.add_theme_stylebox_override("fill", Tema.caja(G_AZUL, Tema.TRANSPARENTE, 0, 0, 0, 0))
	turno.add_child(_barra_progreso)

	var cuerpo := HBoxContainer.new()
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 0)
	contenido.add_child(cuerpo)

	# --- Lateral: botón principal y carpetas ---
	var lat_m := MarginContainer.new()
	_margenes(lat_m, 10, 4, 10, 10)
	lat_m.custom_minimum_size = Vector2(196, 0)
	cuerpo.add_child(lat_m)
	var lateral := VBoxContainer.new()
	lateral.add_theme_constant_override("separation", 2)
	lat_m.add_child(lateral)
	_btn_extra = Button.new()
	_btn_extra.theme_type_variation = "GmRedactar"
	_btn_extra.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_btn_extra.custom_minimum_size = Vector2(0, 52)
	_btn_extra.tooltip_text = "Correos adicionales para ganar más créditos. Se habilitan al terminar los principales."
	_btn_extra.pressed.connect(_pedir_encargo)
	lateral.add_child(_btn_extra)
	var hueco_lat := Control.new()
	hueco_lat.custom_minimum_size = Vector2(0, 10)
	lateral.add_child(hueco_lat)
	var grupo := ButtonGroup.new()
	for datos_c in CARPETAS:
		var bc := Button.new()
		bc.theme_type_variation = "GmCarpeta"
		bc.toggle_mode = true
		bc.button_group = grupo
		bc.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bc.custom_minimum_size = Vector2(0, 34)
		bc.focus_mode = Control.FOCUS_NONE
		bc.text = "%s   %s" % [datos_c[1], datos_c[2]]
		bc.button_pressed = datos_c[0] == _carpeta
		bc.pressed.connect(_elegir_carpeta.bind(datos_c[0]))
		lateral.add_child(bc)
		_btn_carpetas[datos_c[0]] = bc
		if datos_c[0] == "recibidos":
			_lbl_no_leidos = _rotulo("", 13, G_TEXTO, true)
			bc.add_child(_lbl_no_leidos)
			_lbl_no_leidos.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
			_lbl_no_leidos.offset_left = -40
			_lbl_no_leidos.offset_right = -12
			_lbl_no_leidos.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			_lbl_no_leidos.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var hueco_nota := Control.new()
	hueco_nota.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lateral.add_child(hueco_nota)
	var nota := _rotulo("Revisa cada correo y decide si es legítimo o hay que reportarlo.", 12, G_SUAVE)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lateral.add_child(nota)

	# --- Zona blanca: lista de correos + lectura ---
	var marco := PanelContainer.new()
	marco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marco.add_theme_stylebox_override("panel", Tema.caja(G_BLANCO, G_LINEA, 0, 1, 0, 0))
	cuerpo.add_child(marco)
	var der_m := MarginContainer.new()
	_margenes(der_m, 0, 0, 10, 0)
	cuerpo.add_child(der_m)
	var zona := HBoxContainer.new()
	zona.add_theme_constant_override("separation", 0)
	marco.add_child(zona)

	var col_lista := VBoxContainer.new()
	col_lista.custom_minimum_size = Vector2(320, 0)
	col_lista.add_theme_constant_override("separation", 0)
	zona.add_child(col_lista)
	var herr := PanelContainer.new()
	var est_herr := Tema.caja(G_BLANCO, G_LINEA, 0, 0, 12, 8)
	est_herr.border_width_bottom = 1
	herr.add_theme_stylebox_override("panel", est_herr)
	col_lista.add_child(herr)
	var fila_herr := HBoxContainer.new()
	fila_herr.add_theme_constant_override("separation", 16)
	herr.add_child(fila_herr)
	fila_herr.add_child(_rotulo("☐", 15, G_SUAVE))
	fila_herr.add_child(_rotulo("⟳", 15, G_SUAVE))
	fila_herr.add_child(_rotulo("⋮", 15, G_SUAVE))
	_lbl_rango = _rotulo("", 12, G_SUAVE)
	_lbl_rango.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_rango.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fila_herr.add_child(_lbl_rango)
	var scroll_lista := ScrollContainer.new()
	scroll_lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_lista.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col_lista.add_child(scroll_lista)
	_filas = VBoxContainer.new()
	_filas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_filas.add_theme_constant_override("separation", 0)
	scroll_lista.add_child(_filas)

	zona.add_child(VSeparator.new())

	# --- Panel de lectura ---
	var lectura := VBoxContainer.new()
	lectura.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lectura.add_theme_constant_override("separation", 0)
	zona.add_child(lectura)
	var barra_acc := PanelContainer.new()
	var est_acc := Tema.caja(G_BLANCO, G_LINEA, 0, 0, 12, 6)
	est_acc.border_width_bottom = 1
	barra_acc.add_theme_stylebox_override("panel", est_acc)
	lectura.add_child(barra_acc)
	var acciones := HBoxContainer.new()
	acciones.add_theme_constant_override("separation", 6)
	barra_acc.add_child(acciones)
	_btn_reportar = Button.new()
	_btn_reportar.text = "⚑  Reportar phishing"
	_btn_reportar.theme_type_variation = "GmPeligro"
	_btn_reportar.tooltip_text = "Es un engaño: repórtalo al equipo de seguridad."
	_btn_reportar.pressed.connect(_decidir.bind(true))
	acciones.add_child(_btn_reportar)
	_btn_legitimo = Button.new()
	_btn_legitimo.text = "✔  Es legítimo"
	_btn_legitimo.theme_type_variation = "GmOk"
	_btn_legitimo.tooltip_text = "Es un correo real y seguro."
	_btn_legitimo.pressed.connect(_decidir.bind(false))
	acciones.add_child(_btn_legitimo)
	_btn_verificar = Button.new()
	_btn_verificar.text = "💬  Verificar"
	_btn_verificar.theme_type_variation = "GmBoton"
	_btn_verificar.tooltip_text = "Confirma con el compañero por otro canal antes de decidir. Es lo que haría un buen técnico."
	_btn_verificar.pressed.connect(_verificar)
	acciones.add_child(_btn_verificar)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lectura.add_child(_scroll)
	var det_m := MarginContainer.new()
	_margenes(det_m, 20, 14, 18, 16)
	det_m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(det_m)
	_detalle = VBoxContainer.new()
	_detalle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detalle.add_theme_constant_override("separation", 12)
	det_m.add_child(_detalle)

	# Asunto con la etiqueta de carpeta.
	var fila_asunto := HBoxContainer.new()
	fila_asunto.add_theme_constant_override("separation", 10)
	_detalle.add_child(fila_asunto)
	_lbl_asunto = _nueva_rotulo()
	_lbl_asunto.add_theme_font_size_override("font_size", 21)
	fila_asunto.add_child(_lbl_asunto)
	var chip_carpeta := PanelContainer.new()
	chip_carpeta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip_carpeta.add_theme_stylebox_override("panel", Tema.caja(Color("#dde3ea"), Tema.TRANSPARENTE, 0, 0, 6, 1))
	chip_carpeta.add_child(_rotulo("Recibidos ×", 12, G_SUAVE))
	fila_asunto.add_child(chip_carpeta)

	# Remitente.
	var cab_msj := HBoxContainer.new()
	cab_msj.add_theme_constant_override("separation", 12)
	_detalle.add_child(cab_msj)
	_avatar = Avatar.new()
	_avatar.custom_minimum_size = Vector2(40, 40)
	_avatar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	cab_msj.add_child(_avatar)
	var datos := VBoxContainer.new()
	datos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	datos.add_theme_constant_override("separation", 1)
	cab_msj.add_child(datos)
	var fila_nombre := HFlowContainer.new()
	fila_nombre.add_theme_constant_override("h_separation", 6)
	datos.add_child(fila_nombre)
	_lbl_nombre = _rotulo("", 15, G_TEXTO, true)
	fila_nombre.add_child(_lbl_nombre)
	_lbl_direccion = _rotulo("", 13, G_SUAVE)
	fila_nombre.add_child(_lbl_direccion)
	datos.add_child(_rotulo("para mí ▾", 12, G_SUAVE))
	_lbl_hora = _rotulo("", 12, G_SUAVE)
	_lbl_hora.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	cab_msj.add_child(_lbl_hora)

	# Mensaje, enlace y adjunto.
	var cuerpo_m := MarginContainer.new()
	_margenes(cuerpo_m, 52, 0, 0, 0)
	_detalle.add_child(cuerpo_m)
	var caja_cuerpo := VBoxContainer.new()
	caja_cuerpo.add_theme_constant_override("separation", 12)
	cuerpo_m.add_child(caja_cuerpo)
	_lbl_cuerpo = _nueva_rotulo()
	_lbl_cuerpo.add_theme_font_size_override("font_size", 15)
	caja_cuerpo.add_child(_lbl_cuerpo)

	_fila_enlace = HBoxContainer.new()
	caja_cuerpo.add_child(_fila_enlace)
	_btn_enlace = Button.new()
	_btn_enlace.theme_type_variation = "GmEnlace"
	_btn_enlace.tooltip_text = "Pasa el cursor para ver el destino real. Hacer clic abre el enlace."
	_btn_enlace.pressed.connect(_abrir_recurso.bind("enlace"))
	_btn_enlace.mouse_entered.connect(_mostrar_destino.bind(true))
	_btn_enlace.mouse_exited.connect(_mostrar_destino.bind(false))
	_fila_enlace.add_child(_btn_enlace)
	_lbl_destino = _nueva_rotulo()
	_lbl_destino.add_theme_font_override("font", Tema.mono())
	_lbl_destino.add_theme_font_size_override("font_size", 13)
	_lbl_destino.add_theme_color_override("font_color", G_AMBAR)
	caja_cuerpo.add_child(_lbl_destino)

	_fila_adjunto = VBoxContainer.new()
	_fila_adjunto.add_theme_constant_override("separation", 6)
	caja_cuerpo.add_child(_fila_adjunto)
	_fila_adjunto.add_child(HSeparator.new())
	_fila_adjunto.add_child(_rotulo("Un archivo adjunto", 13, G_TEXTO, true))
	_btn_adjunto = Button.new()
	_btn_adjunto.theme_type_variation = "GmAdjunto"
	_btn_adjunto.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_btn_adjunto.custom_minimum_size = Vector2(240, 52)
	_btn_adjunto.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_btn_adjunto.tooltip_text = "Abrir el archivo adjunto"
	_btn_adjunto.pressed.connect(_abrir_recurso.bind("adjunto"))
	_fila_adjunto.add_child(_btn_adjunto)

	_lbl_info = _nueva_rotulo()
	_lbl_info.add_theme_color_override("font_color", G_VERDE)
	caja_cuerpo.add_child(_lbl_info)

	_detalle.add_child(HSeparator.new())

	# Examinar.
	_detalle.add_child(_rotulo("🔍  Examina cada parte del correo antes de decidir:", 14, G_SUAVE))
	_fila_examinar = HFlowContainer.new()
	_fila_examinar.add_theme_constant_override("h_separation", 8)
	_fila_examinar.add_theme_constant_override("v_separation", 8)
	_detalle.add_child(_fila_examinar)

	_panel_pistas = PanelContainer.new()
	_panel_pistas.add_theme_stylebox_override("panel",
		Tema.caja(Color("#e8f0fe"), Color("#a8c7fa"), 0, 1, 14, 10))
	_detalle.add_child(_panel_pistas)
	_caja_pistas = VBoxContainer.new()
	_caja_pistas.add_theme_constant_override("separation", 6)
	_panel_pistas.add_child(_caja_pistas)

	# Chat con el compañero.
	_panel_chat = PanelContainer.new()
	_panel_chat.add_theme_stylebox_override("panel",
		Tema.caja(Color("#f3e8fd"), Color("#d7aefb"), 0, 1, 14, 10))
	_detalle.add_child(_panel_chat)
	var cchat := VBoxContainer.new()
	cchat.add_theme_constant_override("separation", 4)
	_panel_chat.add_child(cchat)
	cchat.add_child(_rotulo("💬  Chat con el compañero", 14, G_MORADO, true))
	_lbl_chat = _nueva_rotulo()
	cchat.add_child(_lbl_chat)

	# Resultado.
	_panel_resultado = PanelContainer.new()
	_estilo_resultado = Tema.caja(Color("#e6f4ea"), G_VERDE, 0, 2, 16, 12)
	_panel_resultado.add_theme_stylebox_override("panel", _estilo_resultado)
	_detalle.add_child(_panel_resultado)
	var cres := VBoxContainer.new()
	cres.add_theme_constant_override("separation", 6)
	_panel_resultado.add_child(cres)
	_lbl_sello = Label.new()
	_lbl_sello.add_theme_font_override("font", Tema.negrita())
	_lbl_sello.add_theme_font_size_override("font_size", 22)
	cres.add_child(_lbl_sello)
	_lbl_premio = _nueva_rotulo()
	_lbl_premio.add_theme_color_override("font_color", G_AMBAR)
	_lbl_premio.add_theme_font_override("font", Tema.negrita())
	cres.add_child(_lbl_premio)
	_lbl_explicacion = _nueva_rotulo()
	cres.add_child(_lbl_explicacion)


func _nueva_rotulo() -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_color_override("font_color", G_TEXTO)
	return l


func _rotulo(texto: String, tam: int, color: Color, negrita: bool = false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if negrita:
		l.add_theme_font_override("font", Tema.negrita())
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _margenes(m: MarginContainer, izq: int, arr: int, der: int, aba: int) -> void:
	m.add_theme_constant_override("margin_left", izq)
	m.add_theme_constant_override("margin_top", arr)
	m.add_theme_constant_override("margin_right", der)
	m.add_theme_constant_override("margin_bottom", aba)


## Tema claro propio del correo: botones, buscador, barras y separadores.
func _tema_correo() -> Theme:
	var t := Theme.new()
	t.set_color("font_color", "Label", G_TEXTO)
	var nada := Tema.TRANSPARENTE
	_boton_g(t, "GmBoton", nada, Color("#e8ecf2"), Color("#dde3ea"), Color("#c4c7c5"), G_TEXTO, 12, 6)
	_boton_g(t, "GmRedactar", G_REDACTAR, Color("#b3dcf5"), Color("#a6d3f0"), nada, Color("#001d35"), 18, 10)
	_boton_g(t, "GmCarpeta", nada, Color("#e8ecf2"), G_SEL, nada, G_TEXTO, 16, 4)
	_boton_g(t, "GmFila", G_BLANCO, G_LEIDO, G_SEL, nada, G_TEXTO, 0, 0)
	_boton_g(t, "GmChip", G_BLANCO, Color("#f1f3f4"), Color("#e8eaed"), Color("#c4c7c5"), G_TEXTO, 12, 5)
	_boton_g(t, "GmChipActivo", G_SEL, Color("#c6dafc"), Color("#c6dafc"), G_AZUL, Color("#041e49"), 12, 5)
	_boton_g(t, "GmOk", G_VERDE, Color("#137333"), Color("#0d652d"), nada, Color.WHITE, 14, 7)
	_boton_g(t, "GmPeligro", G_ROJO, Color("#c5221f"), Color("#a50e0e"), nada, Color.WHITE, 14, 7)
	_boton_g(t, "GmEnlace", nada, Color("#e8f0fe"), Color("#d2e3fc"), nada, G_AZUL, 2, 2)
	_boton_g(t, "GmAdjunto", G_BLANCO, Color("#f1f3f4"), Color("#e8eaed"), Color("#dadce0"), G_TEXTO, 14, 8)
	t.set_color("font_pressed_color", "GmCarpeta", Color("#041e49"))
	t.set_color("font_hover_pressed_color", "GmCarpeta", Color("#041e49"))
	t.set_font("font", "GmCarpeta", Tema.negrita())
	t.set_font("font", "GmRedactar", Tema.negrita())

	t.set_type_variation("GmBuscar", "LineEdit")
	t.set_stylebox("normal", "GmBuscar", Tema.caja(G_BUSCAR, nada, 0, 0, 16, 6))
	t.set_stylebox("focus", "GmBuscar", Tema.caja(nada, Color("#a8c7fa"), 0, 1, 16, 6))
	t.set_color("font_color", "GmBuscar", G_TEXTO)
	t.set_color("font_placeholder_color", "GmBuscar", G_SUAVE)
	t.set_color("caret_color", "GmBuscar", G_TEXTO)
	t.set_color("selection_color", "GmBuscar", Color("#c2dbff"))
	t.set_color("clear_button_color", "GmBuscar", G_SUAVE)
	t.set_color("clear_button_color_pressed", "GmBuscar", G_TEXTO)

	for tipo in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", tipo, Tema.caja(nada, nada, 0, 0, 3, 3))
		t.set_stylebox("scroll_focus", tipo, Tema.caja(nada, nada, 0, 0, 3, 3))
		t.set_stylebox("grabber", tipo, Tema.caja(Color("#c4c7c5"), nada, 0, 0, 3, 3))
		t.set_stylebox("grabber_highlight", tipo, Tema.caja(Color("#9aa0a6"), nada, 0, 0, 3, 3))
		t.set_stylebox("grabber_pressed", tipo, Tema.caja(Color("#80868b"), nada, 0, 0, 3, 3))
	for v in [false, true]:
		var linea := StyleBoxLine.new()
		linea.color = G_LINEA
		linea.thickness = 1
		linea.vertical = v
		var tipo_s := "VSeparator" if v else "HSeparator"
		t.set_stylebox("separator", tipo_s, linea)
		t.set_constant("separation", tipo_s, 1)
	t.set_stylebox("panel", "TooltipPanel", Tema.caja(Color("#3c4043"), nada, 0, 0, 10, 6))
	t.set_color("font_color", "TooltipLabel", Color.WHITE)
	return t


func _boton_g(t: Theme, tipo: String, normal: Color, hover: Color, pulsado: Color,
		borde: Color, texto: Color, mh: float, mv: float) -> void:
	t.set_type_variation(tipo, "Button")
	var ancho := 1 if borde.a > 0.0 else 0
	t.set_stylebox("normal", tipo, Tema.caja(normal, borde, 0, ancho, mh, mv))
	t.set_stylebox("hover", tipo, Tema.caja(hover, borde, 0, ancho, mh, mv))
	t.set_stylebox("pressed", tipo, Tema.caja(pulsado, borde, 0, ancho, mh, mv))
	t.set_stylebox("hover_pressed", tipo, Tema.caja(pulsado, borde, 0, ancho, mh, mv))
	var apagado := normal.lerp(G_BLANCO, 0.6) if normal.a > 0.0 else normal
	var borde_apagado := borde.lerp(G_BLANCO, 0.5) if ancho > 0 else borde
	t.set_stylebox("disabled", tipo, Tema.caja(apagado, borde_apagado, 0, ancho, mh, mv))
	t.set_stylebox("focus", tipo, StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(c, tipo, texto)
	t.set_color("font_disabled_color", tipo, Color(1, 1, 1) if texto == Color.WHITE else texto.lerp(G_BLANCO, 0.5))


func al_abrir() -> void:
	_sincronizar_turno()
	_refrescar_lista()


func _sincronizar_turno() -> void:
	if _turno_visto != Estado.turno:
		# Turno nuevo: se descartan encargos extra y selección anterior.
		_turno_visto = Estado.turno
		_extras.clear()
		_actual = {}
		_id_mostrado = ""


# ---------------- Lista ----------------
func _casos() -> Array:
	_sincronizar_turno()
	var todos: Array = Contenido.casos_del_turno(Estado.turno)
	for e in _extras:
		todos.append(e)
	return todos


func _estado_de(c: Dictionary) -> String:
	if c.has("plantilla"):
		return str(c.get("resuelto", ""))
	return str(Estado.misiones_hechas.get(c["id"], ""))


func contar_pendientes() -> int:
	var n := 0
	for c in _casos():
		if _estado_de(c) == "":
			n += 1
	return n


func _max_encargos() -> int:
	return 3 if Estado.mejoras.has("cafe") else 2


func _refrescar_lista() -> void:
	var casos := _casos()
	var elegido := -1
	for hijo in _filas.get_children():
		_filas.remove_child(hijo)
		hijo.queue_free()
	var hechos := 0
	var visibles := 0
	for i in casos.size():
		var c: Dictionary = casos[i]
		var est := _estado_de(c)
		if est != "":
			hechos += 1
		if not _actual.is_empty() and _actual.get("id", "") == c["id"]:
			elegido = i
		elif elegido == -1 and est == "" and _actual.is_empty():
			elegido = i
		if _en_carpeta(c, est):
			_filas.add_child(_crear_fila(c, i, est))
			visibles += 1
	if visibles == 0:
		var vacio := _rotulo("No hay correos aquí.", 14, G_SUAVE)
		vacio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vacio.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		vacio.custom_minimum_size = Vector2(0, 80)
		_filas.add_child(vacio)
	var pendientes := casos.size() - hechos
	_lbl_no_leidos.text = str(pendientes) if pendientes > 0 else ""
	_lbl_rango.text = "%d de %d" % [visibles, casos.size()]
	_lbl_progreso.text = str(Contenido.TURNOS[Estado.turno]["titulo"])
	_barra_progreso.max_value = maxi(1, casos.size())
	_barra_progreso.value = hechos
	_lbl_cuenta.text = "  %d/%d" % [hechos, casos.size()]
	_lbl_racha.text = "🔥 Racha x%d" % Estado.racha if Estado.racha >= 2 else ""
	_btn_extra.disabled = not _quedan_encargos() or _principales_pendientes()
	_btn_extra.text = "✏   Encargo extra  %d/%d" % [Estado.encargos_turno, _max_encargos()]
	if elegido == -1 and casos.size() > 0:
		elegido = 0
	if elegido >= 0:
		_al_elegir(elegido)
	bandeja_cambiada.emit()


func _en_carpeta(c: Dictionary, est: String) -> bool:
	match _carpeta:
		"pendientes":
			if est != "":
				return false
		"destacados":
			if not c.has("plantilla"):
				return false
		"resueltos":
			if est == "":
				return false
	if _busqueda != "":
		var todo := ("%s %s %s %s" % [c["remitente"], c["direccion"], c["asunto"], c["cuerpo"]]).to_lower()
		if not todo.contains(_busqueda):
			return false
	return true


func _elegir_carpeta(clave: String) -> void:
	_carpeta = clave
	_refrescar_lista()
	_abrir_primero_visible()


func _al_buscar(texto: String) -> void:
	_busqueda = texto.strip_edges().to_lower()
	_refrescar_lista()
	_abrir_primero_visible()


## Al cambiar de carpeta o buscar, si el correo abierto ya no está en la lista, abre el primero.
func _abrir_primero_visible() -> void:
	var primero := ""
	for b in _filas.get_children():
		if b is Button:
			if str(b.get_meta("id")) == str(_actual.get("id", "")):
				return
			if primero == "":
				primero = str(b.get_meta("id"))
	if primero == "":
		return
	var casos := _casos()
	for i in casos.size():
		if str(casos[i]["id"]) == primero:
			_al_elegir(i)
			return


## Hora ficticia pero fija para cada correo.
func _hora(c: Dictionary) -> String:
	var h := absi(str(c["id"]).hash())
	return "%d:%02d" % [8 + h % 4, (h / 7) % 60]


## Fila de la bandeja: estrella, remitente, hora, asunto y vista previa.
func _crear_fila(c: Dictionary, indice: int, est: String) -> Button:
	var b := Button.new()
	b.theme_type_variation = "GmFila"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 78)
	b.tooltip_text = "%s <%s>" % [c["remitente"], c["direccion"]]
	b.set_meta("id", str(c["id"]))
	b.set_meta("est", est)
	b.pressed.connect(_al_elegir.bind(indice))
	var m := MarginContainer.new()
	_margenes(m, 10, 8, 12, 8)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(m)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(fila)
	var extra := c.has("plantilla")
	var estrella := _rotulo("★" if extra else "☆", 16, G_ESTRELLA if extra else Color("#9aa0a6"))
	estrella.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	fila.add_child(estrella)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(col)
	var sin_leer := est == ""
	var l1 := HBoxContainer.new()
	l1.add_theme_constant_override("separation", 6)
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(l1)
	var quien := _rotulo(str(c["remitente"]), 14, G_TEXTO, sin_leer)
	_recortar(quien)
	l1.add_child(quien)
	if est != "":
		var textos := {"ok": "✔ Correcto", "fallo": "✖ Error", "incidente": "⚠ Incidente"}
		var colores := {"ok": G_VERDE, "fallo": G_ROJO, "incidente": G_AMBAR}
		l1.add_child(_rotulo(str(textos.get(est, est)), 12, colores.get(est, G_SUAVE), true))
	l1.add_child(_rotulo(_hora(c), 12, G_TEXTO if sin_leer else G_SUAVE, sin_leer))
	var asunto := _rotulo(str(c["asunto"]), 13, G_TEXTO, sin_leer)
	_recortar(asunto)
	col.add_child(asunto)
	var clip := "📎 " if str(c.get("adjunto", "")) != "" else ""
	var previa := _rotulo(clip + str(c["cuerpo"]).replace("\n", " "), 12, G_SUAVE)
	_recortar(previa)
	col.add_child(previa)
	return b


func _recortar(l: Label) -> void:
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size = Vector2(20, 0)


## Colores de cada fila: sin leer (blanco), resuelta (gris azulado) y seleccionada.
func _pintar_filas() -> void:
	var id_sel := str(_actual.get("id", ""))
	for b in _filas.get_children():
		if not (b is Button):
			continue
		var sel := str(b.get_meta("id")) == id_sel
		var fondo := G_SEL if sel else (G_LEIDO if str(b.get_meta("est")) != "" else G_BLANCO)
		var normal := Tema.caja(fondo, G_LINEA, 0, 0, 0, 0)
		normal.border_width_bottom = 1
		var encima := Tema.caja(fondo.darkened(0.04), Color("#9aa0a6"), 0, 0, 0, 0)
		encima.border_width_bottom = 1
		encima.border_width_left = 3
		if sel:
			normal.border_width_left = 3
			normal.border_color = G_AZUL
			encima.border_color = G_AZUL
		b.add_theme_stylebox_override("normal", normal)
		b.add_theme_stylebox_override("hover", encima)
		b.add_theme_stylebox_override("pressed", encima)
		b.add_theme_stylebox_override("hover_pressed", encima)


func _quedan_encargos() -> bool:
	return Estado.encargos_turno < _max_encargos() and _extras.filter(
		func(e): return e.get("resuelto", "") == "").is_empty()


func _principales_pendientes() -> bool:
	# Los encargos extra se habilitan cuando termina la misión principal del turno.
	for c in Contenido.casos_del_turno(Estado.turno):
		if _estado_de(c) == "":
			return true
	return false


func _al_elegir(indice: int) -> void:
	var casos := _casos()
	if indice < 0 or indice >= casos.size():
		return
	_actual = casos[indice]
	_ultima_zona = ""
	_mostrar_caso()
	_pintar_filas()


# ---------------- Detalle ----------------
func _mostrar_caso() -> void:
	var c := _actual
	if c.is_empty():
		return
	var id := str(c["id"])
	var nuevo := id != _id_mostrado
	_id_mostrado = id
	var est := _estado_de(c)

	_avatar.nombre = str(c["remitente"])
	_lbl_nombre.text = str(c["remitente"])
	_lbl_direccion.text = "<%s>" % c["direccion"]
	_lbl_hora.text = _hora(c)
	_lbl_asunto.text = str(c["asunto"])
	_lbl_cuerpo.text = str(c["cuerpo"])

	var enlace: Dictionary = c.get("enlace", {})
	_fila_enlace.visible = not enlace.is_empty()
	_lbl_destino.text = ""
	if not enlace.is_empty():
		_btn_enlace.text = "🔗  " + str(enlace["texto"])
		if Estado.mejoras.has("vista_enlaces"):
			_lbl_destino.text = "🔎 Destino real: " + str(enlace["destino"])
	_lbl_destino.visible = _lbl_destino.text != ""

	var adj := str(c.get("adjunto", ""))
	_fila_adjunto.visible = adj != ""
	_btn_adjunto.text = "%s   %s" % ["⚙" if adj.ends_with(".exe") else "📄", adj]
	_lbl_info.visible = false

	_reconstruir_chips()
	_actualizar_pistas(false)

	_panel_chat.visible = _verificado.has(id)
	if _verificado.has(id):
		_lbl_chat.text = str(c["verificacion"])
		_lbl_chat.visible_ratio = 1.0
		_lbl_chat.modulate = Color.WHITE

	var terminado := est != ""
	_btn_verificar.disabled = terminado or _verificado.has(id)
	_btn_legitimo.disabled = terminado
	_btn_reportar.disabled = terminado
	_btn_enlace.disabled = terminado
	_btn_adjunto.disabled = terminado
	_panel_resultado.visible = terminado
	if terminado:
		_rellenar_resultado(c, est)

	if nuevo:
		_scroll.scroll_vertical = 0
		if Fx.animaciones():
			_detalle.modulate.a = 0.0
			var tw := create_tween()
			tw.tween_property(_detalle, "modulate:a", 1.0, 0.18)


func _reconstruir_chips() -> void:
	for hijo in _fila_examinar.get_children():
		_fila_examinar.remove_child(hijo)
		hijo.queue_free()
	var id := str(_actual["id"])
	var vistas: Dictionary = _examinadas.get(id, {})
	var zonas_caso := {}
	for p in _actual["pistas"]:
		zonas_caso[p["zona"]] = true
	for z in ZONAS:
		if not zonas_caso.has(z):
			continue
		var b := Button.new()
		var hecha := vistas.has(z)
		b.text = ("✓ " if hecha else str(ICONOS_ZONA[z]) + " ") + str(ZONAS[z])
		b.theme_type_variation = "GmChipActivo" if hecha else "GmChip"
		b.pressed.connect(_examinar.bind(z))
		_fila_examinar.add_child(b)


func _mostrar_destino(visible_: bool) -> void:
	var enlace: Dictionary = _actual.get("enlace", {})
	if enlace.is_empty() or Estado.mejoras.has("vista_enlaces"):
		return
	_lbl_destino.text = ("⚠ Destino real: " + str(enlace["destino"])) if visible_ else ""
	_lbl_destino.visible = visible_


func _examinar(zona: String) -> void:
	var id := str(_actual["id"])
	if not _examinadas.has(id):
		_examinadas[id] = {}
	_examinadas[id][zona] = true
	_ultima_zona = zona
	_reconstruir_chips()
	_actualizar_pistas(true)


func _actualizar_pistas(animar: bool) -> void:
	for hijo in _caja_pistas.get_children():
		_caja_pistas.remove_child(hijo)
		hijo.queue_free()
	var id := str(_actual["id"])
	var vistas: Dictionary = _examinadas.get(id, {})
	var zonas := []
	if Estado.mejoras.has("cuaderno"):
		for z in ZONAS:
			if vistas.has(z):
				zonas.append(z)
	elif _ultima_zona != "":
		zonas.append(_ultima_zona)
	_panel_pistas.visible = not zonas.is_empty()
	if zonas.is_empty():
		return
	_caja_pistas.add_child(_rotulo("💡  Pistas encontradas", 14, G_AZUL, true))
	for z in zonas:
		for p in _actual["pistas"]:
			if p["zona"] != z:
				continue
			var l := _nueva_rotulo()
			l.add_theme_color_override("font_color", Color("#174ea6"))
			_caja_pistas.add_child(l)
			var texto := "%s %s: %s" % [ICONOS_ZONA[z], ZONAS[z], p["texto"]]
			if animar and z == _ultima_zona:
				Fx.escribir(l, texto, 110.0)
			else:
				l.text = texto
	if not Estado.mejoras.has("cuaderno") and vistas.size() > 1:
		var consejo := _nueva_rotulo()
		consejo.add_theme_color_override("font_color", G_SUAVE)
		consejo.text = "Consejo: el «Cuaderno de pistas» de la Tienda conserva todas las pistas a la vez."
		_caja_pistas.add_child(consejo)


func _verificar() -> void:
	var id := str(_actual["id"])
	if _verificado.has(id):
		return
	_verificado[id] = true
	if Estado.sumar_contador("verificaciones") >= 5:
		Estado.desbloquear("verificador")
	_btn_verificar.disabled = true
	_panel_chat.visible = true
	_lbl_chat.text = "escribiendo…"
	_lbl_chat.visible_ratio = 1.0
	_lbl_chat.modulate = Color(1, 1, 1, 0.55)
	Fx.aparecer(_panel_chat, 0.2, 0.96)
	var tw := create_tween()
	tw.tween_interval(0.9 if Fx.animaciones() else 0.05)
	tw.tween_callback(_respuesta_chat.bind(id))


func _respuesta_chat(id: String) -> void:
	if str(_actual.get("id", "")) != id:
		return
	_lbl_chat.modulate = Color.WHITE
	Fx.escribir(_lbl_chat, str(_actual["verificacion"]), 70.0)
	Sonido.tocar("notif", -4.0)


# ---------------- Decisiones ----------------
func _abrir_recurso(motivo: String) -> void:
	var c := _actual
	if _estado_de(c) != "":
		return
	if c["sospechoso"] and str(c.get("incidente", "")) != "":
		incidente_solicitado.emit(c, motivo)
	else:
		_lbl_info.visible = true
		_lbl_info.text = "✔ Lo abriste y no pasó nada raro. Abrir algo no cuenta como verificarlo: todavía debes decidir."
		Fx.aparecer(_lbl_info, 0.2, 0.96)


func _decidir(reportar: bool) -> void:
	var c := _actual
	if _estado_de(c) != "":
		return
	var acierto: bool = (reportar == bool(c["sospechoso"]))
	_cerrar_caso(c, "ok" if acierto else "fallo",
		"Reportar" if reportar else "Marcar como legítimo", 1.0)


## Lo llama el escritorio cuando el jugador superó el incidente de este caso.
func resolver_por_incidente(caso_id: String) -> void:
	var factor := 0.75 if Estado.mejoras.has("seguro") else 0.5
	for c in _casos():
		if c["id"] == caso_id and _estado_de(c) == "":
			_cerrar_caso(c, "incidente", "Abrió un adjunto o enlace peligroso", factor)
			return


func _investigacion_completa(c: Dictionary) -> bool:
	var vistas: Dictionary = _examinadas.get(str(c["id"]), {})
	for p in c["pistas"]:
		if not vistas.has(p["zona"]):
			return false
	return true


func _cerrar_caso(c: Dictionary, final: String, decision: String, factor: float) -> void:
	var id := str(c["id"])
	var cred := int(c["credito"])
	var xp := int(c["xp"])
	var notas: Array = []
	if c.has("plantilla"):
		cred = Estado.premio_con_repeticion(str(c["plantilla"]), cred)
		Estado.contar_repeticion(str(c["plantilla"]))
	match final:
		"fallo":
			cred = 0
			xp = 5
			Estado.romper_racha()
			Estado.cambiar_reputacion(-12)
			notas.append("🛡 Reputación de la red −12 · la racha se reinicia")
		"incidente":
			cred = int(round(cred * factor))
			xp = int(round(xp * factor))
			Estado.romper_racha()
			Estado.cambiar_reputacion(-6)
			notas.append("Premio al %d %% por abrir antes de verificar · 🛡 Reputación −6" % int(factor * 100))
		_:
			Estado.sumar_racha()
			var mult := Estado.multiplicador_racha()
			if mult > 1.0:
				notas.append("🔥 Racha x%d: +%d %%" % [Estado.racha, int(round((mult - 1.0) * 100.0))])
			if _investigacion_completa(c):
				mult += 0.2
				notas.append("🔍 Investigación completa: +20 %")
				Estado.desbloquear("detective")
			cred = int(round(cred * mult))
			xp = int(round(xp * mult))
			Estado.cambiar_reputacion(4)
			notas.append("🛡 Reputación de la red +4")

	if c.has("plantilla"):
		c["resuelto"] = final
		Estado.encargos_turno += 1
	else:
		Estado.misiones_hechas[id] = final
	Estado.registrar_decision(id, decision, final == "ok")
	Estado.registrar_resultado(final, cred)
	Estado.ganar(cred, xp)
	Estado.desbloquear("primer_caso")
	Estado.guardar()   # autoguardado tras completar un trabajo
	_premios[id] = {"texto": "+%d créditos  ·  +%d XP" % [cred, xp], "notas": notas}
	caso_resuelto.emit(id)
	_refrescar_lista()
	_mostrar_caso()
	_efectos_resultado(final, cred)


func _rellenar_resultado(c: Dictionary, est: String) -> void:
	var color := G_VERDE
	var fondo := Color("#e6f4ea")
	var sello := "✔  CORRECTO"
	if est == "fallo":
		color = G_ROJO
		fondo = Color("#fce8e6")
		sello = "✖  DECISIÓN INCORRECTA"
	elif est == "incidente":
		color = G_AMBAR
		fondo = Color("#fef7e0")
		sello = "⚠  INCIDENTE CONTENIDO"
	_estilo_resultado.border_color = color
	_estilo_resultado.bg_color = fondo
	_lbl_sello.text = sello
	_lbl_sello.add_theme_color_override("font_color", color)
	var premio: Dictionary = _premios.get(str(c["id"]), {})
	var lineas := []
	if not premio.is_empty():
		lineas.append(premio["texto"])
		for n in premio["notas"]:
			lineas.append(n)
	_lbl_premio.text = "\n".join(lineas)
	_lbl_premio.visible = not lineas.is_empty()
	var era := "Era SOSPECHOSO: lo correcto era reportarlo." if c["sospechoso"] else "Era LEGÍTIMO: no había que reportarlo."
	_lbl_explicacion.text = era + "\n\n" + str(c["explicacion"])


func _efectos_resultado(final: String, cred: int) -> void:
	match final:
		"ok":
			Sonido.tocar("ok")
			Fx.tenir(self, Color(0.85, 1.35, 1.0))
			Fx.flotante(global_position + Vector2(size.x * 0.7, size.y - 90.0), "+%d ₵" % cred, Tema.AVISO, 30)
		"fallo":
			Sonido.tocar("error")
			Fx.sacudir(self)
			Fx.tenir(self, Color(1.5, 0.75, 0.75))
			Fx.glitch(self, 0.5, 0.75)
		_:
			Sonido.tocar("notif")
			if cred > 0:
				Fx.flotante(global_position + Vector2(size.x * 0.7, size.y - 90.0), "+%d ₵" % cred, Tema.AVISO, 26)
	_animar_sello()


func _animar_sello() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(_scroll):
		return
	var tw := create_tween()
	tw.tween_property(_scroll, "scroll_vertical", int(_scroll.get_v_scroll_bar().max_value), 0.35)
	if Fx.animaciones():
		_lbl_sello.pivot_offset = Vector2(0, _lbl_sello.size.y / 2.0)
		_lbl_sello.scale = Vector2(1.8, 1.8)
		_lbl_sello.modulate.a = 0.0
		var ts := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ts.tween_property(_lbl_sello, "scale", Vector2.ONE, 0.35).set_delay(0.2)
		ts.tween_property(_lbl_sello, "modulate:a", 1.0, 0.2).set_delay(0.2)


# ---------------- Encargos repetibles ----------------
func _pedir_encargo() -> void:
	if not _quedan_encargos():
		return
	var nuevo: Dictionary = Encargos.generar(Estado.turno)
	_extras.append(nuevo)
	_actual = nuevo
	Sonido.tocar("correo")
	Fx.notificar("Nuevo encargo", str(nuevo["asunto"]), "★", Tema.ACENTO_2)
	_refrescar_lista()
