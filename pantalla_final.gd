class_name PantallaFinal
extends Control
## Evaluación final tras cerrar el último turno: nota (S-D), estadísticas,
## estrellas de cada turno y logros.

signal volver_menu

var _panel: PanelContainer
var _lbl_letra: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var nota := Estado.nota_final()
	var color: Color = nota["color"]

	var fondo := FondoCyber.new()
	fondo.color_base = color
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(640, 0)
	var est := Tema.caja(Color(Tema.PANEL, 0.96), color, 14, 2, 28, 22)
	est.shadow_color = Color(color, 0.3)
	est.shadow_size = 30
	_panel.add_theme_stylebox_override("panel", est)
	centro.add_child(_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_panel.add_child(col)

	var cab := Label.new()
	cab.text = "EVALUACIÓN FINAL DEL TÉCNICO"
	cab.theme_type_variation = "Suave"
	cab.add_theme_font_size_override("font_size", 15)
	cab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(cab)

	_lbl_letra = Label.new()
	_lbl_letra.text = str(nota["letra"])
	_lbl_letra.add_theme_font_override("font", Tema.negrita())
	_lbl_letra.add_theme_font_size_override("font_size", 110)
	_lbl_letra.add_theme_color_override("font_color", color)
	_lbl_letra.add_theme_color_override("font_outline_color", Color(color, 0.3))
	_lbl_letra.add_theme_constant_override("outline_size", 18)
	_lbl_letra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_lbl_letra)

	var tit := Label.new()
	tit.text = str(nota["titulo"])
	tit.theme_type_variation = "TituloGrande"
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(tit)

	var puntaje := Label.new()
	puntaje.text = "Puntuación global: %d / 100" % int(nota["puntaje"])
	puntaje.theme_type_variation = "Suave"
	puntaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(puntaje)

	col.add_child(HSeparator.new())

	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 30)
	rejilla.add_theme_constant_override("v_separation", 6)
	rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(rejilla)
	_dato(rejilla, "✔ Correos acertados", "%d de %d (%d %%)" % [nota["aciertos"], nota["total"], nota["porcentaje"]])
	_dato(rejilla, "🛡 Reputación de la red", "%d %%" % Estado.reputacion)
	_dato(rejilla, "⭐ Nivel alcanzado", "%d  (%d XP)" % [Estado.nivel(), Estado.experiencia])
	_dato(rejilla, "🔥 Mejor racha", str(Estado.mejor_racha))
	_dato(rejilla, "₵ Créditos actuales", str(Estado.creditos))
	_dato(rejilla, "🏆 Logros", "%d de %d" % [Estado.logros.size(), Logros.LISTA.size()])
	_dato(rejilla, "⚡ Récord del Escáner", str(Estado.mejor_escaner))

	var estrellas := []
	for t in range(1, Estado.TURNO_MAXIMO + 1):
		var n := Estado.estrellas_turno(t)
		estrellas.append("T%d %s" % [t, "★".repeat(n) + "☆".repeat(3 - n)])
	var le := Label.new()
	le.text = "   ".join(estrellas)
	le.add_theme_color_override("font_color", Tema.AVISO)
	le.add_theme_font_size_override("font_size", 18)
	le.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(le)

	var consejo := Label.new()
	consejo.text = _consejo(str(nota["letra"]))
	consejo.theme_type_variation = "Suave"
	consejo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	consejo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(consejo)

	var botones := HBoxContainer.new()
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	botones.add_theme_constant_override("separation", 12)
	col.add_child(botones)
	var b1 := Button.new()
	b1.text = "Seguir en el escritorio"
	b1.pressed.connect(_cerrar)
	botones.add_child(b1)
	var b2 := Button.new()
	b2.text = "🏠 Volver al menú"
	b2.theme_type_variation = "BotonAcento"
	b2.pressed.connect(func(): volver_menu.emit())
	botones.add_child(b2)

	_animar(str(nota["letra"]))


func _dato(padre: Control, nombre: String, valor: String) -> void:
	var a := Label.new()
	a.text = nombre
	a.theme_type_variation = "Suave"
	a.add_theme_font_size_override("font_size", 15)
	padre.add_child(a)
	var b := Label.new()
	b.text = valor
	b.add_theme_font_override("font", Tema.negrita())
	padre.add_child(b)


func _consejo(letra: String) -> String:
	match letra:
		"S":
			return "Impecable. Detectas las trampas y confías en lo legítimo. ¡La red está en buenas manos!"
		"A":
			return "Muy buen trabajo. Repasa en el registro los pocos casos que se te escaparon."
		"B":
			return "Buen nivel. Examinar todas las pistas y verificar antes de decidir te llevará más alto."
		"C":
			return "Vas por buen camino. Revisa la Guía: la sección «Señales de alerta» te ayudará mucho."
		_:
			return "Cada error es una lección. Empieza una nueva partida aplicando lo aprendido: ¡puedes mejorar mucho!"


func _animar(letra: String) -> void:
	Fx.aparecer(_panel, 0.4, 0.85)
	await get_tree().create_timer(0.45).timeout
	if not is_instance_valid(_lbl_letra):
		return
	_lbl_letra.pivot_offset = _lbl_letra.size / 2.0
	Sonido.tocar("nivel")
	if Fx.animaciones():
		_lbl_letra.scale = Vector2(3, 3)
		_lbl_letra.modulate.a = 0.0
		var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_lbl_letra, "scale", Vector2.ONE, 0.5)
		tw.tween_property(_lbl_letra, "modulate:a", 1.0, 0.3)
	if letra in ["S", "A", "B"]:
		await get_tree().create_timer(0.35).timeout
		if is_instance_valid(self):
			Confeti.lanzar(self, global_position + Vector2(size.x / 2.0, size.y * 0.3), 140)


func _cerrar() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
	tw.tween_callback(queue_free)
