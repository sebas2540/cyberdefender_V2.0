class_name VentanaTurno
extends VentanaBase
## Estado del turno: estadísticas, cierre con estrellas, avance, evaluación final
## y registro de decisiones.

signal guardar_y_salir
signal ver_final

var _lbl_titulo: Label
var _lbl_intro: Label
var _lbl_estado: Label
var _tarjetas := {}
var _panel_estrellas: PanelContainer
var _lbl_estrellas: Label
var _btn_cerrar: Button
var _btn_siguiente: Button
var _btn_final: Button
var _btn_salir: Button
var _registro: RichTextLabel


func _construir_contenido() -> void:
	_lbl_titulo = Label.new()
	_lbl_titulo.theme_type_variation = "Titulo"
	_lbl_titulo.add_theme_font_size_override("font_size", 22)
	contenido.add_child(_lbl_titulo)

	_lbl_intro = Label.new()
	_lbl_intro.theme_type_variation = "Suave"
	_lbl_intro.add_theme_font_size_override("font_size", 14)
	_lbl_intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contenido.add_child(_lbl_intro)

	# Tarjetas de estadísticas.
	var fila_t := HBoxContainer.new()
	fila_t.add_theme_constant_override("separation", 8)
	contenido.add_child(fila_t)
	for d in [["correos", "✉ Correos", Tema.ACENTO], ["ok", "✔ Aciertos", Tema.OK],
			["incidente", "⚠ Incidentes", Tema.AVISO], ["creditos", "₵ Créditos", Tema.AVISO]]:
		var p := PanelContainer.new()
		p.theme_type_variation = "PanelTarjeta"
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila_t.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		p.add_child(v)
		var l1 := Label.new()
		l1.text = d[1]
		l1.theme_type_variation = "Suave"
		v.add_child(l1)
		var l2 := Label.new()
		l2.add_theme_font_override("font", Tema.negrita())
		l2.add_theme_font_size_override("font_size", 24)
		l2.add_theme_color_override("font_color", d[2])
		v.add_child(l2)
		_tarjetas[d[0]] = l2

	_lbl_estado = Label.new()
	_lbl_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contenido.add_child(_lbl_estado)

	_panel_estrellas = PanelContainer.new()
	_panel_estrellas.add_theme_stylebox_override("panel",
		Tema.caja(Color(Tema.AVISO, 0.08), Color(Tema.AVISO, 0.4), 10, 1, 14, 6))
	contenido.add_child(_panel_estrellas)
	var fe := HBoxContainer.new()
	fe.add_theme_constant_override("separation", 12)
	_panel_estrellas.add_child(fe)
	var te := Label.new()
	te.text = "Evaluación del turno:"
	te.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fe.add_child(te)
	_lbl_estrellas = Label.new()
	_lbl_estrellas.add_theme_font_size_override("font_size", 30)
	_lbl_estrellas.add_theme_color_override("font_color", Tema.AVISO)
	fe.add_child(_lbl_estrellas)

	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	contenido.add_child(fila)
	_btn_cerrar = _boton(fila, "🔒 Cerrar turno", "BotonAcento", _cerrar_turno)
	_btn_siguiente = _boton(fila, "▶ Comenzar siguiente turno", "BotonOk", _siguiente)
	_btn_final = _boton(fila, "🏆 Ver evaluación final", "BotonAcento", _ver_final)
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(hueco)
	_btn_salir = _boton(fila, "💾 Guardar y salir", "", _salir)

	contenido.add_child(HSeparator.new())
	var t := Label.new()
	t.text = "📋  Registro de decisiones (lo más reciente arriba)"
	t.theme_type_variation = "Titulo"
	t.add_theme_font_size_override("font_size", 15)
	contenido.add_child(t)

	_registro = RichTextLabel.new()
	_registro.bbcode_enabled = true
	_registro.scroll_active = true
	_registro.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_registro.custom_minimum_size = Vector2(0, 110)
	contenido.add_child(_registro)


func _boton(padre: Control, texto: String, variacion: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	if variacion != "":
		b.theme_type_variation = variacion
	b.pressed.connect(accion)
	padre.add_child(b)
	return b


func al_abrir() -> void:
	refrescar()


func _pendientes() -> int:
	var n := 0
	for c in Contenido.casos_del_turno(Estado.turno):
		if not Estado.mision_hecha(c["id"]):
			n += 1
	return n


func refrescar() -> void:
	var info: Dictionary = Contenido.TURNOS[Estado.turno]
	_lbl_titulo.text = "%s   (%d de %d)" % [info["titulo"], Estado.turno, Estado.TURNO_MAXIMO]
	_lbl_intro.text = str(info["intro"])

	var total := Contenido.casos_del_turno(Estado.turno).size()
	var faltan := _pendientes()
	var ultimo: bool = Estado.turno >= Estado.TURNO_MAXIMO
	var st := Estado.estadisticas_turno(Estado.turno)
	_tarjetas["correos"].text = "%d/%d" % [total - faltan, total]
	_tarjetas["ok"].text = str(st["ok"])
	_tarjetas["incidente"].text = str(st["incidente"])
	_tarjetas["creditos"].text = str(st["creditos"])

	if Estado.turno_cerrado:
		if ultimo:
			_lbl_estado.text = "🏁 ¡Terminaste todos los turnos! Mira tu evaluación final y repasa tu registro: es la mejor forma de aprender de cada caso."
		else:
			_lbl_estado.text = "✔ Turno cerrado y guardado. Cuando quieras, comienza el siguiente."
	elif faltan > 0:
		_lbl_estado.text = "Misiones pendientes: %d de %d. Resuélvelas en ✉ Correo para poder cerrar el turno." % [faltan, total]
	else:
		_lbl_estado.text = "✔ Todas las misiones principales están resueltas. Ya puedes cerrar el turno."

	_panel_estrellas.visible = Estado.turno_cerrado
	if Estado.turno_cerrado:
		_lbl_estrellas.text = _texto_estrellas(Estado.estrellas_turno(Estado.turno))
	_btn_cerrar.disabled = Estado.turno_cerrado or faltan > 0
	_btn_cerrar.visible = not Estado.turno_cerrado
	_btn_siguiente.visible = Estado.turno_cerrado and not ultimo
	_btn_final.visible = Estado.turno_cerrado and ultimo
	_registro.text = _texto_registro()


func _texto_estrellas(n: int) -> String:
	return "★".repeat(n) + "☆".repeat(3 - n)


func _texto_registro() -> String:
	if Estado.decisiones.is_empty():
		return "[color=#%s]Todavía no has tomado decisiones.[/color]" % Tema.hex(Tema.TEXTO_SUAVE)
	var lineas := []
	for i in range(Estado.decisiones.size() - 1, -1, -1):
		var d: Dictionary = Estado.decisiones[i]
		var bien := bool(d.get("acierto", false))
		var color := Tema.hex(Tema.OK if bien else Tema.PELIGRO)
		lineas.append("[color=#%s]%s[/color]  [color=#%s]Turno %d[/color] · [b]%s[/b] · %s" % [
			color, "✔" if bien else "✖", Tema.hex(Tema.TEXTO_SUAVE), int(d.get("turno", 0)),
			_nombre_caso(str(d.get("caso", ""))), str(d.get("decision", ""))])
	return "\n".join(lineas)


func _nombre_caso(id: String) -> String:
	var c: Dictionary = Contenido.caso_por_id(id)
	if c.is_empty():
		return "Encargo extra"
	return str(c["asunto"])


func _cerrar_turno() -> void:
	Estado.cerrar_turno()
	refrescar()
	_animar_estrellas(Estado.estrellas_turno(Estado.turno))


func _animar_estrellas(n: int) -> void:
	_lbl_estrellas.text = "☆☆☆"
	Fx.aparecer(_panel_estrellas, 0.3, 0.9)
	for i in n:
		await get_tree().create_timer(0.38).timeout
		if not is_instance_valid(_lbl_estrellas):
			return
		_lbl_estrellas.text = _texto_estrellas(i + 1)
		Sonido.tocar("moneda", 0.0, 1.0 + i * 0.18)
		Fx.pulso(_lbl_estrellas, 1.3)
	if n == 3:
		Sonido.tocar("logro")
		Confeti.lanzar(Fx.capa, global_position + Vector2(size.x / 2.0, 200.0), 80)


func _siguiente() -> void:
	Estado.avanzar_turno()
	refrescar()


func _ver_final() -> void:
	ver_final.emit()


func _salir() -> void:
	Estado.guardar()
	guardar_y_salir.emit()
