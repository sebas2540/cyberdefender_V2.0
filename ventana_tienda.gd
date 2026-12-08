class_name VentanaTienda
extends VentanaBase
## Tienda: mejoras de investigación y fondos de escritorio coleccionables.

signal fondo_cambiado

const MEJORAS := [
	{"id": "vista_enlaces", "icono": "🔗", "nombre": "Vista previa de enlaces", "precio": 80,
	 "desc": "Muestra siempre el destino real de un enlace. Tú sigues decidiendo si es seguro."},
	{"id": "cafe", "icono": "☕", "nombre": "Café doble", "precio": 100,
	 "desc": "Puedes pedir un encargo extra más por turno (3 en lugar de 2)."},
	{"id": "cuaderno", "icono": "📓", "nombre": "Cuaderno de pistas", "precio": 120,
	 "desc": "Conserva todas las pistas que examinaste en un caso, en lugar de solo la última."},
	{"id": "seguro", "icono": "🧯", "nombre": "Póliza de contención", "precio": 140,
	 "desc": "Si contienes un incidente, conservas el 75 % del premio en vez del 50 %."},
	{"id": "analisis_multiple", "icono": "🧪", "nombre": "Análisis múltiple", "precio": 150,
	 "desc": "En un incidente de archivo, compara la ficha de todos los archivos a la vez."},
]

const FONDOS := {
	"vista": {"nombre": "Azul Cyber", "precio": 0, "color": Color(0.118, 0.478, 0.549)},
	"noche": {"nombre": "Noche", "precio": 60, "color": Color(0.16, 0.22, 0.50)},
	"aurora": {"nombre": "Aurora", "precio": 60, "color": Color(0.14, 0.52, 0.40)},
	"clasico": {"nombre": "Clásico", "precio": 60, "color": Color(0.0, 0.5, 0.5)},
	"neon": {"nombre": "Neón", "precio": 90, "color": Color(0.46, 0.22, 0.78)},
	"matriz": {"nombre": "Matriz", "precio": 90, "color": Color(0.08, 0.55, 0.22)},
	"brasa": {"nombre": "Brasa", "precio": 90, "color": Color(0.72, 0.30, 0.12)},
}

var _lbl_saldo: Label
var _lbl_aviso: Label
var _lista: VBoxContainer


static func color_fondo(id: String) -> Color:
	if FONDOS.has(id):
		return FONDOS[id]["color"]
	return FONDOS["vista"]["color"]


func _construir_contenido() -> void:
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 12)
	contenido.add_child(cab)
	_lbl_saldo = Label.new()
	_lbl_saldo.add_theme_font_override("font", Tema.negrita())
	_lbl_saldo.add_theme_font_size_override("font_size", 22)
	_lbl_saldo.add_theme_color_override("font_color", Tema.AVISO)
	cab.add_child(_lbl_saldo)
	_lbl_aviso = Label.new()
	_lbl_aviso.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_aviso.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lbl_aviso.add_theme_color_override("font_color", Tema.PELIGRO)
	cab.add_child(_lbl_aviso)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	contenido.add_child(scroll)

	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 8)
	scroll.add_child(_lista)

	Estado.cambio_recursos.connect(_actualizar_saldo)


func al_abrir() -> void:
	_lbl_aviso.text = ""
	_refrescar()


func _actualizar_saldo() -> void:
	if _lbl_saldo != null:
		_lbl_saldo.text = "₵ %d" % Estado.creditos


func _refrescar() -> void:
	_actualizar_saldo()
	for hijo in _lista.get_children():
		_lista.remove_child(hijo)
		hijo.queue_free()

	_titulo("🔧  Mejoras de investigación")
	for m in MEJORAS:
		var comprada := Estado.mejoras.has(m["id"])
		_tarjeta(str(m["icono"]), Color(0, 0, 0, 0), str(m["nombre"]), str(m["desc"]), int(m["precio"]),
			"✔ Comprada" if comprada else "Comprar", comprada, comprada,
			_comprar_mejora.bind(m["id"], int(m["precio"]), str(m["nombre"]), str(m["icono"])))

	_titulo("🎨  Fondos de escritorio")
	for id in FONDOS:
		var f: Dictionary = FONDOS[id]
		var tengo: bool = int(f["precio"]) == 0 or Estado.mejoras.has("fondo_" + id)
		var en_uso: bool = Estado.fondo_activo == id
		var texto := "En uso" if en_uso else ("Usar" if tengo else "Comprar")
		var accion: Callable = _usar_fondo.bind(id) if tengo else _comprar_fondo.bind(id, int(f["precio"]), str(f["nombre"]))
		_tarjeta("", f["color"], str(f["nombre"]), "", 0 if tengo else int(f["precio"]),
			texto, en_uso, en_uso, accion)


func _titulo(t: String) -> void:
	var l := Label.new()
	l.text = t
	l.theme_type_variation = "Titulo"
	l.add_theme_font_size_override("font_size", 16)
	_lista.add_child(l)


func _tarjeta(icono: String, muestra: Color, nombre: String, desc: String, precio: int,
		texto_boton: String, desactivar: bool, destacada: bool, accion: Callable) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Tema.caja(
		Color(Tema.OK, 0.07) if destacada else Tema.PANEL_2,
		Color(Tema.OK, 0.6) if destacada else Tema.BORDE, 8, 1, 12, 10))
	_lista.add_child(p)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	p.add_child(fila)

	if icono != "":
		var ico := Label.new()
		ico.text = icono
		ico.custom_minimum_size = Vector2(44, 0)
		ico.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ico.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ico.add_theme_font_size_override("font_size", 28)
		fila.add_child(ico)
	else:
		var m := Panel.new()
		m.custom_minimum_size = Vector2(54, 36)
		m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var est := Tema.caja(muestra, Color(1, 1, 1, 0.5), 6, 1)
		m.add_theme_stylebox_override("panel", est)
		fila.add_child(m)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	fila.add_child(info)
	var n := Label.new()
	n.text = nombre
	n.add_theme_font_override("font", Tema.negrita())
	info.add_child(n)
	if desc != "":
		var d := Label.new()
		d.text = desc
		d.theme_type_variation = "Suave"
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(d)
	if precio > 0 and not desactivar:
		var pr := Label.new()
		pr.text = "₵ %d" % precio
		pr.add_theme_font_size_override("font_size", 13)
		pr.add_theme_color_override("font_color", Tema.AVISO if Estado.creditos >= precio else Tema.PELIGRO)
		info.add_child(pr)

	var b := Button.new()
	b.text = texto_boton
	b.disabled = desactivar
	b.custom_minimum_size = Vector2(110, 0)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not desactivar and texto_boton == "Comprar":
		b.theme_type_variation = "BotonAcento"
	b.pressed.connect(accion)
	fila.add_child(b)


func _sin_fondos() -> void:
	_lbl_aviso.text = "No tienes suficientes créditos."
	Sonido.tocar("error", -6.0)
	Fx.sacudir(_lbl_aviso, 6.0)


func _compra_ok(nombre: String, icono: String) -> void:
	_lbl_aviso.text = ""
	Sonido.tocar("moneda")
	Fx.notificar("Compra realizada", nombre, icono, Tema.OK)
	Estado.desbloquear("comprador")


func _comprar_mejora(id: String, precio: int, nombre: String, icono: String) -> void:
	if Estado.mejoras.has(id):
		return
	if Estado.gastar(precio):
		Estado.mejoras[id] = true
		Estado.guardar()   # autoguardado tras comprar
		_compra_ok(nombre, icono)
		_refrescar()
	else:
		_sin_fondos()


func _comprar_fondo(id: String, precio: int, nombre: String) -> void:
	if Estado.gastar(precio):
		Estado.mejoras["fondo_" + id] = true
		Estado.fondo_activo = id
		Estado.guardar()
		fondo_cambiado.emit()
		_compra_ok("Fondo «%s»" % nombre, "🎨")
		_comprobar_coleccion()
		_refrescar()
	else:
		_sin_fondos()


func _comprobar_coleccion() -> void:
	for id in FONDOS:
		if int(FONDOS[id]["precio"]) > 0 and not Estado.mejoras.has("fondo_" + id):
			return
	Estado.desbloquear("coleccionista")


func _usar_fondo(id: String) -> void:
	Estado.fondo_activo = id
	Estado.guardar()
	fondo_cambiado.emit()
	_refrescar()
