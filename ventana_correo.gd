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

var _lbl_progreso: Label
var _barra_progreso: ProgressBar
var _lbl_cuenta: Label
var _lbl_racha: Label
var _lista: ItemList
var _btn_extra: Button
var _scroll: ScrollContainer
var _detalle: VBoxContainer
var _avatar: Avatar
var _lbl_nombre: Label
var _lbl_direccion: Label
var _lbl_asunto: Label
var _lbl_cuerpo: Label
var _fila_enlace: HBoxContainer
var _btn_enlace: Button
var _lbl_destino: Label
var _fila_adjunto: HBoxContainer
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
	# --- Cabecera: turno, progreso y racha ---
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 12)
	contenido.add_child(cab)
	_lbl_progreso = Label.new()
	_lbl_progreso.theme_type_variation = "Titulo"
	_lbl_progreso.add_theme_font_size_override("font_size", 16)
	cab.add_child(_lbl_progreso)
	_barra_progreso = ProgressBar.new()
	_barra_progreso.show_percentage = false
	_barra_progreso.custom_minimum_size = Vector2(0, 8)
	_barra_progreso.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_barra_progreso.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(_barra_progreso)
	_lbl_cuenta = Label.new()
	_lbl_cuenta.theme_type_variation = "Suave"
	cab.add_child(_lbl_cuenta)
	_lbl_racha = Label.new()
	_lbl_racha.add_theme_color_override("font_color", Tema.AVISO)
	_lbl_racha.tooltip_text = "Aciertos seguidos: cada uno suma +10 % al premio (máx. +50 %)."
	_lbl_racha.mouse_filter = Control.MOUSE_FILTER_PASS
	cab.add_child(_lbl_racha)

	var cuerpo := HBoxContainer.new()
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 12)
	contenido.add_child(cuerpo)

	# --- Columna izquierda: lista de correos ---
	var izq := VBoxContainer.new()
	izq.custom_minimum_size = Vector2(250, 0)
	izq.add_theme_constant_override("separation", 8)
	cuerpo.add_child(izq)
	var t_bandeja := Label.new()
	t_bandeja.text = "📥  Bandeja de entrada"
	t_bandeja.theme_type_variation = "Suave"
	izq.add_child(t_bandeja)
	_lista = ItemList.new()
	_lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lista.item_selected.connect(_al_elegir)
	izq.add_child(_lista)
	_btn_extra = Button.new()
	_btn_extra.text = "Pedir encargo extra"
	_btn_extra.tooltip_text = "Correos adicionales para ganar más créditos. Se habilitan al terminar los principales."
	_btn_extra.pressed.connect(_pedir_encargo)
	izq.add_child(_btn_extra)

	# --- Columna derecha: detalle con desplazamiento ---
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cuerpo.add_child(_scroll)
	_detalle = VBoxContainer.new()
	_detalle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detalle.add_theme_constant_override("separation", 10)
	_scroll.add_child(_detalle)

	# Remitente y asunto.
	var cab_msj := HBoxContainer.new()
	cab_msj.add_theme_constant_override("separation", 10)
	_detalle.add_child(cab_msj)
	_avatar = Avatar.new()
	cab_msj.add_child(_avatar)
	var datos := VBoxContainer.new()
	datos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	datos.add_theme_constant_override("separation", 0)
	cab_msj.add_child(datos)
	_lbl_nombre = Label.new()
	_lbl_nombre.theme_type_variation = "Titulo"
	_lbl_nombre.add_theme_font_size_override("font_size", 16)
	datos.add_child(_lbl_nombre)
	_lbl_direccion = Label.new()
	_lbl_direccion.theme_type_variation = "Mono"
	_lbl_direccion.add_theme_font_size_override("font_size", 13)
	datos.add_child(_lbl_direccion)
	_lbl_asunto = _nueva_etiqueta()
	_lbl_asunto.add_theme_font_override("font", Tema.negrita())
	_lbl_asunto.add_theme_font_size_override("font_size", 19)
	_detalle.add_child(_lbl_asunto)

	# Cuerpo del mensaje, enlace y adjunto.
	var panel_cuerpo := PanelContainer.new()
	panel_cuerpo.theme_type_variation = "PanelHundido"
	_detalle.add_child(panel_cuerpo)
	var caja_cuerpo := VBoxContainer.new()
	caja_cuerpo.add_theme_constant_override("separation", 10)
	panel_cuerpo.add_child(caja_cuerpo)
	_lbl_cuerpo = _nueva_etiqueta()
	caja_cuerpo.add_child(_lbl_cuerpo)

	_fila_enlace = HBoxContainer.new()
	caja_cuerpo.add_child(_fila_enlace)
	_btn_enlace = Button.new()
	_btn_enlace.theme_type_variation = "BotonEnlace"
	_btn_enlace.tooltip_text = "Pasa el cursor para ver el destino real. Hacer clic abre el enlace."
	_btn_enlace.pressed.connect(_abrir_recurso.bind("enlace"))
	_btn_enlace.mouse_entered.connect(_mostrar_destino.bind(true))
	_btn_enlace.mouse_exited.connect(_mostrar_destino.bind(false))
	_fila_enlace.add_child(_btn_enlace)
	_lbl_destino = _nueva_etiqueta()
	_lbl_destino.add_theme_font_override("font", Tema.mono())
	_lbl_destino.add_theme_font_size_override("font_size", 13)
	_lbl_destino.add_theme_color_override("font_color", Tema.AVISO)
	caja_cuerpo.add_child(_lbl_destino)

	_fila_adjunto = HBoxContainer.new()
	caja_cuerpo.add_child(_fila_adjunto)
	_btn_adjunto = Button.new()
	_btn_adjunto.theme_type_variation = "BotonChip"
	_btn_adjunto.tooltip_text = "Abrir el archivo adjunto"
	_btn_adjunto.pressed.connect(_abrir_recurso.bind("adjunto"))
	_fila_adjunto.add_child(_btn_adjunto)

	_lbl_info = _nueva_etiqueta()
	_lbl_info.theme_type_variation = "Suave"
	caja_cuerpo.add_child(_lbl_info)

	# Examinar.
	var t_ex := Label.new()
	t_ex.text = "🔍  Examina cada parte del correo antes de decidir:"
	t_ex.theme_type_variation = "Suave"
	_detalle.add_child(t_ex)
	_fila_examinar = HFlowContainer.new()
	_fila_examinar.add_theme_constant_override("h_separation", 6)
	_fila_examinar.add_theme_constant_override("v_separation", 6)
	_detalle.add_child(_fila_examinar)

	_panel_pistas = PanelContainer.new()
	_panel_pistas.add_theme_stylebox_override("panel",
		Tema.caja(Color(Tema.PISTA, 0.07), Color(Tema.PISTA, 0.35), 8, 1, 12, 10))
	_detalle.add_child(_panel_pistas)
	_caja_pistas = VBoxContainer.new()
	_caja_pistas.add_theme_constant_override("separation", 6)
	_panel_pistas.add_child(_caja_pistas)

	# Chat con el compañero.
	_panel_chat = PanelContainer.new()
	_panel_chat.add_theme_stylebox_override("panel",
		Tema.caja(Color(Tema.ACENTO_2, 0.08), Color(Tema.ACENTO_2, 0.4), 8, 1, 12, 10))
	_detalle.add_child(_panel_chat)
	var cchat := VBoxContainer.new()
	cchat.add_theme_constant_override("separation", 4)
	_panel_chat.add_child(cchat)
	var tchat := Label.new()
	tchat.text = "💬  Chat con el compañero"
	tchat.theme_type_variation = "Titulo"
	tchat.add_theme_font_size_override("font_size", 14)
	tchat.add_theme_color_override("font_color", Tema.ACENTO_2)
	cchat.add_child(tchat)
	_lbl_chat = _nueva_etiqueta()
	cchat.add_child(_lbl_chat)

	# Acciones de decisión.
	_detalle.add_child(HSeparator.new())
	var acciones := HBoxContainer.new()
	acciones.add_theme_constant_override("separation", 8)
	_detalle.add_child(acciones)
	_btn_verificar = Button.new()
	_btn_verificar.text = "💬 Verificar con compañero"
	_btn_verificar.tooltip_text = "Confirma por otro canal antes de decidir. Es lo que haría un buen técnico."
	_btn_verificar.pressed.connect(_verificar)
	acciones.add_child(_btn_verificar)
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acciones.add_child(hueco)
	_btn_legitimo = Button.new()
	_btn_legitimo.text = "✔ Es legítimo"
	_btn_legitimo.theme_type_variation = "BotonOk"
	_btn_legitimo.pressed.connect(_decidir.bind(false))
	acciones.add_child(_btn_legitimo)
	_btn_reportar = Button.new()
	_btn_reportar.text = "⚑ Reportar"
	_btn_reportar.theme_type_variation = "BotonPeligro"
	_btn_reportar.pressed.connect(_decidir.bind(true))
	acciones.add_child(_btn_reportar)

	# Resultado.
	_panel_resultado = PanelContainer.new()
	_estilo_resultado = Tema.caja(Tema.PANEL_2, Tema.OK, 10, 2, 14, 12)
	_panel_resultado.add_theme_stylebox_override("panel", _estilo_resultado)
	_detalle.add_child(_panel_resultado)
	var cres := VBoxContainer.new()
	cres.add_theme_constant_override("separation", 6)
	_panel_resultado.add_child(cres)
	_lbl_sello = Label.new()
	_lbl_sello.add_theme_font_override("font", Tema.negrita())
	_lbl_sello.add_theme_font_size_override("font_size", 22)
	cres.add_child(_lbl_sello)
	_lbl_premio = _nueva_etiqueta()
	_lbl_premio.add_theme_color_override("font_color", Tema.AVISO)
	cres.add_child(_lbl_premio)
	_lbl_explicacion = _nueva_etiqueta()
	cres.add_child(_lbl_explicacion)


func _nueva_etiqueta() -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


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
	_lista.clear()
	var hechos := 0
	for i in casos.size():
		var c: Dictionary = casos[i]
		var est := _estado_de(c)
		var marca := "★  " if c.has("plantilla") else "●  "
		var color := Tema.TEXTO
		match est:
			"ok":
				marca = "✔  "
				color = Tema.OK
			"fallo":
				marca = "✖  "
				color = Tema.PELIGRO
			"incidente":
				marca = "⚠  "
				color = Tema.AVISO
		if est != "":
			hechos += 1
		var idx := _lista.add_item(marca + str(c["asunto"]))
		_lista.set_item_custom_fg_color(idx, color)
		_lista.set_item_tooltip(idx, "%s <%s>" % [c["remitente"], c["direccion"]])
		if not _actual.is_empty() and _actual.get("id", "") == c["id"]:
			elegido = i
		elif elegido == -1 and est == "" and _actual.is_empty():
			elegido = i
	_lbl_progreso.text = str(Contenido.TURNOS[Estado.turno]["titulo"])
	_barra_progreso.max_value = maxi(1, casos.size())
	_barra_progreso.value = hechos
	_lbl_cuenta.text = "%d/%d" % [hechos, casos.size()]
	_lbl_racha.text = "🔥 Racha x%d" % Estado.racha if Estado.racha >= 2 else ""
	_btn_extra.disabled = not _quedan_encargos() or _principales_pendientes()
	_btn_extra.text = "★ Pedir encargo extra (%d/%d)" % [Estado.encargos_turno, _max_encargos()]
	if elegido == -1 and casos.size() > 0:
		elegido = 0
	if elegido >= 0:
		_lista.select(elegido)
		_al_elegir(elegido)
	bandeja_cambiada.emit()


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
	_lbl_asunto.text = str(c["asunto"])
	_lbl_cuerpo.text = str(c["cuerpo"])

	var enlace: Dictionary = c.get("enlace", {})
	_fila_enlace.visible = not enlace.is_empty()
	_lbl_destino.text = ""
	if not enlace.is_empty():
		_btn_enlace.text = "🔗 " + str(enlace["texto"])
		if Estado.mejoras.has("vista_enlaces"):
			_lbl_destino.text = "🔎 Destino real: " + str(enlace["destino"])
	_lbl_destino.visible = _lbl_destino.text != ""

	var adj := str(c.get("adjunto", ""))
	_fila_adjunto.visible = adj != ""
	_btn_adjunto.text = "📎 " + adj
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
		b.theme_type_variation = "BotonChipActivo" if hecha else "BotonChip"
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
	var titulo_p := Label.new()
	titulo_p.text = "💡  Pistas encontradas"
	titulo_p.theme_type_variation = "Titulo"
	titulo_p.add_theme_font_size_override("font_size", 14)
	titulo_p.add_theme_color_override("font_color", Tema.PISTA)
	_caja_pistas.add_child(titulo_p)
	for z in zonas:
		for p in _actual["pistas"]:
			if p["zona"] != z:
				continue
			var l := _nueva_etiqueta()
			l.add_theme_color_override("font_color", Tema.PISTA)
			_caja_pistas.add_child(l)
			var texto := "%s %s: %s" % [ICONOS_ZONA[z], ZONAS[z], p["texto"]]
			if animar and z == _ultima_zona:
				Fx.escribir(l, texto, 110.0)
			else:
				l.text = texto
	if not Estado.mejoras.has("cuaderno") and vistas.size() > 1:
		var consejo := _nueva_etiqueta()
		consejo.theme_type_variation = "Suave"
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
	var color := Tema.OK
	var sello := "✔  CORRECTO"
	if est == "fallo":
		color = Tema.PELIGRO
		sello = "✖  DECISIÓN INCORRECTA"
	elif est == "incidente":
		color = Tema.AVISO
		sello = "⚠  INCIDENTE CONTENIDO"
	_estilo_resultado.border_color = color
	_estilo_resultado.bg_color = Color(color, 0.08)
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
