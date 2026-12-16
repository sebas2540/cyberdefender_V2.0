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
var _musica: AudioStreamPlayer
var _musica_terror: AudioStreamWAV = null
var _tw_musica: Tween
var _musica_pedida := false
var _vol_pedido := 0.0
var _tarea_musica := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_reproductores.append(p)
	_musica = AudioStreamPlayer.new()
	add_child(_musica)
	_generar_todos()
	get_tree().node_added.connect(_al_agregar_nodo)
	# La música de terror es larga: se genera en segundo plano para no congelar el arranque.
	_tarea_musica = WorkerThreadPool.add_task(_generar_musica_en_hilo)


func _exit_tree() -> void:
	# Si el juego se cierra mientras se genera la música, se espera a que termine el hilo.
	if _tarea_musica != -1:
		WorkerThreadPool.wait_for_task_completion(_tarea_musica)
		_tarea_musica = -1


# ---------------- Música de terror (incidentes) ----------------
## Enciende o apaga la música del incidente con un fundido.
func musica_terror(encender: bool, volumen_db: float = -4.0, fundido: float = 0.4) -> void:
	_musica_pedida = encender
	_vol_pedido = volumen_db
	if _tw_musica != null and _tw_musica.is_valid():
		_tw_musica.kill()
	if encender:
		if _musica_terror == null:
			return   # todavía se está generando: arrancará sola al terminar
		if not _musica.playing:
			_musica.stream = _musica_terror
			_musica.volume_db = -40.0
			_musica.play()
		_tw_musica = create_tween()
		_tw_musica.tween_property(_musica, "volume_db", volumen_db, fundido)
	elif _musica.playing:
		_tw_musica = create_tween()
		_tw_musica.tween_property(_musica, "volume_db", -45.0, fundido)
		_tw_musica.tween_callback(_musica.stop)


## Cambia el volumen de la música que ya suena (más baja durante el minijuego).
func volumen_musica(volumen_db: float, fundido: float = 1.0) -> void:
	if _musica_pedida:
		musica_terror(true, volumen_db, fundido)


func _generar_musica_en_hilo() -> void:
	var m := _generar_musica_terror()
	call_deferred("_musica_lista", m)


func _musica_lista(m: AudioStreamWAV) -> void:
	if _tarea_musica != -1:
		WorkerThreadPool.wait_for_task_completion(_tarea_musica)
		_tarea_musica = -1
	_musica_terror = m
	if _musica_pedida:
		musica_terror(true, _vol_pedido, 0.6)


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
	_sonidos["grito"] = _generar_grito()


## Chillido digital distorsionado + golpe grave: suena cuando aparece la cara.
func _generar_grito() -> AudioStreamWAV:
	var dur := 1.6
	var n := int(dur * MEZCLA)
	var muestras := PackedFloat32Array()
	muestras.resize(n)
	var fase := 0.0
	var fase_mod := 0.0
	var fase_golpe := 0.0
	var ruido := 0.0
	for i in n:
		var t := float(i) / MEZCLA
		var u := t / dur
		var f := lerpf(2100.0, 420.0, pow(u, 0.6)) * (1.0 + 0.05 * sin(TAU * 9.0 * t))
		fase += f / MEZCLA
		fase_mod += f * 1.37 / MEZCLA
		var chillido := sin(TAU * fase + 2.4 * sin(TAU * fase_mod))
		chillido = round(chillido * 6.0) / 6.0                      # "bitcrush": suena digital
		ruido += ((randf() * 2.0 - 1.0) - ruido) * 0.35
		var env := minf(1.0, t / 0.015) * pow(1.0 - u, 1.4)
		fase_golpe += (38.0 + 70.0 * exp(-t * 7.0)) / MEZCLA
		var golpe := sin(TAU * fase_golpe) * exp(-t * 2.6)
		muestras[i] = tanh((chillido * 0.55 + ruido * 0.3) * env * 1.6 + golpe * 0.9) * 0.9
	return _a_wav(muestras, false)


## Pista en bucle de 12 s: zumbido grave en tritono, latidos, cúmulo de notas agudas
## disonantes que crece y se apaga, chirridos metálicos y susurro de ruido.
## Todas las frecuencias completan ciclos enteros en 12 s para que el bucle no "salte".
func _generar_musica_terror() -> AudioStreamWAV:
	var largo := 12.0
	var n := int(largo * MEZCLA)
	var cruce := int(0.3 * MEZCLA)          # cola extra para fundir el final con el inicio
	var muestras := PackedFloat32Array()
	muestras.resize(n + cruce)
	var filtro := 0.0
	var susurro := 0.0
	var susurro2 := 0.0
	var fase_chirrido := 0.0
	for i in n + cruce:
		var t := float(i) / MEZCLA
		# Zumbido: dos sierras casi iguales (batido) + tritono, con filtro que "respira".
		var respira := 0.5 + 0.5 * sin(TAU * t / 6.0)
		var sierra := (fmod(55.0 * t, 1.0) + fmod(55.25 * t, 1.0)) - 1.0
		sierra += (fmod(77.75 * t, 1.0) * 2.0 - 1.0) * 0.35
		filtro += (sierra - filtro) * (0.012 + 0.03 * respira)
		var zumbido := filtro * 0.55 + sin(TAU * 27.5 * t) * 0.3
		# Cúmulo agudo disonante (segundas menores) con trémolo.
		var crece := pow(0.5 - 0.5 * cos(TAU * t / 6.0), 2.0)
		var tremolo := 0.6 + 0.4 * sin(TAU * 5.5 * t)
		var agudo := (sin(TAU * 932.25 * t) + sin(TAU * 987.75 * t) + sin(TAU * 1046.5 * t + 0.4 * sin(TAU * 6.0 * t))) * 0.045 * crece * tremolo
		# Latido (lub-dub) cada 1,5 s.
		var tb := fmod(t, 1.5)
		var latido := _golpe_latido(tb) + 0.7 * _golpe_latido(tb - 0.27)
		# Chirrido metálico (como un arco sobre metal) dos veces por bucle.
		var chirrido := 0.0
		for inicio in [3.2, 9.1]:
			var tt: float = t - inicio
			if tt > 0.0 and tt < 1.8:
				var uu := tt / 1.8
				var fc := 1700.0 - 600.0 * uu + 90.0 * sin(TAU * 6.0 * tt)
				fase_chirrido += fc / MEZCLA
				chirrido += sin(TAU * fase_chirrido + 1.8 * sin(TAU * fase_chirrido * 1.41)) * pow(sin(PI * uu), 2.0) * 0.1
		# Susurro: ruido filtrado que sube y baja.
		susurro += ((randf() * 2.0 - 1.0) - susurro) * 0.08
		susurro2 += (susurro - susurro2) * 0.2
		var aire := susurro2 * 0.5 * (0.4 + 0.6 * (0.5 + 0.5 * sin(TAU * t / 4.0)))
		var v := zumbido * 0.5 + agudo + latido * 0.65 + chirrido + aire
		muestras[i] = tanh(v * 1.3) * 0.85
	# Fundido cruzado: el inicio se mezcla con la cola, así el bucle no hace "clic".
	for i in cruce:
		var k := float(i) / cruce
		muestras[i] = muestras[i] * k + muestras[n + i] * (1.0 - k)
	muestras.resize(n)
	return _a_wav(muestras, true)


func _golpe_latido(x: float) -> float:
	if x < 0.0 or x > 0.35:
		return 0.0
	return sin(TAU * (45.0 + 35.0 * exp(-x * 25.0)) * x) * exp(-x * 13.0)


func _a_wav(muestras: PackedFloat32Array, en_bucle: bool) -> AudioStreamWAV:
	var datos := PackedByteArray()
	datos.resize(muestras.size() * 2)
	for i in muestras.size():
		datos.encode_s16(i * 2, int(clampf(muestras[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = MEZCLA
	w.stereo = false
	w.data = datos
	if en_bucle:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = muestras.size()
	return w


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
