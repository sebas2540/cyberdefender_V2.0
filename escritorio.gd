extends Control
## Escritorio "CyberOS": fondo animado, iconos, ventanas, barra de tareas, objetivo,
## avisos y efectos. Las reglas del juego viven en Estado y Contenido; aquí solo se
## organiza la pantalla.

const MENU_ESCENA := "res://control.tscn"
const ALTO_BARRA := 50.0

var _fondo: FondoEscritorio
var _capa_ventanas: Control
var _capa_fx: Control
var _notif: Notificaciones
var _fila_tareas: HBoxContainer
var _lbl_racha: Label
var _lbl_rep: Label
var _barra_rep: ProgressBar
var _estilo_rep: StyleBoxFlat
var _lbl_nivel: Label
var _barra_xp: ProgressBar
var _lbl_creditos: Label
var _lbl_reloj: Label
var _lbl_fecha: Label
var _panel_objetivo: PanelContainer
var _lbl_objetivo: Label
var _iconos := {}

var _correo: VentanaCorreo
var _turno: VentanaTurno
var _tienda: VentanaTienda
var _opciones: VentanaOpciones
var _escaner: VentanaAnalizador
var _logros: VentanaLogros
var _guia: VentanaGuia

var _ventanas: Array = []
var _boton_de := {}
var _foco: VentanaBase = null
var _acum := 0.0
var _creditos_vistos := 0.0
var _creditos_previos := 0
var _nivel_previo := 1


func _ready() -> void:
	_fondo = FondoEscritorio.new()
	add_child(_fondo)
	_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fondo.color = VentanaTienda.color_fondo(Estado.fondo_activo)

	_construir_iconos()
	_construir_objetivo()

	_capa_ventanas = Control.new()
	_capa_ventanas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_capa_ventanas)
	_capa_ventanas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_correo = VentanaCorreo.new()
	_correo.configurar("Correo", Vector2(880, 560), "✉")
	_registrar(_correo)
	_correo.incidente_solicitado.connect(_al_incidente)
	_correo.caso_resuelto.connect(_al_resolver_caso)
	_correo.bandeja_cambiada.connect(_actualizar_objetivo)

	_turno = VentanaTurno.new()
	_turno.configurar("Turno", Vector2(660, 540), "⏱")
	_registrar(_turno)
	_turno.guardar_y_salir.connect(_volver_al_menu)
	_turno.ver_final.connect(_mostrar_final)

	_escaner = VentanaAnalizador.new()
	_escaner.configurar("Escáner rápido", Vector2(640, 480), "⚡")
	_registrar(_escaner)

	_tienda = VentanaTienda.new()
	_tienda.configurar("Tienda", Vector2(620, 540), "🛒")
	_registrar(_tienda)
	_tienda.fondo_cambiado.connect(_actualizar_fondo)

	_logros = VentanaLogros.new()
	_logros.configurar("Logros", Vector2(660, 520), "🏆")
	_registrar(_logros)

	_guia = VentanaGuia.new()
	_guia.configurar("Guía del técnico", Vector2(720, 540), "📘")
	_registrar(_guia)

	_opciones = VentanaOpciones.new()
	_opciones.configurar("Opciones", Vector2(520, 420), "⚙")
	_registrar(_opciones)

	_construir_barra_tareas()

	_capa_fx = Control.new()
	_capa_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_capa_fx)
	_capa_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_notif = Notificaciones.new()
	add_child(_notif)
	Fx.capa = _capa_fx
	Fx.notif = _notif

	Estado.cambio_recursos.connect(_actualizar_recursos)
	Estado.cambio_turno.connect(_al_cambiar_turno)
	Estado.logro_desbloqueado.connect(_al_logro)
	_creditos_vistos = Estado.creditos
	_creditos_previos = Estado.creditos
	_nivel_previo = Estado.nivel()
	_lbl_creditos.text = "₵ %d" % Estado.creditos
	_actualizar_recursos()
	_actualizar_reloj()
	_actualizar_objetivo()
	_splash_turno()


func _process(delta: float) -> void:
	_acum += delta
	if _acum >= 1.0:
		_acum = 0.0
		_actualizar_reloj()
	# Contador de créditos animado.
	if absf(_creditos_vistos - Estado.creditos) > 0.01:
		_creditos_vistos = lerpf(_creditos_vistos, float(Estado.creditos), minf(1.0, delta * 6.0))
		if absf(_creditos_vistos - Estado.creditos) < 0.6:
			_creditos_vistos = Estado.creditos
		_lbl_creditos.text = "₵ %d" % int(round(_creditos_vistos))


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_cancel") and _foco != null and _foco.visible:
		_foco.cerrar()
		get_viewport().set_input_as_handled()


# ---------------- Construcción ----------------
func _registrar(v: VentanaBase) -> void:
	_capa_ventanas.add_child(v)
	v.enfocada.connect(_al_enfocar)
	v.cerrada.connect(_al_cerrar)
	v.minimizada.connect(_al_minimizar)
	_ventanas.append(v)


func _construir_iconos() -> void:
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.position = Vector2(14, 14)
	rejilla.add_theme_constant_override("h_separation", 6)
	rejilla.add_theme_constant_override("v_separation", 6)
	add_child(rejilla)
	_icono(rejilla, "✉", "Correo", Tema.ACENTO, func(): _abrir(_correo))
	_icono(rejilla, "⏱", "Turno", Tema.AVISO, func(): _abrir(_turno))
	_icono(rejilla, "⚡", "Escáner", Tema.ACENTO_2, func(): _abrir(_escaner))
	_icono(rejilla, "🛒", "Tienda", Tema.OK, func(): _abrir(_tienda))
	_icono(rejilla, "🏆", "Logros", Tema.AVISO, func(): _abrir(_logros))
	_icono(rejilla, "📘", "Guía", Tema.PISTA, func(): _abrir(_guia))
	_icono(rejilla, "⚙", "Opciones", Tema.TEXTO_SUAVE, func(): _abrir(_opciones))
	Fx.aparecer(rejilla, 0.4, 0.9, 0.2)


func _icono(padre: Control, simbolo: String, nombre: String, color: Color, accion: Callable) -> void:
	var b := IconoEscritorio.new()
	b.configurar(simbolo, nombre, color)
	b.pressed.connect(accion)
	padre.add_child(b)
	_iconos[nombre] = b


func _construir_objetivo() -> void:
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	centro.offset_top = 14
	centro.offset_bottom = 60
	_panel_objetivo = PanelContainer.new()
	_panel_objetivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var est := Tema.caja(Color(Tema.PANEL, 0.82), Color(Tema.ACENTO, 0.5), 18, 1, 18, 8)
	est.shadow_color = Color(0, 0, 0, 0.35)
	est.shadow_size = 10
	_panel_objetivo.add_theme_stylebox_override("panel", est)
	centro.add_child(_panel_objetivo)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel_objetivo.add_child(fila)
	var ico := Label.new()
	ico.text = "🎯"
	fila.add_child(ico)
	_lbl_objetivo = Label.new()
	_lbl_objetivo.add_theme_font_size_override("font_size", 15)
	fila.add_child(_lbl_objetivo)


func _construir_barra_tareas() -> void:
	var barra := PanelContainer.new()
	add_child(barra)
	barra.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	barra.offset_top = -ALTO_BARRA
	barra.offset_bottom = 0
	var est := Tema.caja(Color(0.03, 0.06, 0.12, 0.93), Color(Tema.ACENTO, 0.35), 0, 0, 8, 6)
	est.border_width_top = 1
	barra.add_theme_stylebox_override("panel", est)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	barra.add_child(fila)

	var inicio := MenuButton.new()
	inicio.text = "⬢ Inicio"
	inicio.flat = false
	inicio.theme_type_variation = "BotonAcento"
	inicio.custom_minimum_size = Vector2(104, 0)
	var popup := inicio.get_popup()
	popup.add_item("💾  Guardar partida", 0)
	popup.add_item("📘  Guía del técnico", 1)
	popup.add_item("🏆  Logros", 2)
	popup.add_separator()
	popup.add_item("🏠  Guardar y volver al menú", 3)
	popup.add_item("⏻  Salir del juego", 4)
	popup.id_pressed.connect(_menu_inicio)
	fila.add_child(inicio)

	fila.add_child(VSeparator.new())

	_fila_tareas = HBoxContainer.new()
	_fila_tareas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fila_tareas.add_theme_constant_override("separation", 6)
	fila.add_child(_fila_tareas)

	_lbl_racha = Label.new()
	_lbl_racha.add_theme_font_override("font", Tema.negrita())
	_lbl_racha.add_theme_color_override("font_color", Tema.AVISO)
	_lbl_racha.tooltip_text = "Racha de aciertos seguidos: cada uno suma +10 % a los premios (máx. +50 %)."
	_lbl_racha.mouse_filter = Control.MOUSE_FILTER_PASS
	_lbl_racha.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila.add_child(_lbl_racha)

	var rep := _bloque_estado(fila, "Reputación de la red: sube con aciertos y baja con errores e incidentes.")
	_lbl_rep = rep[0]
	_barra_rep = rep[1]
	_barra_rep.max_value = 100
	_estilo_rep = Tema.caja(Tema.OK, Tema.TRANSPARENTE, 3, 0, 0, 0)
	_barra_rep.add_theme_stylebox_override("fill", _estilo_rep)

	var niv := _bloque_estado(fila, "Experiencia: cada 100 XP subes de nivel.")
	_lbl_nivel = niv[0]
	_barra_xp = niv[1]
	_barra_xp.max_value = 100
	_barra_xp.add_theme_stylebox_override("fill", Tema.caja(Tema.ACENTO_2, Tema.TRANSPARENTE, 3, 0, 0, 0))

	fila.add_child(VSeparator.new())
	_lbl_creditos = Label.new()
	_lbl_creditos.add_theme_font_override("font", Tema.negrita())
	_lbl_creditos.add_theme_font_size_override("font_size", 18)
	_lbl_creditos.add_theme_color_override("font_color", Tema.AVISO)
	_lbl_creditos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lbl_creditos.tooltip_text = "Créditos: gástalos en la Tienda."
	_lbl_creditos.mouse_filter = Control.MOUSE_FILTER_PASS
	fila.add_child(_lbl_creditos)
	fila.add_child(VSeparator.new())

	var reloj := VBoxContainer.new()
	reloj.add_theme_constant_override("separation", -2)
	reloj.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_child(reloj)
	_lbl_reloj = Label.new()
	_lbl_reloj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_reloj.add_theme_font_override("font", Tema.negrita())
	reloj.add_child(_lbl_reloj)
	_lbl_fecha = Label.new()
	_lbl_fecha.theme_type_variation = "Suave"
	_lbl_fecha.add_theme_font_size_override("font_size", 11)
	_lbl_fecha.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reloj.add_child(_lbl_fecha)


## Etiqueta pequeña + barra fina (reputación, nivel). Devuelve [Label, ProgressBar].
func _bloque_estado(padre: Control, ayuda: String) -> Array:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.tooltip_text = ayuda
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	padre.add_child(v)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 12)
	v.add_child(l)
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size = Vector2(100, 6)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("background", Tema.caja(Color(1, 1, 1, 0.1), Tema.TRANSPARENTE, 3, 0, 0, 0))
	v.add_child(b)
	return [l, b]


# ---------------- Ventanas y barra de tareas ----------------
func _abrir(v: VentanaBase) -> void:
	if not v.abierta:
		if not v.has_meta("colocada"):
			_colocar(v)
		v.abrir()
		_crear_boton_tarea(v)
	elif not v.visible:
		v.restaurar()
	else:
		v.enfocar()
		Fx.pulso(v, 1.02)
	_actualizar_tareas()


func _colocar(v: VentanaBase) -> void:
	v.set_meta("colocada", true)
	var area := Vector2(size.x, size.y - ALTO_BARRA)
	var n := 0
	for w in _ventanas:
		if w.abierta:
			n += 1
	var pos := (area - v.tamano) / 2.0 + Vector2(70.0 + n * 26.0, 10.0 + n * 22.0)
	pos.x = clampf(pos.x, 8.0, maxf(8.0, area.x - v.tamano.x - 8.0))
	pos.y = clampf(pos.y, 8.0, maxf(8.0, area.y - v.tamano.y - 8.0))
	v.position = pos


func _crear_boton_tarea(v: VentanaBase) -> void:
	var b := Button.new()
	b.text = "%s  %s" % [v.icono, v.titulo]
	b.theme_type_variation = "BotonTarea"
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(120, 0)
	b.pressed.connect(_clic_tarea.bind(v))
	_fila_tareas.add_child(b)
	_boton_de[v] = b
	Fx.aparecer(b, 0.2, 0.7)


func _clic_tarea(v: VentanaBase) -> void:
	if v.visible and _foco == v:
		v.minimizar()
	else:
		v.restaurar()
	_actualizar_tareas()


func _al_enfocar(v: VentanaBase) -> void:
	_foco = v
	for w in _ventanas:
		(w as VentanaBase).fijar_enfoque(w == v)
	_actualizar_tareas()


func _al_minimizar(v: VentanaBase) -> void:
	if _foco == v:
		_foco = null
		v.fijar_enfoque(false)
	_actualizar_tareas()


func _al_cerrar(v: VentanaBase) -> void:
	if _foco == v:
		_foco = null
	if _boton_de.has(v):
		var b: Button = _boton_de[v]
		_boton_de.erase(v)
		var tw := b.create_tween()
		tw.tween_property(b, "modulate:a", 0.0, 0.15)
		tw.tween_callback(b.queue_free)
	_actualizar_tareas()


func _actualizar_tareas() -> void:
	for v in _boton_de:
		_boton_de[v].set_pressed_no_signal(v.visible and _foco == v)


func _menu_inicio(id: int) -> void:
	match id:
		0:
			Estado.guardar()
			Fx.notificar("Partida guardada", "Tu progreso está a salvo (con copia de respaldo).", "💾", Tema.OK)
		1:
			_abrir(_guia)
		2:
			_abrir(_logros)
		3:
			_volver_al_menu()
		4:
			Estado.guardar()
			get_tree().quit()


func _volver_al_menu() -> void:
	Estado.guardar()
	Fx.cambiar_escena(get_tree(), MENU_ESCENA)


# ---------------- Estado visible ----------------
func _actualizar_fondo() -> void:
	var tw := create_tween()
	tw.tween_property(_fondo, "color", VentanaTienda.color_fondo(Estado.fondo_activo), 0.6)


func _actualizar_recursos() -> void:
	_lbl_racha.text = "🔥 x%d" % Estado.racha
	_lbl_racha.modulate = Color.WHITE if Estado.racha >= 2 else Color(1, 1, 1, 0.35)
	_lbl_rep.text = "🛡 Red %d %%" % Estado.reputacion
	_barra_rep.value = Estado.reputacion
	if Estado.reputacion >= 60:
		_estilo_rep.bg_color = Tema.OK
	elif Estado.reputacion >= 35:
		_estilo_rep.bg_color = Tema.AVISO
	else:
		_estilo_rep.bg_color = Tema.PELIGRO
	_lbl_nivel.text = "⭐ Nivel %d · %d/100 XP" % [Estado.nivel(), Estado.progreso_nivel()]
	_barra_xp.value = Estado.progreso_nivel()
	if Estado.creditos > _creditos_previos:
		Fx.pulso(_lbl_creditos, 1.3)
		Sonido.tocar("moneda", -8.0)
	_creditos_previos = Estado.creditos
	if Estado.nivel() > _nivel_previo:
		_subir_nivel()
	_nivel_previo = Estado.nivel()
	if _correo != null:
		_actualizar_objetivo()


func _subir_nivel() -> void:
	Sonido.tocar("nivel")
	Confeti.lanzar(_capa_fx, global_position + Vector2(size.x / 2.0, size.y * 0.35), 110)
	Fx.notificar("¡Subiste de nivel!", "Ahora eres nivel %d. ¡Sigue así, técnico!" % Estado.nivel(), "⭐", Tema.AVISO, 4.5)
	Fx.pulso(_lbl_nivel, 1.3)


func _actualizar_reloj() -> void:
	var t := Time.get_datetime_dict_from_system()
	_lbl_reloj.text = "%02d:%02d" % [t["hour"], t["minute"]]
	_lbl_fecha.text = "%02d/%02d/%d" % [t["day"], t["month"], t["year"]]


func _actualizar_objetivo() -> void:
	var pendientes := _correo.contar_pendientes()
	var principales := 0
	for c in Contenido.casos_del_turno(Estado.turno):
		if not Estado.mision_hecha(c["id"]):
			principales += 1
	var texto := ""
	if principales > 0:
		texto = "Objetivo: revisa la bandeja ✉ Correo · %d correo%s pendiente%s" % [
			principales, "" if principales == 1 else "s", "" if principales == 1 else "s"]
	elif not Estado.turno_cerrado:
		texto = "Objetivo: cierra el turno en ⏱ Turno (o pide encargos extra en el Correo)"
	elif Estado.turno < Estado.TURNO_MAXIMO:
		texto = "Objetivo: comienza el turno %d desde ⏱ Turno" % (Estado.turno + 1)
	else:
		texto = "¡Completaste todos los turnos! Mira tu evaluación final en ⏱ Turno"
	if texto != _lbl_objetivo.text:
		_lbl_objetivo.text = texto
		Fx.pulso(_panel_objetivo, 1.05)
	_iconos["Correo"].fijar_insignia(pendientes)
	var listo := principales == 0 and (not Estado.turno_cerrado or Estado.turno < Estado.TURNO_MAXIMO)
	_iconos["Turno"].fijar_insignia_texto("!" if listo else "")


func _al_cambiar_turno() -> void:
	_actualizar_recursos()
	if not Estado.turno_cerrado:
		_splash_turno()
	if _turno.abierta:
		_turno.refrescar()
	if _correo.abierta:
		_correo.al_abrir()
	_actualizar_objetivo()


func _al_resolver_caso(_id: String) -> void:
	if _turno.abierta:
		_turno.refrescar()
	_actualizar_objetivo()


func _al_logro(id: String) -> void:
	var d := Logros.datos(id)
	Sonido.tocar("logro")
	Fx.notificar("🏆 Logro desbloqueado: " + str(d["nombre"]), str(d["desc"]), str(d["icono"]), Tema.ACENTO_2, 5.0)
	if _logros.abierta:
		_logros.refrescar()


# ---------------- Pantalla de inicio de turno ----------------
func _splash_turno() -> void:
	var capa := Control.new()
	capa.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(capa)
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _capa_fx != null:
		_capa_fx.move_to_front()
		_notif.move_to_front()

	var fondo := FondoCyber.new()
	capa.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(680, 0)
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(col)

	var term := Label.new()
	term.theme_type_variation = "Mono"
	col.add_child(term)
	var titulo := Label.new()
	titulo.text = "TURNO %d" % Estado.turno
	titulo.add_theme_font_override("font", Tema.negrita())
	titulo.add_theme_font_size_override("font_size", 64)
	titulo.add_theme_color_override("font_color", Tema.ACENTO)
	titulo.add_theme_color_override("font_outline_color", Color(Tema.ACENTO, 0.25))
	titulo.add_theme_constant_override("outline_size", 14)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(titulo)
	var info: Dictionary = Contenido.TURNOS[Estado.turno]
	var hora := Label.new()
	hora.text = "08:00  ·  %s" % info["titulo"]
	hora.theme_type_variation = "Titulo"
	hora.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(hora)
	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro.add_theme_font_size_override("font_size", 17)
	col.add_child(intro)
	var pista := Label.new()
	pista.text = "Haz clic para continuar"
	pista.theme_type_variation = "Suave"
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(pista)

	var lineas := "> CyberOS 2.0 · sesión de técnico iniciada\n> Cargando filtros de correo .............. OK\n> Sincronizando registro de incidentes ..... OK\n> Estado de la red: %d %%   ·   Técnico nivel %d" % [Estado.reputacion, Estado.nivel()]
	var texto_intro := str(info["intro"])
	titulo.modulate.a = 0.0
	hora.modulate.a = 0.0
	pista.modulate.a = 0.0
	capa.modulate.a = 0.0
	var rapido := not Fx.animaciones()

	var tw := capa.create_tween()
	tw.tween_property(capa, "modulate:a", 1.0, 0.3)
	tw.tween_method(_teclear.bind(term, lineas), 0.0, 1.0, 0.01 if rapido else 1.2)
	tw.tween_callback(Sonido.tocar.bind("notif", 0.0, 1.0))
	tw.tween_property(titulo, "modulate:a", 1.0, 0.25)
	tw.parallel().tween_property(hora, "modulate:a", 1.0, 0.4)
	tw.tween_method(_teclear.bind(intro, texto_intro), 0.0, 1.0, 0.01 if rapido else 1.0)
	tw.tween_property(pista, "modulate:a", 1.0, 0.3)
	tw.tween_interval(2.4)
	tw.tween_callback(_cerrar_splash.bind(capa))
	capa.set_meta("tw", tw)
	capa.gui_input.connect(_clic_splash.bind(capa))


func _teclear(v: float, l: Label, texto: String) -> void:
	if l.text != texto:
		l.text = texto
	var antes := l.visible_characters
	l.visible_ratio = v
	if l.visible_characters != antes and l.visible_characters % 3 == 0:
		Sonido.tocar("tecla", -12.0, randf_range(0.9, 1.25))


func _clic_splash(ev: InputEvent, capa: Control) -> void:
	if ev is InputEventMouseButton and ev.pressed:
		_cerrar_splash(capa)


func _cerrar_splash(capa: Control) -> void:
	if not is_instance_valid(capa) or capa.has_meta("cerrando"):
		return
	capa.set_meta("cerrando", true)
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var anterior: Tween = capa.get_meta("tw")
	if anterior != null and anterior.is_valid():
		anterior.kill()
	var tw := capa.create_tween()
	tw.tween_property(capa, "modulate:a", 0.0, 0.35)
	tw.tween_callback(capa.queue_free)
	_tras_splash()


func _tras_splash() -> void:
	var n := _correo.contar_pendientes()
	if n > 0 and not Estado.turno_cerrado:
		Sonido.tocar("correo")
		Fx.notificar("Bandeja de entrada", "Tienes %d correos nuevos por revisar." % n, "✉", Tema.ACENTO)
		_iconos["Correo"].rebotar()
	if Estado.turno == 1 and Estado.decisiones.is_empty():
		Fx.notificar("¿Primera vez?", "Abre 📘 Guía para aprender lo básico en un minuto.", "💡", Tema.AVISO, 7.0)


# ---------------- Incidentes y final ----------------
func _al_incidente(caso: Dictionary, _motivo: String) -> void:
	if Estado.incidente_pendiente != "":
		return
	var inc := Incidente.new()
	add_child(inc)
	_capa_fx.move_to_front()
	_notif.move_to_front()
	inc.terminado.connect(_incidente_terminado)
	inc.iniciar(caso)


func _incidente_terminado(caso_id: String) -> void:
	_correo.resolver_por_incidente(caso_id)


func _mostrar_final() -> void:
	var p := PantallaFinal.new()
	add_child(p)
	_capa_fx.move_to_front()
	_notif.move_to_front()
	p.volver_menu.connect(_volver_al_menu)
