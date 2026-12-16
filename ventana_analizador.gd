class_name VentanaAnalizador
extends VentanaBase
## Minijuego "Escáner rápido": aparecen enlaces, archivos y remitentes; hay que
## clasificarlos como seguros o peligrosos antes de que acabe el tiempo.
## Los aciertos seguidos suben el combo; cada error resta 3 segundos y explica el porqué.
## Las 2 primeras partidas de cada turno dan créditos; después solo XP (para practicar).

const DURACION := 30.0
const PARTIDAS_PREMIADAS := 2

const ELEMENTOS := [
	{"t": "https://intranet.empresa.local/noticias", "tipo": "Enlace", "malo": false, "por": "Dominio interno correcto (empresa.local)."},
	{"t": "informe_ventas_q3.xlsx", "tipo": "Archivo", "malo": false, "por": "Hoja de cálculo normal, sin macros."},
	{"t": "rrhh@empresa.local", "tipo": "Remitente", "malo": false, "por": "Dirección interna de Recursos Humanos."},
	{"t": "https://nube.empresa.local/doc/4471", "tipo": "Enlace", "malo": false, "por": "Servicio interno de la empresa."},
	{"t": "foto_aniversario.jpg", "tipo": "Archivo", "malo": false, "por": "Imagen normal, con una sola extensión."},
	{"t": "manual_impresora.pdf", "tipo": "Archivo", "malo": false, "por": "PDF real, sin doble extensión."},
	{"t": "soporte@empresa.local", "tipo": "Remitente", "malo": false, "por": "Es el dominio real de Soporte TI."},
	{"t": "presentacion_clientes.pptx", "tipo": "Archivo", "malo": false, "por": "Presentación sin macros (.pptx, no .pptm)."},
	{"t": "https://www.bancoandino.ec", "tipo": "Enlace", "malo": false, "por": "Dominio oficial del banco."},
	{"t": "carlos.vega@empresa.local", "tipo": "Remitente", "malo": false, "por": "Compañero con dirección interna."},
	{"t": "acta_reunion.docx", "tipo": "Archivo", "malo": false, "por": "Documento de Word sin macros."},
	{"t": "notas_reunion.txt", "tipo": "Archivo", "malo": false, "por": "Texto plano: no puede ejecutar nada."},
	{"t": "https://empresa.local/vacaciones", "tipo": "Enlace", "malo": false, "por": "Página interna de la empresa."},
	{"t": "factura_octubre.pdf.exe", "tipo": "Archivo", "malo": true, "por": "Doble extensión: en realidad es un programa (.exe)."},
	{"t": "https://empresa-1ocal.com/login", "tipo": "Enlace", "malo": true, "por": "Usa un 1 en lugar de la l: dominio falso."},
	{"t": "comprobante_pago.scr", "tipo": "Archivo", "malo": true, "por": ".scr es un ejecutable disfrazado."},
	{"t": "CV_candidato.docm", "tipo": "Archivo", "malo": true, "por": ".docm trae macros que pueden ejecutar código."},
	{"t": "https://bancoandino.ec.verifica-cuenta.xyz", "tipo": "Enlace", "malo": true, "por": "El dominio real es verifica-cuenta.xyz; lo de delante es un disfraz."},
	{"t": "ayuda@empresa-soporte.info", "tipo": "Remitente", "malo": true, "por": "No es empresa.local: imita a Soporte TI."},
	{"t": "foto_fiesta.jpg.js", "tipo": "Archivo", "malo": true, "por": "Termina en .js: es un script, no una foto."},
	{"t": "http://paypa1-seguro.top/acceso", "tipo": "Enlace", "malo": true, "por": "Imita una marca con un 1 y usa un dominio .top."},
	{"t": "laura.rios.gerencia@mail-rapido.net", "tipo": "Remitente", "malo": true, "por": "La gerente usaría su correo de la empresa."},
	{"t": "actualizacion_urgente.bat", "tipo": "Archivo", "malo": true, "por": ".bat ejecuta comandos en el equipo."},
	{"t": "planilla_sueldos.xlsm", "tipo": "Archivo", "malo": true, "por": ".xlsm contiene macros: inesperado y arriesgado."},
	{"t": "https://empresa.local.login-seguro.net", "tipo": "Enlace", "malo": true, "por": "El dominio real es login-seguro.net."},
	{"t": "premio_ganador.lnk", "tipo": "Archivo", "malo": true, "por": "Un acceso directo (.lnk) puede lanzar comandos ocultos."},
	{"t": "seguridad@banco-andino-verifica.xyz", "tipo": "Remitente", "malo": true, "por": "Dominio .xyz que no es el del banco."},
]

var _jugando := false
var _tiempo := 0.0
var _puntos := 0
var _combo := 0
var _aciertos := 0
var _errores := 0
var _cola: Array = []
var _elemento: Dictionary = {}

var _pantalla_inicio: VBoxContainer
var _pantalla_juego: VBoxContainer
var _pantalla_fin: VBoxContainer
var _lbl_inicio_info: Label
var _lbl_puntos: Label
var _lbl_combo: Label
var _barra_tiempo: ProgressBar
var _estilo_relleno: StyleBoxFlat
var _tarjeta: PanelContainer
var _estilo_tarjeta: StyleBoxFlat
var _lbl_tipo: Label
var _lbl_elemento: Label
var _lbl_feedback: Label
var _lbl_fin_titulo: Label
var _lbl_fin_detalle: Label


func _construir_contenido() -> void:
	# --- Inicio ---
	_pantalla_inicio = _pantalla()
	var t := Label.new()
	t.text = "⚡  Escáner rápido"
	t.theme_type_variation = "TituloGrande"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pantalla_inicio.add_child(t)
	var d := Label.new()
	d.text = "Aparecerán enlaces, archivos y remitentes. Clasifícalos lo más rápido que puedas.\n\n✔ Seguro  →  tecla ← o A          ⚠ Peligroso  →  tecla → o D\n\nAciertos seguidos = combo y más puntos. Cada error resta 3 segundos."
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pantalla_inicio.add_child(d)
	_lbl_inicio_info = Label.new()
	_lbl_inicio_info.theme_type_variation = "Suave"
	_lbl_inicio_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_inicio_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pantalla_inicio.add_child(_lbl_inicio_info)
	var b := Button.new()
	b.text = "▶  Iniciar escaneo"
	b.theme_type_variation = "BotonAcento"
	b.custom_minimum_size = Vector2(240, 46)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_empezar)
	_pantalla_inicio.add_child(b)

	# --- Juego ---
	_pantalla_juego = _pantalla()
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 14)
	_pantalla_juego.add_child(cab)
	_lbl_puntos = Label.new()
	_lbl_puntos.theme_type_variation = "Titulo"
	cab.add_child(_lbl_puntos)
	_lbl_combo = Label.new()
	_lbl_combo.add_theme_color_override("font_color", Tema.AVISO)
	_lbl_combo.add_theme_font_override("font", Tema.negrita())
	cab.add_child(_lbl_combo)
	_barra_tiempo = ProgressBar.new()
	_barra_tiempo.show_percentage = false
	_barra_tiempo.max_value = DURACION
	_barra_tiempo.custom_minimum_size = Vector2(0, 12)
	_barra_tiempo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_barra_tiempo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_estilo_relleno = Tema.caja(Tema.ACENTO, Tema.TRANSPARENTE, 4, 0, 0, 0)
	_barra_tiempo.add_theme_stylebox_override("fill", _estilo_relleno)
	cab.add_child(_barra_tiempo)

	_tarjeta = PanelContainer.new()
	_tarjeta.custom_minimum_size = Vector2(0, 150)
	_estilo_tarjeta = Tema.caja(Color(0.05, 0.08, 0.15), Tema.BORDE, 12, 2, 20, 18)
	_tarjeta.add_theme_stylebox_override("panel", _estilo_tarjeta)
	_pantalla_juego.add_child(_tarjeta)
	var ct := VBoxContainer.new()
	ct.alignment = BoxContainer.ALIGNMENT_CENTER
	_tarjeta.add_child(ct)
	_lbl_tipo = Label.new()
	_lbl_tipo.theme_type_variation = "Suave"
	_lbl_tipo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ct.add_child(_lbl_tipo)
	_lbl_elemento = Label.new()
	_lbl_elemento.add_theme_font_override("font", Tema.mono())
	_lbl_elemento.add_theme_font_size_override("font_size", 22)
	_lbl_elemento.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_elemento.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	ct.add_child(_lbl_elemento)

	_lbl_feedback = Label.new()
	_lbl_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_feedback.custom_minimum_size = Vector2(0, 44)
	_pantalla_juego.add_child(_lbl_feedback)

	var botones := HBoxContainer.new()
	botones.add_theme_constant_override("separation", 16)
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	_pantalla_juego.add_child(botones)
	var bs := Button.new()
	bs.text = "✔  Seguro   [←]"
	bs.theme_type_variation = "BotonOk"
	bs.custom_minimum_size = Vector2(220, 50)
	bs.focus_mode = Control.FOCUS_NONE
	bs.pressed.connect(_responder.bind(false))
	botones.add_child(bs)
	var bp := Button.new()
	bp.text = "⚠  Peligroso   [→]"
	bp.theme_type_variation = "BotonPeligro"
	bp.custom_minimum_size = Vector2(220, 50)
	bp.focus_mode = Control.FOCUS_NONE
	bp.pressed.connect(_responder.bind(true))
	botones.add_child(bp)

	# --- Fin ---
	_pantalla_fin = _pantalla()
	_lbl_fin_titulo = Label.new()
	_lbl_fin_titulo.theme_type_variation = "TituloGrande"
	_lbl_fin_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pantalla_fin.add_child(_lbl_fin_titulo)
	_lbl_fin_detalle = Label.new()
	_lbl_fin_detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_fin_detalle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pantalla_fin.add_child(_lbl_fin_detalle)
	var otra := Button.new()
	otra.text = "↻  Jugar otra vez"
	otra.theme_type_variation = "BotonAcento"
	otra.custom_minimum_size = Vector2(220, 44)
	otra.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	otra.pressed.connect(_empezar)
	_pantalla_fin.add_child(otra)

	_mostrar(_pantalla_inicio)


func _pantalla() -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	contenido.add_child(v)
	return v


func _mostrar(p: VBoxContainer) -> void:
	for x in [_pantalla_inicio, _pantalla_juego, _pantalla_fin]:
		x.visible = x == p
	Fx.aparecer(p, 0.25, 0.95)


func al_abrir() -> void:
	if not _jugando:
		_actualizar_info_inicio()
		_mostrar(_pantalla_inicio)


func _actualizar_info_inicio() -> void:
	var quedan := maxi(0, PARTIDAS_PREMIADAS - Estado.escaner_turno)
	_lbl_inicio_info.text = "Mejor puntuación: %d   ·   Partidas con premio este turno: %d de %d" % [
		Estado.mejor_escaner, quedan, PARTIDAS_PREMIADAS]


func cerrar() -> void:
	_jugando = false
	super.cerrar()


# ---------------- Partida ----------------
func _empezar() -> void:
	_jugando = true
	_tiempo = DURACION
	_puntos = 0
	_combo = 0
	_aciertos = 0
	_errores = 0
	_cola = ELEMENTOS.duplicate()
	_cola.shuffle()
	_lbl_feedback.text = ""
	_mostrar(_pantalla_juego)
	_actualizar_marcador()
	_siguiente_elemento()


func _siguiente_elemento() -> void:
	if _cola.is_empty():
		_cola = ELEMENTOS.duplicate()
		_cola.shuffle()
	_elemento = _cola.pop_back()
	_lbl_tipo.text = "TIPO: %s" % str(_elemento["tipo"]).to_upper()
	_lbl_elemento.text = str(_elemento["t"])
	if Fx.animaciones():
		_lbl_elemento.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_lbl_elemento, "modulate:a", 1.0, 0.12)


func _responder(peligroso: bool) -> void:
	if not _jugando or _elemento.is_empty():
		return
	var bien: bool = peligroso == bool(_elemento["malo"])
	if bien:
		_combo += 1
		_aciertos += 1
		var pts := 10 + 5 * mini(_combo - 1, 6)
		_puntos += pts
		_lbl_feedback.text = "✔ +%d   %s" % [pts, _elemento["por"]]
		_lbl_feedback.add_theme_color_override("font_color", Tema.OK)
		Sonido.tocar("acierto_corto", -2.0, 1.0 + mini(_combo, 8) * 0.04)
		_destellar_tarjeta(Tema.OK)
		if _combo >= 3:
			Fx.pulso(_lbl_combo, 1.25)
	else:
		_combo = 0
		_errores += 1
		_tiempo -= 3.0
		_lbl_feedback.text = "✖ Era %s: %s  (−3 s)" % ["PELIGROSO" if _elemento["malo"] else "SEGURO", _elemento["por"]]
		_lbl_feedback.add_theme_color_override("font_color", Tema.PELIGRO)
		Sonido.tocar("fallo_corto")
		_destellar_tarjeta(Tema.PELIGRO)
		Fx.sacudir(_tarjeta, 8.0, 0.25)
		Fx.glitch(_tarjeta, 0.3, 0.6, false)
	_actualizar_marcador()
	_siguiente_elemento()


func _destellar_tarjeta(c: Color) -> void:
	_estilo_tarjeta.border_color = c
	_estilo_tarjeta.bg_color = Tema.solido(Color(c, 0.12))
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_estilo_tarjeta, "border_color", Tema.BORDE, 0.4)
	tw.tween_property(_estilo_tarjeta, "bg_color", Color(0.05, 0.08, 0.15), 0.4)


func _actualizar_marcador() -> void:
	_lbl_puntos.text = "Puntos: %d" % _puntos
	_lbl_combo.text = "🔥 Combo x%d" % _combo if _combo >= 2 else ""


func _process(delta: float) -> void:
	if not _jugando:
		return
	_tiempo -= delta
	_barra_tiempo.value = maxf(_tiempo, 0.0)
	var r := _tiempo / DURACION
	_estilo_relleno.bg_color = Tema.ACENTO if r > 0.5 else (Tema.AVISO if r > 0.2 else Tema.PELIGRO)
	if _tiempo <= 0.0:
		_terminar()


func _input(ev: InputEvent) -> void:
	super._input(ev)
	if not _jugando or not visible:
		return
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if k.keycode == KEY_LEFT or k.keycode == KEY_A:
		_responder(false)
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_RIGHT or k.keycode == KEY_D:
		_responder(true)
		get_viewport().set_input_as_handled()


func _terminar() -> void:
	_jugando = false
	var total := _aciertos + _errores
	var precision := int(round(100.0 * _aciertos / maxi(total, 1)))
	var cred := 0
	var xp := 0
	var nota_premio := ""
	if Estado.escaner_turno < PARTIDAS_PREMIADAS:
		Estado.escaner_turno += 1
		cred = mini(_puntos / 8, 60)
		xp = _puntos / 15
		nota_premio = "Premio: +%d créditos · +%d XP" % [cred, xp]
	else:
		xp = _puntos / 30
		nota_premio = "Ya cobraste los premios de este turno: solo +%d XP. ¡Sigue practicando!" % xp
	var record := _puntos > Estado.mejor_escaner
	if record:
		Estado.mejor_escaner = _puntos
	if _puntos >= 300:
		Estado.desbloquear("escaner_300")
	Estado.ganar(cred, xp)
	Estado.guardar()

	_lbl_fin_titulo.text = ("🏅 ¡Nuevo récord! %d puntos" if record else "%d puntos") % _puntos
	_lbl_fin_detalle.text = "Aciertos: %d   ·   Errores: %d   ·   Precisión: %d %%\n\n%s" % [
		_aciertos, _errores, precision, nota_premio]
	_mostrar(_pantalla_fin)
	Sonido.tocar("logro" if record else "ok")
	if record and _puntos > 0:
		Confeti.lanzar(Fx.capa, global_position + Vector2(size.x / 2.0, 120.0), 60)
	if cred > 0:
		Fx.flotante(global_position + Vector2(size.x / 2.0, size.y - 120.0), "+%d ₵" % cred, Tema.AVISO, 30)
