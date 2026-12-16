class_name VentanaOpciones
extends VentanaBase
## Ajustes de accesibilidad, imagen y sonido.
## Se usa tanto en el escritorio como (como ventana flotante) desde el menú.

var _chk_sustos: CheckBox
var _chk_sin_tiempo: CheckBox
var _chk_animaciones: CheckBox
var _chk_pantalla: CheckBox
var _barra_volumen: HSlider
var _lbl_volumen: Label
var _ultimo_tono := 0


func _construir_contenido() -> void:
	_seccion("♿  Accesibilidad")
	_chk_sustos = _casilla("Permitir sobresaltos (cara monstruosa, destellos y alarma)", _cambiar_sustos)
	_chk_sin_tiempo = _casilla("Incidentes sin temporizador", _cambiar_sin_tiempo)
	_chk_animaciones = _casilla("Reducir animaciones (sin sacudidas, rebotes ni confeti)", _cambiar_animaciones)

	_seccion("🖥  Imagen")
	_chk_pantalla = _casilla("Pantalla completa (también con F11)", _cambiar_pantalla)

	_seccion("🔊  Sonido")
	_lbl_volumen = Label.new()
	contenido.add_child(_lbl_volumen)
	_barra_volumen = HSlider.new()
	_barra_volumen.min_value = 0.0
	_barra_volumen.max_value = 1.0
	_barra_volumen.step = 0.05
	_barra_volumen.value_changed.connect(_cambiar_volumen)
	contenido.add_child(_barra_volumen)

	var nota := Label.new()
	nota.text = "La información importante siempre se muestra también como texto en pantalla."
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nota.theme_type_variation = "Suave"
	contenido.add_child(nota)


func _seccion(t: String) -> void:
	var l := Label.new()
	l.text = t
	l.theme_type_variation = "Titulo"
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Tema.ACENTO)
	contenido.add_child(l)


func _casilla(t: String, accion: Callable) -> CheckBox:
	var c := CheckBox.new()
	c.text = t
	c.toggled.connect(accion)
	contenido.add_child(c)
	return c


func al_abrir() -> void:
	_chk_sustos.set_pressed_no_signal(Estado.sustos_activos)
	_chk_sin_tiempo.set_pressed_no_signal(Estado.sin_temporizador)
	_chk_animaciones.set_pressed_no_signal(Estado.animaciones_reducidas)
	_chk_pantalla.set_pressed_no_signal(Estado.pantalla_completa)
	_barra_volumen.set_value_no_signal(Estado.volumen)
	_lbl_volumen.text = "Volumen: %d %%" % int(Estado.volumen * 100)


func _cambiar_sustos(v: bool) -> void:
	Estado.sustos_activos = v
	Estado.guardar_ajustes()


func _cambiar_sin_tiempo(v: bool) -> void:
	Estado.sin_temporizador = v
	Estado.guardar_ajustes()


func _cambiar_animaciones(v: bool) -> void:
	Estado.animaciones_reducidas = v
	Estado.guardar_ajustes()


func _cambiar_pantalla(v: bool) -> void:
	Estado.pantalla_completa = v
	Estado.aplicar_pantalla()
	Estado.guardar_ajustes()


func _cambiar_volumen(v: float) -> void:
	Estado.volumen = v
	_lbl_volumen.text = "Volumen: %d %%" % int(v * 100)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001)))
	Estado.guardar_ajustes()
	var ahora := Time.get_ticks_msec()
	if ahora - _ultimo_tono > 120:
		_ultimo_tono = ahora
		Sonido.tocar("tic")
