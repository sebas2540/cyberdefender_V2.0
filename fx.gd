class_name Fx
## Efectos visuales reutilizables: aparecer, sacudir, destellos, texto flotante,
## escritura tipo máquina, avisos y transiciones entre escenas.
## Todos respetan la opción "Reducir animaciones" de Opciones.

static var capa: Control = null            # capa superior del escritorio (texto flotante, confeti)
static var notif: Notificaciones = null    # pila de avisos del escritorio


static func animaciones() -> bool:
	return not Estado.animaciones_reducidas


static func _centrar_pivote(n: Control) -> void:
	if n.size == Vector2.ZERO:
		n.resized.connect(func(): n.pivot_offset = n.size / 2.0, CONNECT_ONE_SHOT)
	n.pivot_offset = n.size / 2.0


## Aparece con un pequeño rebote (escala + opacidad).
static func aparecer(n: Control, dur: float = 0.25, desde: float = 0.9, retraso: float = 0.0) -> void:
	_centrar_pivote(n)
	if not animaciones():
		n.modulate.a = 1.0
		n.scale = Vector2.ONE
		return
	n.modulate.a = 0.0
	n.scale = Vector2(desde, desde)
	var tw := n.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "modulate:a", 1.0, dur * 0.7).set_delay(retraso)
	tw.tween_property(n, "scale", Vector2.ONE, dur).set_delay(retraso)


## Pequeño "latido" de escala para llamar la atención.
static func pulso(n: Control, escala: float = 1.12) -> void:
	if n == null or not is_instance_valid(n) or not animaciones():
		return
	n.pivot_offset = n.size / 2.0
	var tw := n.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "scale", Vector2(escala, escala), 0.08)
	tw.tween_property(n, "scale", Vector2.ONE, 0.25)


## Sacudida (errores, sobresaltos). Vuelve siempre a la posición original.
static func sacudir(n: Control, fuerza: float = 9.0, dur: float = 0.35) -> void:
	if n == null or not animaciones() or n.has_meta("_sacudiendo"):
		return
	n.set_meta("_sacudiendo", true)
	var base := n.position
	var tw := n.create_tween()
	var pasos := 8
	for i in pasos:
		var f := fuerza * (1.0 - float(i) / pasos)
		tw.tween_property(n, "position", base + Vector2(randf_range(-f, f), randf_range(-f, f) * 0.5), dur / pasos)
	tw.tween_property(n, "position", base, 0.04)
	tw.tween_callback(n.remove_meta.bind("_sacudiendo"))


## Tiñe un nodo de un color y lo devuelve a la normalidad (acierto/fallo en una ventana).
static func tenir(n: CanvasItem, color: Color, dur: float = 0.45) -> void:
	if n == null or not animaciones():
		return
	n.modulate = color
	var tw := n.create_tween()
	tw.tween_property(n, "modulate", Color.WHITE, dur)


## Destello que cubre todo "padre" y se desvanece.
static func destello(padre: Control, color: Color, dur: float = 0.45) -> void:
	if padre == null or not is_instance_valid(padre):
		return
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = color
	if not animaciones():
		r.color.a = color.a * 0.4
	padre.add_child(r)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", 0.0, dur)
	tw.tween_callback(r.queue_free)


## Interferencia de señal con los fotogramas de glitch (errores). Con "Reducir
## animaciones" se sustituye por un destello rojo suave, sin parpadeos.
static func glitch(padre: Control, dur: float = 0.45, fuerza: float = 1.0, con_sonido: bool = true) -> void:
	if padre == null or not is_instance_valid(padre):
		return
	if not animaciones():
		destello(padre, Color(Tema.PELIGRO, 0.18), 0.35)
		return
	if con_sonido:
		Sonido.tocar("glitch", -8.0)
	GlitchFrames.rafaga(padre, dur, fuerza)


## Texto que sube y se desvanece (premios). "pos" es una posición global de pantalla.
static func flotante(pos: Vector2, texto: String, color: Color, tam: int = 26) -> void:
	if capa == null or not is_instance_valid(capa):
		return
	var l := Label.new()
	l.text = texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", Tema.negrita())
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 7)
	capa.add_child(l)
	var medida := l.get_minimum_size()
	l.position = pos - capa.global_position - Vector2(medida.x / 2.0, medida.y / 2.0)
	l.pivot_offset = medida / 2.0
	l.scale = Vector2(0.5, 0.5)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "position:y", l.position.y - 80.0, 1.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.85)
	tw.chain().tween_callback(l.queue_free)


## Efecto máquina de escribir. Devuelve el tween (o null si no hay animaciones).
static func escribir(l: Label, texto: String, cps: float = 45.0) -> Tween:
	l.text = texto
	if not animaciones() or texto.is_empty():
		l.visible_ratio = 1.0
		return null
	l.visible_ratio = 0.0
	var tw := l.create_tween()
	tw.tween_property(l, "visible_ratio", 1.0, texto.length() / cps)
	return tw


## Escala suave al pasar el cursor por encima.
static func efecto_hover(c: Control, escala: float = 1.05) -> void:
	c.mouse_entered.connect(func(): Fx._escalar(c, escala))
	c.mouse_exited.connect(func(): Fx._escalar(c, 1.0))


static func _escalar(c: Control, e: float) -> void:
	if not is_instance_valid(c):
		return
	if c is BaseButton and (c as BaseButton).disabled and e > 1.0:
		return
	c.pivot_offset = c.size / 2.0
	if not animaciones():
		c.scale = Vector2.ONE
		return
	var tw := c.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "scale", Vector2(e, e), 0.12)


## Aviso en la esquina del escritorio (no hace nada fuera del escritorio).
static func notificar(titulo: String, texto: String = "", icono: String = "ℹ",
		color: Color = Tema.ACENTO, dur: float = 3.8) -> void:
	if notif != null and is_instance_valid(notif):
		notif.mostrar(titulo, texto, icono, color, dur)


## Fundido a negro, cambio de escena y fundido de vuelta.
static func cambiar_escena(arbol: SceneTree, ruta: String) -> void:
	var capa_t := CanvasLayer.new()
	capa_t.layer = 100
	var negro := ColorRect.new()
	negro.color = Color(0, 0, 0, 0)
	negro.mouse_filter = Control.MOUSE_FILTER_STOP
	capa_t.add_child(negro)
	arbol.root.add_child(capa_t)
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tw := negro.create_tween()
	tw.tween_property(negro, "color:a", 1.0, 0.3)
	tw.tween_callback(arbol.change_scene_to_file.bind(ruta))
	tw.tween_interval(0.15)
	tw.tween_property(negro, "color:a", 0.0, 0.4)
	tw.tween_callback(capa_t.queue_free)
