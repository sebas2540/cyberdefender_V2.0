class_name Incidente
extends Control
## Pantalla de incidente: sobresalto (glitch, alarma, ventanas de error) + minijuego de
## recuperación con temporizador + explicación.
## Fallar reinicia el minijuego con más ayuda; nunca borra la partida.

signal terminado(caso_id: String)

const TIEMPO_LIMITE := 75.0
const MAX_FALLOS := 2   # errores permitidos: al llegar a este número se muestra la solución


var _caso: Dictionary = {}
var _ayuda := 0
var _con_tiempo := false
var _tiempo := 0.0
var _ultimo_segundo := -1

var _matriz: FondoCyber
var _fondo: ColorRect
var _glitch: GlitchFrames
var _capa_susto: CenterContainer
var _lbl_susto: Label
var _centro: CenterContainer
var _panel: PanelContainer
var _estilo_panel: StyleBoxFlat
var _tw_pulso: Tween
var _lbl_icono: Label
var _lbl_titulo: Label
var _lbl_tiempo: Label
var _barra_tiempo: ProgressBar
var _estilo_relleno: StyleBoxFlat
var _lbl_aviso: Label
var _zona_juego: VBoxContainer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_matriz = FondoCyber.new()
	_matriz.color_base = Tema.PELIGRO
	_matriz.color_fondo = Color(0.06, 0.0, 0.02)
	_matriz.velocidad = 1.8
	add_child(_matriz)
	_matriz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_fondo = ColorRect.new()
	_fondo.color = Color(0.02, 0.0, 0.05, 0.55)
	_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fondo)
	_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_glitch = GlitchFrames.new()
	_glitch.intensidad = 1.0
	_glitch.tiras = 2
	add_child(_glitch)
	_glitch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Capa del sobresalto: texto grande bajo la cara (la cara está en los fotogramas del glitch).
	_capa_susto = CenterContainer.new()
	_capa_susto.visible = false
	_capa_susto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_capa_susto)
	_capa_susto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	_capa_susto.add_child(col)
	var hueco := Control.new()
	hueco.custom_minimum_size = Vector2(0, 590)
	hueco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(hueco)
	_lbl_susto = Label.new()
	_lbl_susto.text = "ACCESO COMPROMETIDO"
	_lbl_susto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_susto.add_theme_font_override("font", Tema.negrita())
	_lbl_susto.add_theme_font_size_override("font_size", 44)
	_lbl_susto.add_theme_color_override("font_color", Tema.PELIGRO)
	_lbl_susto.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_lbl_susto.add_theme_constant_override("outline_size", 10)
	col.add_child(_lbl_susto)

	# Panel de recuperación.
	_centro = CenterContainer.new()
	_centro.visible = false
	add_child(_centro)
	_centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(800, 520)
	_estilo_panel = Tema.caja(Color(Tema.PANEL, 0.97), Tema.PELIGRO, 12, 2, 20, 16)
	_panel.add_theme_stylebox_override("panel", _estilo_panel)
	_centro.add_child(_panel)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 10)
	_panel.add_child(caja)

	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 10)
	caja.add_child(cab)
	_lbl_icono = Label.new()
	_lbl_icono.text = "⚠"
	_lbl_icono.add_theme_font_size_override("font_size", 30)
	_lbl_icono.add_theme_color_override("font_color", Tema.PELIGRO)
	cab.add_child(_lbl_icono)
	_lbl_titulo = Label.new()
	_lbl_titulo.theme_type_variation = "Titulo"
	_lbl_titulo.add_theme_font_size_override("font_size", 21)
	_lbl_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_titulo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(_lbl_titulo)
	_lbl_tiempo = Label.new()
	_lbl_tiempo.add_theme_font_override("font", Tema.mono())
	_lbl_tiempo.add_theme_font_size_override("font_size", 20)
	_lbl_tiempo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(_lbl_tiempo)

	_barra_tiempo = ProgressBar.new()
	_barra_tiempo.max_value = TIEMPO_LIMITE
	_barra_tiempo.show_percentage = false
	_barra_tiempo.custom_minimum_size = Vector2(0, 10)
	_estilo_relleno = Tema.caja(Tema.OK, Tema.TRANSPARENTE, 4, 0, 0, 0)
	_barra_tiempo.add_theme_stylebox_override("fill", _estilo_relleno)
	caja.add_child(_barra_tiempo)

	_lbl_aviso = Label.new()
	_lbl_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_aviso.add_theme_color_override("font_color", Tema.PELIGRO)
	caja.add_child(_lbl_aviso)

	_zona_juego = VBoxContainer.new()
	_zona_juego.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caja.add_child(_zona_juego)


func iniciar(caso: Dictionary) -> void:
	_caso = caso
	_ayuda = 0
	await _secuencia_susto()
	_empezar_recuperacion()


func _process(delta: float) -> void:
	if not _con_tiempo:
		return
	_tiempo -= delta
	_barra_tiempo.value = maxf(_tiempo, 0.0)
	var r := _tiempo / TIEMPO_LIMITE
	if r > 0.5:
		_estilo_relleno.bg_color = Tema.OK
	elif r > 0.25:
		_estilo_relleno.bg_color = Tema.OK.lerp(Tema.AVISO, (0.5 - r) / 0.25)
	else:
		_estilo_relleno.bg_color = Tema.AVISO.lerp(Tema.PELIGRO, clampf((0.25 - r) / 0.15, 0.0, 1.0))
	var seg := maxi(int(ceil(_tiempo)), 0)
	_lbl_tiempo.text = "⏱ %02d s" % seg
	if seg != _ultimo_segundo:
		_ultimo_segundo = seg
		var urgente := seg <= 10 and seg > 0
		_lbl_tiempo.add_theme_color_override("font_color", Tema.PELIGRO if urgente else Tema.TEXTO)
		if urgente:
			Sonido.tocar("tic", -4.0, 1.0 + (10 - seg) * 0.05)
			Fx.pulso(_lbl_tiempo, 1.25)
	if _tiempo <= 0.0:
		_con_tiempo = false
		_fallar("Se acabó el tiempo. En Opciones puedes desactivar el temporizador.")


# ---------------- Sobresalto ----------------
func _secuencia_susto() -> void:
	Estado.incidente_pendiente = str(_caso["id"])
	_capa_susto.visible = true
	if Estado.sustos_activos:
		# Interferencias: destellos, cursor falso, ventanas de error y alarma.
		Sonido.tocar("glitch")
		Sonido.tocar("alarma", -6.0)
		Sonido.musica_terror(true, -3.0, 0.3)
		# La cara aparece entre la interferencia, se acerca y se disuelve (16 fotogramas).
		_glitch.reproducir_secuencia(2.6)
		_lbl_susto.text = "ACCESO COMPROMETIDO"
		var tw := create_tween().set_loops(9)
		tw.tween_property(_fondo, "color", Color(0.5, 0.0, 0.0, 0.85), 0.08)
		tw.tween_property(_fondo, "color", Color(0.02, 0.0, 0.05, 0.55), 0.1)
		_lanzar_cursor_falso()
		Fx.sacudir(_capa_susto, 16.0, 0.7)
		# El chillido suena justo cuando la cara aparece entre la interferencia.
		await get_tree().create_timer(0.6).timeout
		Sonido.tocar("grito", -2.0)
		# Las ventanas de error llegan cuando la cara ya se está disolviendo.
		await get_tree().create_timer(1.1).timeout
		var avisos := _lanzar_ventanas_error()
		await get_tree().create_timer(0.9).timeout
		for a in avisos:
			if is_instance_valid(a):
				a.queue_free()
		tw.kill()
		_glitch.activo = false
		_fondo.color = Color(0.02, 0.0, 0.05, 0.55)
	else:
		# Versión suave: sin cara, sin destellos ni alarma, solo el mensaje.
		Sonido.tocar("notif")
		_hueco_visible(false)
		_lbl_susto.text = "Acceso comprometido\nSe activó un incidente de seguridad."
		_lbl_susto.add_theme_font_size_override("font_size", 28)
		await get_tree().create_timer(1.5).timeout
	_capa_susto.visible = false
	# La música sigue durante el minijuego, más baja para poder concentrarse.
	Sonido.volumen_musica(-13.0, 1.5)


func _hueco_visible(v: bool) -> void:
	# Sin sobresaltos no se muestra la cara, así que el texto vuelve al centro.
	var col := _capa_susto.get_child(0)
	col.get_child(0).visible = v


func _lanzar_cursor_falso() -> void:
	var c := Label.new()
	c.text = "➤"
	c.add_theme_font_size_override("font_size", 34)
	c.add_theme_color_override("font_color", Color.WHITE)
	c.position = Vector2(80, 80)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var tw := c.create_tween()
	for _i in range(7):
		tw.tween_property(c, "position", Vector2(randf() * maxf(size.x - 60.0, 100.0), randf() * maxf(size.y - 60.0, 100.0)), 0.27)
	tw.tween_callback(c.queue_free)


func _lanzar_ventanas_error() -> Array:
	var lista := []
	for i in range(5):
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Tema.caja(Color(0.18, 0.03, 0.06, 0.95), Tema.PELIGRO, 6, 1, 14, 10))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := Label.new()
		l.text = "⚠ Error crítico del sistema (0x%04X)\n%s" % [randi_range(4096, 65535),
			["Archivo dañado", "Conexión no autorizada", "Proceso desconocido", "Cifrando datos...", "Acceso denegado"][i]]
		l.add_theme_color_override("font_color", Color(1, 0.8, 0.8))
		p.add_child(l)
		add_child(p)
		p.position = Vector2(randf() * maxf(size.x - 320.0, 50.0), randf() * maxf(size.y - 120.0, 50.0))
		Fx.aparecer(p, 0.15, 0.6, i * 0.25)
		lista.append(p)
	return lista


# ---------------- Recuperación ----------------
func _empezar_recuperacion() -> void:
	_centro.visible = true
	for h in _zona_juego.get_children():
		h.queue_free()
	_lbl_aviso.text = ""
	_con_tiempo = not Estado.sin_temporizador
	_barra_tiempo.visible = _con_tiempo
	_lbl_tiempo.visible = _con_tiempo
	_tiempo = TIEMPO_LIMITE
	_ultimo_segundo = -1
	_estilo_panel.border_color = Tema.PELIGRO
	_lbl_icono.text = "⚠"
	_lbl_icono.add_theme_color_override("font_color", Tema.PELIGRO)

	var tipo := str(_caso.get("incidente", ""))
	if tipo == "contrasena":
		_lbl_titulo.text = "Recuperación: contraseña expuesta"
		var r := RecContrasena.new()
		r.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_zona_juego.add_child(r)
		r.configurar(_caso, _ayuda)
		r.acierto.connect(_ganar)
		r.fallo.connect(_fallar)
	else:
		_lbl_titulo.text = "Recuperación: contención de un archivo malicioso"
		var r2 := RecAdjunto.new()
		r2.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_zona_juego.add_child(r2)
		r2.configurar(_caso, _ayuda)
		r2.acierto.connect(_ganar)
		r2.fallo.connect(_fallar)

	Fx.aparecer(_panel, 0.3, 0.92)
	if _tw_pulso == null or not _tw_pulso.is_valid():
		_tw_pulso = create_tween().set_loops()
		# Borde que late entre rojo intenso y rojo oscuro (colores sólidos).
		_tw_pulso.tween_property(_estilo_panel, "border_color", Color(1.0, 0.25, 0.3), 0.6).set_trans(Tween.TRANS_SINE)
		_tw_pulso.tween_property(_estilo_panel, "border_color", Color(0.45, 0.06, 0.1), 0.6).set_trans(Tween.TRANS_SINE)


func _fallar(motivo: String) -> void:
	# Fallar no borra nada: se reinicia el minijuego con una ayuda más.
	_con_tiempo = false
	_ayuda += 1
	if _ayuda >= MAX_FALLOS:
		Sonido.tocar("error")
		Fx.sacudir(_panel, 8.0)
		_ganar(true)
		return
	Sonido.tocar("error")
	Fx.destello(self, Color(Tema.PELIGRO, 0.3))
	Fx.glitch(self, 0.6, 0.9, false)
	_empezar_recuperacion()
	Fx.sacudir(_panel, 10.0)
	var quedan := MAX_FALLOS - _ayuda
	_lbl_aviso.text = "✖ No salió bien: %s\nHe reiniciado el incidente con más ayuda. Te %s %d %s." % [
		motivo, "queda" if quedan == 1 else "quedan", quedan, "intento" if quedan == 1 else "intentos"]


## agotado = true cuando se superan los errores permitidos: el incidente se cierra
## igual (para no quedarse atascado), pero se muestra la solución y no da el logro.
func _ganar(agotado: bool = false) -> void:
	_con_tiempo = false
	if _tw_pulso != null and _tw_pulso.is_valid():
		_tw_pulso.kill()
	for h in _zona_juego.get_children():
		h.queue_free()
	_barra_tiempo.visible = false
	_lbl_tiempo.visible = false
	_lbl_aviso.text = ""
	Sonido.musica_terror(false, 1.5)
	if agotado:
		_lbl_titulo.text = "Intentos agotados: el equipo de TI contuvo el incidente"
		_lbl_icono.text = "✖"
		_lbl_icono.add_theme_color_override("font_color", Tema.AVISO)
		_estilo_panel.border_color = Tema.AVISO
		_matriz.color_base = Tema.AVISO
		var sol := Label.new()
		sol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sol.add_theme_color_override("font_color", Tema.AVISO)
		sol.text = "Te equivocaste %d veces, el máximo permitido. Esta era la solución:\n%s" % [MAX_FALLOS, _solucion()]
		_zona_juego.add_child(sol)
		Fx.aparecer(sol, 0.3, 0.97)
	else:
		_lbl_titulo.text = "Incidente contenido"
		_lbl_icono.text = "✔"
		_lbl_icono.add_theme_color_override("font_color", Tema.OK)
		_estilo_panel.border_color = Tema.OK
		_matriz.color_base = Tema.OK
		Sonido.tocar("ok")
		Fx.destello(self, Color(Tema.OK, 0.25))
		Estado.desbloquear("superviviente")

	var pct := 75 if Estado.mejoras.has("seguro") else 50
	var expl := Label.new()
	expl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	expl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	expl.text = "%s\n\nComo abriste el adjunto o enlace antes de verificar, la recompensa de este caso se reduce al %d %% y la reputación de la red baja un poco. Conservas tus créditos, tu experiencia y tus mejoras." % [str(_caso["explicacion"]), pct]
	_zona_juego.add_child(expl)
	Fx.aparecer(expl, 0.3, 0.97)

	var b := Button.new()
	b.text = "Continuar"
	b.theme_type_variation = "BotonOk"
	b.custom_minimum_size = Vector2(180, 42)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.pressed.connect(_terminar)
	_zona_juego.add_child(b)


func _solucion() -> String:
	if str(_caso.get("incidente", "")) == "contrasena":
		return "1) Cerrar las sesiones desconocidas, 2) cambiar la contraseña y 3) activar la verificación adicional. Primero se corta el acceso del atacante; reenviar el correo o ignorarlo empeora el problema."
	return "Poner en cuarentena «%s»: llegó por correo, se ejecutó a las 10:42 justo antes de la alarma, no tiene firma digital y abrió una conexión a internet." % str(_caso.get("adjunto", "el adjunto del correo"))


func _terminar() -> void:
	Sonido.musica_terror(false, 0.6)
	Estado.incidente_pendiente = ""
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	terminado.emit(str(_caso["id"]))
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)


func _exit_tree() -> void:
	# Por si se sale del incidente de otra forma (volver al menú, cerrar el juego).
	Sonido.musica_terror(false, 0.3)
