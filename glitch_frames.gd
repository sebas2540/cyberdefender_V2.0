class_name GlitchFrames
extends Control
## Interferencia de señal animada con las 16 imágenes de recursos/glitch_frames.webp
## (hoja de 4 × 4 fotogramas). Se dibuja en modo aditivo: el negro es transparente y
## solo se ven las franjas de color.
##
## Dos usos:
##  - Ráfaga de error (por defecto): recorre solo los fotogramas sin cara, saltando al
##    azar, con tiras desplazadas y separación de color rojo/cian.
##  - Secuencia del sobresalto (reproducir_secuencia): los 16 fotogramas en orden; la cara
##    aparece entre la interferencia, se acerca y vuelve a disolverse.

signal secuencia_terminada

const HOJA := preload("res://recursos/glitch_frames.webp")
const COLUMNAS := 4
const FILAS := 4
const TOTAL := COLUMNAS * FILAS
## Fotogramas de pura interferencia (la cara no se ve o apenas se insinúa).
const SIN_CARA := [0, 1, 2, 15]

@export var fps := 24.0
@export var intensidad := 1.0          ## 0-1: opacidad general del efecto
@export var tiras := 5                 ## tiras desplazadas por fotograma

var activo := false:
	set(v):
		activo = v
		visible = v
		if v:
			_siguiente()

var _frames: Array = SIN_CARA
var _en_orden := false
var _indice := 0
var _frame := 0
var _acum := 0.0
var _salto := Vector2.ZERO
var _cortes: Array = []                # [y_rel, alto_rel, desplazamiento_x, color]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	visible = activo


## Reproduce los 16 fotogramas en orden una sola vez (aparición de la cara).
func reproducir_secuencia(duracion: float) -> void:
	_frames = range(TOTAL)
	_en_orden = true
	# Mezcla normal: el negro de la imagen tapa el fondo y la cara se ve nítida.
	(material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_MIX
	_indice = -1
	fps = TOTAL / maxf(duracion, 0.1)
	activo = true


func _process(delta: float) -> void:
	if not activo:
		return
	_acum += delta
	if _acum >= 1.0 / fps:
		_acum = 0.0
		_siguiente()
	elif _en_orden:
		queue_redraw()   # los saltos y tiras cambian entre fotogramas para que "vibre"


func _siguiente() -> void:
	if _en_orden:
		_indice += 1
		if _indice >= _frames.size():
			activo = false
			_en_orden = false
			_frames = SIN_CARA
			(material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			secuencia_terminada.emit()
			return
		_frame = _frames[_indice]
	else:
		_frame = _frames[randi() % _frames.size()]
	_salto = Vector2(randf_range(-18.0, 18.0), randf_range(-4.0, 4.0)) if randf() < 0.45 else Vector2.ZERO
	_cortes.clear()
	for i in tiras:
		var c := Color(1.0, 0.15, 0.35) if randf() < 0.5 else Color(0.2, 0.85, 1.0)
		_cortes.append([randf(), randf_range(0.01, 0.07), randf_range(-60.0, 60.0), c])
	queue_redraw()


func _region(f: int) -> Rect2:
	var tam := Vector2(HOJA.get_width() / float(COLUMNAS), HOJA.get_height() / float(FILAS))
	# Se recortan 3 px por lado para no mostrar las líneas de separación de la hoja.
	return Rect2(Vector2(f % COLUMNAS, int(f / float(COLUMNAS))) * tam + Vector2(3, 3), tam - Vector2(6, 6))


## Rectángulo centrado sin deformar la imagen: "cubrir" recorta lo que sobra y
## "contener" muestra el fotograma completo (la cara entera en el sobresalto).
func _destino(reg: Rect2) -> Rect2:
	var sx := size.x / reg.size.x
	var sy := size.y / reg.size.y
	var escala := minf(sx, sy) if _en_orden else maxf(sx, sy)
	var tam := reg.size * escala
	return Rect2((size - tam) / 2.0, tam)


func _draw() -> void:
	if not activo or size == Vector2.ZERO:
		return
	var reg := _region(_frame)
	var dest := _destino(reg)
	var a := clampf(intensidad, 0.0, 1.0)
	var vib := _salto
	if _en_orden:
		vib = Vector2(randf_range(-6.0, 6.0), randf_range(-2.0, 2.0))
	if _en_orden:
		# Sobresalto: fondo negro, fotograma completo y nítido, y la interferencia de un
		# fotograma sin cara estirada a los lados para llenar la pantalla.
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, a))
		var lado := _region(SIN_CARA[_indice % SIN_CARA.size()])
		draw_texture_rect_region(HOJA, Rect2(Vector2(0, 0), Vector2(dest.position.x + 20.0, size.y)), lado, Color(1, 1, 1, a * 0.8))
		draw_texture_rect_region(HOJA, Rect2(Vector2(dest.end.x - 20.0, 0), Vector2(size.x - dest.end.x + 20.0, size.y)), lado, Color(1, 1, 1, a * 0.8))
		draw_texture_rect_region(HOJA, Rect2(dest.position + vib, dest.size), reg, Color(1, 1, 1, a))
	else:
		# Fotograma principal + copias desplazadas en rojo y cian (aberración cromática).
		draw_texture_rect_region(HOJA, Rect2(dest.position + vib, dest.size), reg, Color(1, 1, 1, a))
	if not _en_orden:
		draw_texture_rect_region(HOJA, Rect2(dest.position + vib + Vector2(7, 0), dest.size), reg, Color(1, 0.1, 0.3, a * 0.35))
		draw_texture_rect_region(HOJA, Rect2(dest.position + vib - Vector2(7, 0), dest.size), reg, Color(0.1, 0.8, 1, a * 0.35))
	# Tiras horizontales arrancadas de un fotograma sin cara y desplazadas.
	var otra := _region(SIN_CARA[(_frame + 1) % SIN_CARA.size()])
	for c in _cortes:
		var y: float = c[0] * size.y
		var h: float = maxf(2.0, c[1] * size.y)
		var src := Rect2(otra.position + Vector2(0, c[0] * otra.size.y), Vector2(otra.size.x, c[1] * otra.size.y))
		draw_texture_rect_region(HOJA, Rect2(Vector2(c[2], y), Vector2(size.x, h)), src, Color(c[3], a * 0.9))


## Lanza una ráfaga de interferencia (sin cara) sobre "padre" y la elimina sola.
static func rafaga(padre: Control, dur: float = 0.45, fuerza: float = 1.0) -> void:
	if padre == null or not is_instance_valid(padre):
		return
	var g := GlitchFrames.new()
	g.intensidad = fuerza
	padre.add_child(g)
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.activo = true
	var tw := g.create_tween()
	tw.tween_interval(dur * 0.6)
	tw.tween_property(g, "intensidad", 0.0, dur * 0.4)
	tw.tween_callback(g.queue_free)
