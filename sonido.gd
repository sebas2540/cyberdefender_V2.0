extends Node
## Autoload "Sonido": efectos generados por código al arrancar. No necesita archivos de audio.
## Uso: Sonido.tocar("ok"), Sonido.tocar("tecla", -10.0, 1.2)
## Todos los botones del juego suenan solos al pulsarlos y al pasar el cursor.

const MEZCLA := 22050
const ONDA_SENO := 0
const ONDA_CUADRADA := 1
const ONDA_SIERRA := 2
const ONDA_RUIDO := 3
const ONDA_TRIANGULO := 4

var _sonidos := {}
var _reproductores: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _ultimo_hover := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_reproductores.append(p)
	_generar_todos()
	get_tree().node_added.connect(_al_agregar_nodo)


func tocar(nombre: String, volumen_db: float = 0.0, tono: float = 1.0) -> void:
	if not _sonidos.has(nombre):
		return
	var p := _reproductores[_siguiente]
	_siguiente = (_siguiente + 1) % _reproductores.size()
	p.stream = _sonidos[nombre]
	p.volume_db = volumen_db
	p.pitch_scale = tono
	p.play()


# ---------------- Sonido automático para botones ----------------
func _al_agregar_nodo(n: Node) -> void:
	if n is BaseButton and not n.has_meta("sin_sonido"):
		var b := n as BaseButton
		b.pressed.connect(_clic_boton)
		b.mouse_entered.connect(_hover_boton.bind(b))


func _clic_boton() -> void:
	tocar("clic", -4.0, randf_range(0.95, 1.05))


func _hover_boton(b: BaseButton) -> void:
	if not is_instance_valid(b) or b.disabled:
		return
	var ahora := Time.get_ticks_msec()
	if ahora - _ultimo_hover < 45:
		return
	_ultimo_hover = ahora
	tocar("hover", -16.0)


# ---------------- Síntesis ----------------
## Cada parte es [frecuencia_inicial, frecuencia_final, duración, onda, volumen].
func _generar_todos() -> void:
	_sonidos["clic"] = _sintetizar([[1300, 900, 0.035, ONDA_TRIANGULO, 0.28]])
	_sonidos["hover"] = _sintetizar([[2300, 2100, 0.02, ONDA_SENO, 0.12]])
	_sonidos["abrir"] = _sintetizar([[420, 880, 0.10, ONDA_TRIANGULO, 0.3]])
	_sonidos["cerrar"] = _sintetizar([[820, 380, 0.10, ONDA_TRIANGULO, 0.3]])
	_sonidos["ok"] = _sintetizar([
		[660, 660, 0.08, ONDA_TRIANGULO, 0.35], [880, 880, 0.08, ONDA_TRIANGULO, 0.35],
		[1320, 1320, 0.24, ONDA_TRIANGULO, 0.35]])
	_sonidos["error"] = _sintetizar([
		[190, 150, 0.13, ONDA_CUADRADA, 0.22], [0, 0, 0.04, ONDA_SENO, 0.0],
		[160, 110, 0.24, ONDA_CUADRADA, 0.22]])
	_sonidos["moneda"] = _sintetizar([[988, 988, 0.06, ONDA_CUADRADA, 0.14], [1319, 1319, 0.22, ONDA_CUADRADA, 0.14]])
	_sonidos["nivel"] = _sintetizar([
		[523, 523, 0.1, ONDA_CUADRADA, 0.16], [659, 659, 0.1, ONDA_CUADRADA, 0.16],
		[784, 784, 0.1, ONDA_CUADRADA, 0.16], [1047, 1047, 0.4, ONDA_CUADRADA, 0.18]])
	_sonidos["logro"] = _sintetizar([
		[784, 784, 0.08, ONDA_TRIANGULO, 0.3], [988, 988, 0.08, ONDA_TRIANGULO, 0.3],
		[1175, 1175, 0.08, ONDA_TRIANGULO, 0.3], [1568, 1568, 0.34, ONDA_TRIANGULO, 0.3]])
	_sonidos["notif"] = _sintetizar([[880, 880, 0.08, ONDA_SENO, 0.4], [1175, 1175, 0.2, ONDA_SENO, 0.4]])
	_sonidos["correo"] = _sintetizar([
		[1046, 1046, 0.07, ONDA_SENO, 0.32], [1318, 1318, 0.07, ONDA_SENO, 0.32],
		[1568, 1568, 0.16, ONDA_SENO, 0.32]])
	_sonidos["tecla"] = _sintetizar([[3000, 2500, 0.014, ONDA_RUIDO, 0.15]])
	_sonidos["tic"] = _sintetizar([[1000, 1000, 0.035, ONDA_SENO, 0.3]])
	_sonidos["glitch"] = _sintetizar([
		[0, 0, 0.12, ONDA_RUIDO, 0.35], [90, 50, 0.16, ONDA_SIERRA, 0.3], [0, 0, 0.1, ONDA_RUIDO, 0.3]])
	_sonidos["alarma"] = _sintetizar([
		[650, 1100, 0.28, ONDA_SIERRA, 0.2], [1100, 650, 0.28, ONDA_SIERRA, 0.2],
		[650, 1100, 0.28, ONDA_SIERRA, 0.2], [1100, 650, 0.28, ONDA_SIERRA, 0.2]])
	_sonidos["acierto_corto"] = _sintetizar([[880, 1320, 0.09, ONDA_TRIANGULO, 0.3]])
	_sonidos["fallo_corto"] = _sintetizar([[220, 140, 0.14, ONDA_CUADRADA, 0.2]])


func _sintetizar(partes: Array) -> AudioStreamWAV:
	var muestras := PackedFloat32Array()
	for parte in partes:
		var f0: float = parte[0]
		var f1: float = parte[1]
		var dur: float = parte[2]
		var onda: int = parte[3]
		var vol: float = parte[4]
		var n := int(dur * MEZCLA)
		var fase := 0.0
		var ataque := 0.004 * MEZCLA
		for i in n:
			var t := float(i) / float(n)
			fase += lerpf(f0, f1, t) / MEZCLA
			var v := 0.0
			match onda:
				ONDA_SENO:
					v = sin(fase * TAU)
				ONDA_CUADRADA:
					v = 1.0 if fmod(fase, 1.0) < 0.5 else -1.0
				ONDA_SIERRA:
					v = fmod(fase, 1.0) * 2.0 - 1.0
				ONDA_RUIDO:
					v = randf() * 2.0 - 1.0
				_:
					v = absf(fmod(fase, 1.0) * 4.0 - 2.0) - 1.0
			var envolvente := minf(1.0, float(i) / ataque) * pow(1.0 - t, 1.6)
			muestras.append(v * vol * envolvente)
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MEZCLA
	w.stereo = false
	w.data = datos
	return w
