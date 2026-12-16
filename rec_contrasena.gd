class_name RecContrasena
extends VBoxContainer
## Minijuego: contener el robo de una contraseña aplicando acciones en orden lógico.
## Orden correcto: cerrar sesiones desconocidas -> cambiar contraseña -> verificación adicional.

signal acierto
signal fallo(motivo: String)

const ACCIONES := {
	"sesiones": "🚪 Cerrar sesiones desconocidas",
	"clave": "🔑 Cambiar la contraseña",
	"verificacion": "📱 Activar verificación adicional",
	"reenviar": "📤 Reenviar el correo a todos para avisar",
	"ignorar": "😴 No hacer nada: seguro es una falsa alarma",
}
const CORTO := {
	"sesiones": "Sesiones cerradas",
	"clave": "Contraseña nueva",
	"verificacion": "Verificación activa",
}
const ORDEN := ["sesiones", "clave", "verificacion"]

var _hechas: Array = []
var _botones := {}
var _pasos: Array = []
var _lbl_sesion_mala: Label
var _ayuda := 0


func configurar(_caso: Dictionary, ayuda: int) -> void:
	_ayuda = ayuda
	add_theme_constant_override("separation", 10)

	var alerta := PanelContainer.new()
	alerta.add_theme_stylebox_override("panel",
		Tema.caja(Color(Tema.PELIGRO, 0.1), Color(Tema.PELIGRO, 0.5), 8, 1, 12, 8))
	add_child(alerta)
	var enun := Label.new()
	enun.text = "🔓 ALERTA · Escribiste tu contraseña en una página falsa. Alguien más está usando tu cuenta.\nAplica las acciones adecuadas en el orden correcto."
	enun.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alerta.add_child(enun)

	# Sesiones activas.
	var ses := PanelContainer.new()
	ses.theme_type_variation = "PanelHundido"
	add_child(ses)
	var cs := VBoxContainer.new()
	cs.add_theme_constant_override("separation", 4)
	ses.add_child(cs)
	var ts := Label.new()
	ts.text = "Sesiones activas de tu cuenta"
	ts.theme_type_variation = "Suave"
	cs.add_child(ts)
	var s1 := Label.new()
	s1.text = "🖥  Tu equipo (oficina) · activa ahora"
	s1.add_theme_color_override("font_color", Tema.OK)
	cs.add_child(s1)
	_lbl_sesion_mala = Label.new()
	_lbl_sesion_mala.text = "❓  Dispositivo desconocido · dirección externa · hace 3 min"
	_lbl_sesion_mala.add_theme_color_override("font_color", Tema.PELIGRO)
	cs.add_child(_lbl_sesion_mala)

	if _ayuda >= 1:
		var pista := Label.new()
		pista.text = "💡 Ayuda: primero corta el acceso del atacante, luego cambia la llave y, al final, refuerza la puerta."
		pista.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pista.add_theme_color_override("font_color", Tema.PISTA)
		add_child(pista)

	# Casillas de progreso (1, 2, 3).
	var fila_pasos := HBoxContainer.new()
	fila_pasos.add_theme_constant_override("separation", 8)
	add_child(fila_pasos)
	for i in ORDEN.size():
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var est := Tema.caja(Tema.PANEL_2, Tema.BORDE, 8, 1, 10, 8)
		p.add_theme_stylebox_override("panel", est)
		fila_pasos.add_child(p)
		var l := Label.new()
		l.text = "Paso %d" % (i + 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_color", Tema.TEXTO_SUAVE)
		p.add_child(l)
		_pasos.append({"panel": p, "estilo": est, "etiqueta": l})

	# Acciones.
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 8)
	rejilla.add_theme_constant_override("v_separation", 8)
	add_child(rejilla)
	var claves := ACCIONES.keys()
	claves.shuffle()
	for k in claves:
		var b := Button.new()
		b.text = ACCIONES[k]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 40)
		b.pressed.connect(_aplicar.bind(k))
		# Con más ayuda se descartan las dos acciones que no sirven.
		if _ayuda >= 2 and (k == "reenviar" or k == "ignorar"):
			b.disabled = true
			b.tooltip_text = "Descartada por la ayuda"
		rejilla.add_child(b)
		_botones[k] = b


func _aplicar(clave: String) -> void:
	if clave == "reenviar":
		fallo.emit("Reenviar un correo falso lo propaga a más compañeros. Nunca se reenvía: se reporta.")
		return
	if clave == "ignorar":
		fallo.emit("Ignorarlo deja al atacante dentro con tu sesión abierta.")
		return
	var esperado: String = ORDEN[_hechas.size()]
	if clave != esperado:
		fallo.emit("Ese paso todavía no va: mientras la sesión desconocida siga abierta, el atacante conserva el acceso. Piensa qué corta primero su entrada.")
		return
	_hechas.append(clave)
	var b: Button = _botones[clave]
	b.disabled = true
	var paso: Dictionary = _pasos[_hechas.size() - 1]
	var est: StyleBoxFlat = paso["estilo"]
	est.bg_color = Tema.solido(Color(Tema.OK, 0.15))
	est.border_color = Tema.OK
	var l: Label = paso["etiqueta"]
	l.text = "✔ " + str(CORTO[clave])
	l.add_theme_color_override("font_color", Tema.OK)
	Fx.pulso(paso["panel"], 1.08)
	Sonido.tocar("acierto_corto", 0.0, 1.0 + _hechas.size() * 0.1)
	if clave == "sesiones":
		_lbl_sesion_mala.text = "🚫  Dispositivo desconocido · sesión cerrada"
		_lbl_sesion_mala.add_theme_color_override("font_color", Tema.TEXTO_SUAVE)
	if _hechas.size() == ORDEN.size():
		for k in _botones:
			(_botones[k] as Button).disabled = true
		await get_tree().create_timer(0.4).timeout
		if is_inside_tree():
			acierto.emit()
