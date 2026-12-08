class_name VentanaBase
extends PanelContainer
## Ventana del sistema "CyberOS" hecha por código: se arrastra, enfoca, minimiza y cierra
## con animaciones. Las ventanas concretas (correo, tienda...) heredan de esta clase y
## solo rellenan "contenido" en _construir_contenido().

signal cerrada(ventana)
signal minimizada(ventana)
signal enfocada(ventana)

var titulo := "Ventana"
var icono := ""
var tamano := Vector2(520, 340)
var abierta := false          # true mientras esté abierta o minimizada
var contenido: VBoxContainer  # aquí van los controles propios de cada ventana

var _barra: PanelContainer
var _etiqueta: Label
var _marco: StyleBoxFlat
var _estilo_barra: StyleBoxFlat
var _arrastrando := false
var _desplazamiento := Vector2.ZERO
var _tw: Tween
var _ocultando := false
var _pos_restaurar := Vector2.ZERO


func configurar(t: String, tam: Vector2, ico: String = "") -> void:
	titulo = t
	tamano = tam
	icono = ico


func _ready() -> void:
	custom_minimum_size = tamano
	size = tamano
	visible = false
	pivot_offset = tamano / 2.0
	resized.connect(_al_redimensionar)

	# Marco de cristal oscuro con sombra.
	_marco = Tema.caja(Color(Tema.PANEL, 0.97), Tema.BORDE, 10, 1, 1, 1)
	_marco.shadow_color = Color(0, 0, 0, 0.55)
	_marco.shadow_size = 22
	_marco.shadow_offset = Vector2(0, 8)
	add_theme_stylebox_override("panel", _marco)

	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 0)
	add_child(columna)

	# Barra de título.
	_barra = PanelContainer.new()
	_estilo_barra = Tema.caja(Tema.PANEL_2, Tema.BORDE, 0, 0, 12, 5)
	_estilo_barra.corner_radius_top_left = 9
	_estilo_barra.corner_radius_top_right = 9
	_estilo_barra.border_width_bottom = 1
	_barra.add_theme_stylebox_override("panel", _estilo_barra)
	columna.add_child(_barra)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	fila.mouse_filter = Control.MOUSE_FILTER_PASS
	_barra.add_child(fila)

	if icono != "":
		var ico := Label.new()
		ico.text = icono
		ico.add_theme_font_size_override("font_size", 16)
		ico.mouse_filter = Control.MOUSE_FILTER_PASS
		fila.add_child(ico)

	_etiqueta = Label.new()
	_etiqueta.text = titulo
	_etiqueta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_etiqueta.add_theme_font_override("font", Tema.negrita())
	_etiqueta.add_theme_font_size_override("font_size", 15)
	_etiqueta.mouse_filter = Control.MOUSE_FILTER_PASS
	fila.add_child(_etiqueta)

	var b_min := Button.new()
	b_min.text = "—"
	b_min.tooltip_text = "Minimizar"
	b_min.theme_type_variation = "BotonVentana"
	b_min.focus_mode = Control.FOCUS_NONE
	b_min.custom_minimum_size = Vector2(36, 26)
	b_min.pressed.connect(minimizar)
	fila.add_child(b_min)

	var b_cerrar := Button.new()
	b_cerrar.text = "✕"
	b_cerrar.tooltip_text = "Cerrar (Esc)"
	b_cerrar.theme_type_variation = "BotonCerrar"
	b_cerrar.focus_mode = Control.FOCUS_NONE
	b_cerrar.custom_minimum_size = Vector2(40, 26)
	b_cerrar.pressed.connect(cerrar)
	fila.add_child(b_cerrar)

	_barra.gui_input.connect(_en_barra)

	# Zona de contenido.
	var interior := PanelContainer.new()
	interior.size_flags_vertical = Control.SIZE_EXPAND_FILL
	interior.add_theme_stylebox_override("panel", Tema.vacia(14, 12))
	columna.add_child(interior)

	contenido = VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 8)
	interior.add_child(contenido)

	_construir_contenido()
	fijar_enfoque(false)


func _al_redimensionar() -> void:
	pivot_offset = size / 2.0


## Las ventanas hijas sobrescriben esta función.
func _construir_contenido() -> void:
	pass


## Las ventanas hijas sobrescriben esta función: se llama cada vez que se abre.
func al_abrir() -> void:
	pass


func fijar_enfoque(f: bool) -> void:
	if _marco == null:
		return
	_marco.border_color = Color(Tema.ACENTO, 0.75) if f else Tema.BORDE
	_marco.shadow_color = Color(Tema.ACENTO, 0.16) if f else Color(0, 0, 0, 0.5)
	_estilo_barra.border_color = Color(Tema.ACENTO, 0.6) if f else Tema.BORDE
	_estilo_barra.bg_color = Tema.PANEL_3 if f else Tema.PANEL_2
	_etiqueta.add_theme_color_override("font_color", Tema.TEXTO if f else Tema.TEXTO_SUAVE)


# ---------------- Abrir, cerrar, minimizar (animados) ----------------
func abrir() -> void:
	abierta = true
	al_abrir()
	_mostrar_animado()
	enfocar()
	Sonido.tocar("abrir", -4.0)


func cerrar() -> void:
	if not abierta:
		return
	abierta = false
	_arrastrando = false
	cerrada.emit(self)
	Sonido.tocar("cerrar", -6.0)
	_ocultar_animado(Vector2.ZERO, 0.88)


func minimizar() -> void:
	_arrastrando = false
	minimizada.emit(self)
	_ocultar_animado(Vector2(0, 160), 0.45)


func restaurar() -> void:
	_mostrar_animado()
	enfocar()


func enfocar() -> void:
	move_to_front()
	enfocada.emit(self)


func _mostrar_animado() -> void:
	_cancelar_animacion()
	visible = true
	pivot_offset = size / 2.0
	if not Fx.animaciones():
		modulate.a = 1.0
		scale = Vector2.ONE
		return
	modulate.a = 0.0
	scale = Vector2(0.9, 0.9)
	_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tw.tween_property(self, "modulate:a", 1.0, 0.16)
	_tw.tween_property(self, "scale", Vector2.ONE, 0.26)


func _ocultar_animado(desplazamiento: Vector2, escala: float) -> void:
	_cancelar_animacion()
	if not Fx.animaciones() or not visible:
		visible = false
		return
	_ocultando = true
	_pos_restaurar = position
	_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tw.tween_property(self, "modulate:a", 0.0, 0.18)
	_tw.tween_property(self, "scale", Vector2(escala, escala), 0.2)
	if desplazamiento != Vector2.ZERO:
		_tw.tween_property(self, "position", position + desplazamiento, 0.2)
	_tw.chain().tween_callback(_fin_ocultar)


func _fin_ocultar() -> void:
	visible = false
	_restablecer()


func _cancelar_animacion() -> void:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_tw = null
	_restablecer()


func _restablecer() -> void:
	if _ocultando:
		position = _pos_restaurar
	_ocultando = false
	scale = Vector2.ONE
	modulate.a = 1.0


# ---------------- Arrastre y foco ----------------
func _en_barra(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		_arrastrando = ev.pressed
		_desplazamiento = get_local_mouse_position()
		enfocar()
	elif ev is InputEventMouseMotion and _arrastrando:
		var padre := get_parent_control()
		if padre == null:
			return
		var destino := padre.get_local_mouse_position() - _desplazamiento
		# Evita perder la ventana fuera de la pantalla.
		destino.x = clampf(destino.x, -size.x + 120.0, padre.size.x - 120.0)
		destino.y = clampf(destino.y, 0.0, padre.size.y - 100.0)
		position = destino


func _input(ev: InputEvent) -> void:
	# Enfoca la ventana si se hace clic en cualquier parte de ella.
	if not visible or _ocultando:
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var bajo := get_viewport().gui_get_hovered_control()
		if bajo != null and (bajo == self or is_ancestor_of(bajo)):
			enfocar()
