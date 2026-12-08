class_name Confeti
extends Control
## Explosión de confeti para celebrar (subir de nivel, turno perfecto, evaluación final).
## Uso: Confeti.lanzar(Fx.capa, posicion_global)

const COLORES := [Tema.ACENTO, Tema.ACENTO_2, Tema.OK, Tema.AVISO, Tema.PELIGRO, Color.WHITE]
const VIDA := 3.2

var _piezas: Array = []
var _vida := VIDA


static func lanzar(padre: Control, origen_global: Vector2, cantidad: int = 90) -> void:
	if padre == null or not is_instance_valid(padre) or not Fx.animaciones():
		return
	var c := Confeti.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c._crear(origen_global - padre.global_position, cantidad)


func _crear(origen: Vector2, cantidad: int) -> void:
	for i in cantidad:
		_piezas.append({
			"p": origen,
			"v": Vector2(randf_range(-430.0, 430.0), randf_range(-640.0, -180.0)),
			"r": randf() * TAU,
			"vr": randf_range(-9.0, 9.0),
			"c": COLORES[randi() % COLORES.size()],
			"t": Vector2(randf_range(5.0, 10.0), randf_range(8.0, 14.0)),
		})


func _process(delta: float) -> void:
	_vida -= delta
	if _vida <= 0.0:
		queue_free()
		return
	for pz in _piezas:
		var v: Vector2 = pz["v"]
		v.y += 900.0 * delta
		v *= 0.99
		pz["v"] = v
		pz["p"] = (pz["p"] as Vector2) + v * delta
		pz["r"] = float(pz["r"]) + float(pz["vr"]) * delta
	queue_redraw()


func _draw() -> void:
	var alfa := clampf(_vida / 0.8, 0.0, 1.0)
	for pz in _piezas:
		var t: Vector2 = pz["t"]
		var col: Color = pz["c"]
		draw_set_transform(pz["p"], pz["r"], Vector2(1.0, absf(sin(float(pz["r"]) * 1.7)) + 0.2))
		draw_rect(Rect2(-t / 2.0, t), Color(col, alfa))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
