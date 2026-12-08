class_name VentanaLogros
extends VentanaBase
## Vitrina de logros: los conseguidos brillan; los pendientes muestran qué hay que hacer.

var _lbl_resumen: Label
var _barra_logros: ProgressBar
var _rejilla: GridContainer


func _construir_contenido() -> void:
	_lbl_resumen = Label.new()
	_lbl_resumen.theme_type_variation = "Titulo"
	contenido.add_child(_lbl_resumen)
	_barra_logros = ProgressBar.new()
	_barra_logros.show_percentage = false
	_barra_logros.custom_minimum_size = Vector2(0, 10)
	_barra_logros.add_theme_stylebox_override("fill", Tema.caja(Tema.AVISO, Tema.TRANSPARENTE, 4, 0, 0, 0))
	contenido.add_child(_barra_logros)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contenido.add_child(scroll)
	_rejilla = GridContainer.new()
	_rejilla.columns = 2
	_rejilla.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rejilla.add_theme_constant_override("h_separation", 8)
	_rejilla.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_rejilla)


func al_abrir() -> void:
	refrescar()


func refrescar() -> void:
	var total := Logros.LISTA.size()
	var tengo := 0
	for hijo in _rejilla.get_children():
		_rejilla.remove_child(hijo)
		hijo.queue_free()
	var i := 0
	for d in Logros.LISTA:
		var ok := Estado.logros.has(d["id"])
		if ok:
			tengo += 1
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.add_theme_stylebox_override("panel", Tema.caja(
			Color(Tema.AVISO, 0.09) if ok else Tema.PANEL_2,
			Color(Tema.AVISO, 0.7) if ok else Tema.BORDE, 8, 1, 12, 10))
		_rejilla.add_child(p)
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 10)
		p.add_child(fila)
		var ico := Label.new()
		ico.text = str(d["icono"]) if ok else "🔒"
		ico.custom_minimum_size = Vector2(40, 0)
		ico.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ico.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ico.add_theme_font_size_override("font_size", 28)
		fila.add_child(ico)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 2)
		fila.add_child(col)
		var n := Label.new()
		n.text = str(d["nombre"])
		n.add_theme_font_override("font", Tema.negrita())
		n.add_theme_color_override("font_color", Tema.AVISO if ok else Tema.TEXTO)
		col.add_child(n)
		var ds := Label.new()
		ds.text = str(d["desc"])
		ds.theme_type_variation = "Suave"
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.custom_minimum_size = Vector2(200, 0)
		col.add_child(ds)
		if not ok:
			p.modulate = Color(1, 1, 1, 0.6)
		Fx.aparecer(p, 0.25, 0.92, i * 0.03)
		i += 1
	_lbl_resumen.text = "🏆  %d de %d logros desbloqueados" % [tengo, total]
	_barra_logros.max_value = total
	_barra_logros.value = tengo
