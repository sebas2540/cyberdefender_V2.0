class_name RecAdjunto
extends VBoxContainer
## Minijuego: localizar el archivo que originó la alarma y ponerlo en cuarentena.
## No se muestra la solución: hay que cruzar hora, origen, actividad y firma.

signal acierto
signal fallo(motivo: String)

var _archivos: Array = []
var _lista: ItemList
var _ficha: RichTextLabel
var _btn: Button
var _ayuda := 0


func configurar(caso: Dictionary, ayuda: int) -> void:
	_ayuda = ayuda
	add_theme_constant_override("separation", 10)

	var alerta := PanelContainer.new()
	alerta.add_theme_stylebox_override("panel",
		Tema.caja(Color(Tema.PELIGRO, 0.1), Color(Tema.PELIGRO, 0.5), 8, 1, 12, 8))
	add_child(alerta)
	var enun := Label.new()
	enun.text = "🚨 ALARMA 10:47 · Conexión externa no autorizada desde este equipo.\nRevisa el registro de actividad y elige el archivo que la originó."
	enun.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alerta.add_child(enun)

	if _ayuda >= 1:
		var pista := Label.new()
		pista.text = "💡 Ayuda: busca el archivo que llegó por correo y actuó justo antes de la alarma. Compara hora, origen y firma."
		pista.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pista.add_theme_color_override("font_color", Tema.PISTA)
		add_child(pista)

	_archivos = [
		{"n": "informe_ventas.xlsx", "hora": "09:15", "origen": "Carpeta interna del área",
		 "act": "Lectura normal por parte del usuario", "firma": "Archivo de la empresa", "malo": false},
		{"n": str(caso.get("adjunto", "archivo_desconocido")), "hora": "10:42",
		 "origen": "Correo de " + str(caso["direccion"]),
		 "act": "Se ejecutó y abrió una conexión a internet", "firma": "Sin firma digital", "malo": true},
		{"n": "actualizacion_antivirus.exe", "hora": "10:30", "origen": "Soporte TI (tarea programada)",
		 "act": "Instaló una actualización", "firma": "Firmado por la empresa", "malo": false},
		{"n": "foto_equipo.png", "hora": "10:20", "origen": "Memoria USB personal",
		 "act": "Solo se mostró una imagen", "firma": "No ejecutable", "malo": false},
		{"n": "respaldo_semana.zip", "hora": "10:44", "origen": "Servidor de respaldo",
		 "act": "Copia programada, sin conexión externa", "firma": "Firmado por la empresa", "malo": false},
	]
	if str(caso.get("adjunto", "")) == "":
		# Si el incidente llegó por un enlace, el culpable es lo que se descargó desde él.
		_archivos[1]["n"] = "descarga_temporal.tmp.exe"
	_archivos.shuffle()

	var cuerpo := HBoxContainer.new()
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 12)
	add_child(cuerpo)

	var izq := VBoxContainer.new()
	izq.custom_minimum_size = Vector2(300, 0)
	cuerpo.add_child(izq)
	var t := Label.new()
	t.text = "📂 Registro de actividad"
	t.theme_type_variation = "Suave"
	izq.add_child(t)
	_lista = ItemList.new()
	_lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista.item_selected.connect(_al_elegir)
	izq.add_child(_lista)
	var descartados := 0
	for i in _archivos.size():
		var a: Dictionary = _archivos[i]
		_lista.add_item("%s  %s   %s" % [a["hora"], _icono_archivo(str(a["n"])), a["n"]])
		# Con más ayuda se descartan dos archivos claramente inocentes.
		if _ayuda >= 2 and not a["malo"] and descartados < 2 and a["n"] != "respaldo_semana.zip":
			_lista.set_item_disabled(i, true)
			_lista.set_item_tooltip(i, "Descartado por la ayuda")
			descartados += 1

	var der := PanelContainer.new()
	der.theme_type_variation = "PanelHundido"
	der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cuerpo.add_child(der)
	_ficha = RichTextLabel.new()
	_ficha.bbcode_enabled = true
	_ficha.scroll_active = true
	der.add_child(_ficha)

	_btn = Button.new()
	_btn.text = "☣  Poner en cuarentena el archivo elegido"
	_btn.theme_type_variation = "BotonPeligro"
	_btn.custom_minimum_size = Vector2(0, 42)
	_btn.disabled = true
	_btn.pressed.connect(_confirmar)
	add_child(_btn)
	_actualizar_ficha()


func _icono_archivo(n: String) -> String:
	var ext := n.get_extension().to_lower()
	match ext:
		"xlsx", "xls", "xlsm":
			return "📊"
		"png", "jpg", "jpeg":
			return "🖼"
		"zip":
			return "🗜"
		"pdf":
			return "📄"
		"doc", "docx", "docm":
			return "📝"
		_:
			return "⚙"


func _al_elegir(_i: int) -> void:
	_btn.disabled = false
	_actualizar_ficha()
	if Fx.animaciones():
		_ficha.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_ficha, "modulate:a", 1.0, 0.15)


func _texto(a: Dictionary) -> String:
	var gris := Tema.hex(Tema.TEXTO_SUAVE)
	return "[font_size=17][b]%s %s[/b][/font_size]\n[color=#%s]Hora:[/color] %s\n[color=#%s]Origen:[/color] %s\n[color=#%s]Actividad:[/color] %s\n[color=#%s]Firma:[/color] %s" % [
		_icono_archivo(str(a["n"])), a["n"], gris, a["hora"], gris, a["origen"], gris, a["act"], gris, a["firma"]]


func _actualizar_ficha() -> void:
	var sel := _lista.get_selected_items()
	if Estado.mejoras.has("analisis_multiple"):
		# Con la mejora, se comparan todos los archivos a la vez.
		var partes := []
		for a in _archivos:
			partes.append(_texto(a))
		var cab := "[color=#%s]🧪 Análisis múltiple activo: comparas todos los archivos.[/color]\n\n" % Tema.hex(Tema.PISTA)
		_ficha.text = cab + "\n\n".join(partes)
	elif sel.is_empty():
		_ficha.text = "[color=#%s]Selecciona un archivo del registro para ver su ficha.[/color]" % Tema.hex(Tema.TEXTO_SUAVE)
	else:
		_ficha.text = _texto(_archivos[sel[0]])


func _confirmar() -> void:
	var sel := _lista.get_selected_items()
	if sel.is_empty():
		return
	if _archivos[sel[0]]["malo"]:
		acierto.emit()
	else:
		fallo.emit("Ese archivo no causó la conexión externa: su hora, su origen o su firma no encajan con la alarma.")
