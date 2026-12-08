extends Node
## Autoload "Estado": turno, recursos, misiones, mejoras, logros, estadísticas y ajustes.
## Todas las ventanas leen y escriben aquí; ninguna guarda datos por su cuenta.
## También aplica el tema visual global y la tecla F11 (pantalla completa).

signal cambio_recursos
signal cambio_turno
signal logro_desbloqueado(id: String)

const VERSION_GUARDADO := 1   # los campos nuevos son opcionales: los guardados antiguos siguen valiendo
const RUTA := "user://guardado.json"
const RUTA_RESPALDO := "user://guardado.bak"
const RUTA_AJUSTES := "user://ajustes.cfg"
const TURNO_MAXIMO := 4

# --- Progreso (se guarda) ---
var turno := 1
var creditos := 0
var experiencia := 0
var misiones_hechas := {}   # id_mision -> "ok" | "fallo" | "incidente"
var repeticiones := {}      # id_encargo -> veces completado (reduce premio)
var mejoras := {}           # id_mejora -> true
var decisiones := []        # registro: {turno, caso, decision, acierto}
var turno_cerrado := false
var encargos_turno := 0
var fondo_activo := "vista"
var racha := 0              # aciertos seguidos (multiplica premios)
var mejor_racha := 0
var reputacion := 70        # salud de la red, 0-100
var logros := {}            # id_logro -> true
var contadores := {}        # "verificaciones", etc.
var estadisticas := {}      # "turno" -> {ok, fallo, incidente, creditos}
var mejor_escaner := 0
var escaner_turno := 0      # partidas premiadas del Escáner en este turno

# --- Ajustes (archivo aparte) ---
var sustos_activos := true
var volumen := 0.8
var sin_temporizador := false
var animaciones_reducidas := false
var pantalla_completa := false

# --- Solo en memoria ---
var incidente_pendiente := ""


func _ready() -> void:
	get_tree().root.theme = Tema.crear()
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_AJUSTES) == OK:
		sustos_activos = bool(cfg.get_value("ajustes", "sustos_activos", true))
		volumen = float(cfg.get_value("ajustes", "volumen", 0.8))
		sin_temporizador = bool(cfg.get_value("ajustes", "sin_temporizador", false))
		animaciones_reducidas = bool(cfg.get_value("ajustes", "animaciones_reducidas", false))
		pantalla_completa = bool(cfg.get_value("ajustes", "pantalla_completa", false))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volumen, 0.0001)))
	if pantalla_completa:
		aplicar_pantalla()


func _unhandled_key_input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_F11:
		pantalla_completa = not pantalla_completa
		aplicar_pantalla()
		guardar_ajustes()


func aplicar_pantalla() -> void:
	if pantalla_completa:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func guardar_ajustes() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ajustes", "sustos_activos", sustos_activos)
	cfg.set_value("ajustes", "volumen", volumen)
	cfg.set_value("ajustes", "sin_temporizador", sin_temporizador)
	cfg.set_value("ajustes", "animaciones_reducidas", animaciones_reducidas)
	cfg.set_value("ajustes", "pantalla_completa", pantalla_completa)
	cfg.save(RUTA_AJUSTES)


# ---------------- Partida ----------------
func nueva_partida() -> void:
	turno = 1
	creditos = 0
	experiencia = 0
	misiones_hechas = {}
	repeticiones = {}
	mejoras = {}
	decisiones = []
	turno_cerrado = false
	encargos_turno = 0
	fondo_activo = "vista"
	racha = 0
	mejor_racha = 0
	reputacion = 70
	logros = {}
	contadores = {}
	estadisticas = {}
	mejor_escaner = 0
	escaner_turno = 0
	incidente_pendiente = ""
	guardar()


func existe_guardado_valido() -> bool:
	return _leer(RUTA) != null or _leer(RUTA_RESPALDO) != null


func resumen_guardado() -> String:
	var d = _leer(RUTA)
	if d == null:
		d = _leer(RUTA_RESPALDO)
	if d == null:
		return "Aún no hay ninguna partida guardada."
	var xp := int(d.get("experiencia", 0))
	return "Partida guardada · Turno %d · Nivel %d · %d créditos" % [
		int(d.get("turno", 1)), 1 + xp / 100, int(d.get("creditos", 0))]


func continuar() -> bool:
	var datos = _leer(RUTA)
	if datos == null:
		datos = _leer(RUTA_RESPALDO)
	if datos == null:
		return false
	_aplicar(datos)
	return true


func guardar() -> void:
	# Copia el guardado anterior como respaldo antes de sobrescribir.
	if FileAccess.file_exists(RUTA):
		DirAccess.copy_absolute(RUTA, RUTA_RESPALDO)
	var archivo := FileAccess.open(RUTA, FileAccess.WRITE)
	if archivo == null:
		push_warning("No se pudo guardar la partida.")
		return
	archivo.store_string(JSON.stringify(_empaquetar()))
	archivo.close()


func _empaquetar() -> Dictionary:
	return {
		"version": VERSION_GUARDADO,
		"turno": turno,
		"creditos": creditos,
		"experiencia": experiencia,
		"misiones_hechas": misiones_hechas,
		"repeticiones": repeticiones,
		"mejoras": mejoras,
		"decisiones": decisiones,
		"turno_cerrado": turno_cerrado,
		"encargos_turno": encargos_turno,
		"fondo_activo": fondo_activo,
		"racha": racha,
		"mejor_racha": mejor_racha,
		"reputacion": reputacion,
		"logros": logros,
		"contadores": contadores,
		"estadisticas": estadisticas,
		"mejor_escaner": mejor_escaner,
		"escaner_turno": escaner_turno,
	}


func _leer(ruta: String):
	## Devuelve el diccionario si el archivo es válido; si no, null.
	if not FileAccess.file_exists(ruta):
		return null
	var texto := FileAccess.get_file_as_string(ruta)
	var datos = JSON.parse_string(texto)
	if typeof(datos) != TYPE_DICTIONARY:
		return null
	if int(datos.get("version", 0)) != VERSION_GUARDADO:
		return null
	if not datos.has("turno") or not datos.has("creditos"):
		return null
	return datos


func _aplicar(d: Dictionary) -> void:
	turno = clampi(int(d.get("turno", 1)), 1, TURNO_MAXIMO)
	creditos = int(d.get("creditos", 0))
	experiencia = int(d.get("experiencia", 0))
	misiones_hechas = d.get("misiones_hechas", {})
	repeticiones = d.get("repeticiones", {})
	mejoras = d.get("mejoras", {})
	decisiones = d.get("decisiones", [])
	turno_cerrado = bool(d.get("turno_cerrado", false))
	encargos_turno = int(d.get("encargos_turno", 0))
	fondo_activo = str(d.get("fondo_activo", "vista"))
	racha = int(d.get("racha", 0))
	mejor_racha = int(d.get("mejor_racha", 0))
	reputacion = clampi(int(d.get("reputacion", 70)), 0, 100)
	logros = d.get("logros", {})
	contadores = d.get("contadores", {})
	estadisticas = d.get("estadisticas", {})
	mejor_escaner = int(d.get("mejor_escaner", 0))
	escaner_turno = int(d.get("escaner_turno", 0))
	incidente_pendiente = ""
	cambio_recursos.emit()
	cambio_turno.emit()


# ---------------- Recursos ----------------
func ganar(cred: int, xp: int) -> void:
	creditos += cred
	experiencia += xp
	if nivel() >= 5:
		desbloquear("nivel_5")
	cambio_recursos.emit()


func gastar(cantidad: int) -> bool:
	if creditos < cantidad:
		return false
	creditos -= cantidad
	cambio_recursos.emit()
	return true


func nivel() -> int:
	return 1 + experiencia / 100


func progreso_nivel() -> int:
	return experiencia % 100


# ---------------- Racha y reputación ----------------
func sumar_racha() -> void:
	racha += 1
	mejor_racha = maxi(mejor_racha, racha)
	if racha >= 5:
		desbloquear("racha_5")
	cambio_recursos.emit()


func romper_racha() -> void:
	racha = 0
	cambio_recursos.emit()


## x1.0 con 1 acierto, +10 % por cada acierto seguido, máximo x1.5.
func multiplicador_racha() -> float:
	return 1.0 + 0.1 * clampi(racha - 1, 0, 5)


func cambiar_reputacion(delta: int) -> void:
	reputacion = clampi(reputacion + delta, 0, 100)
	cambio_recursos.emit()


# ---------------- Misiones y estadísticas ----------------
func mision_hecha(id: String) -> bool:
	return misiones_hechas.has(id)


func registrar_decision(caso: String, decision: String, acierto: bool) -> void:
	decisiones.append({
		"turno": turno,
		"caso": caso,
		"decision": decision,
		"acierto": acierto,
	})


func registrar_resultado(final: String, cred: int) -> void:
	var e := estadisticas_turno(turno)
	e[final] = int(e.get(final, 0)) + 1
	e["creditos"] = int(e["creditos"]) + cred
	estadisticas[str(turno)] = e


func estadisticas_turno(t: int) -> Dictionary:
	var e: Dictionary = estadisticas.get(str(t), {})
	return {
		"ok": int(e.get("ok", 0)),
		"fallo": int(e.get("fallo", 0)),
		"incidente": int(e.get("incidente", 0)),
		"creditos": int(e.get("creditos", 0)),
	}


## 3 estrellas: todo correcto; 2: un error como máximo; 1: el resto.
func estrellas_turno(t: int) -> int:
	var casos := Contenido.casos_del_turno(t)
	if casos.is_empty():
		return 0
	var bien := 0
	for c in casos:
		if str(misiones_hechas.get(c["id"], "")) == "ok":
			bien += 1
	if bien == casos.size():
		return 3
	if bien >= casos.size() - 1:
		return 2
	return 1


func premio_con_repeticion(id: String, base: int) -> int:
	## Cada repetición exacta del mismo encargo paga menos (mínimo 25 %).
	var veces: int = int(repeticiones.get(id, 0))
	var factor := maxf(0.25, 1.0 - 0.35 * veces)
	return int(round(base * factor))


func contar_repeticion(id: String) -> void:
	repeticiones[id] = int(repeticiones.get(id, 0)) + 1


func sumar_contador(id: String, n: int = 1) -> int:
	contadores[id] = int(contadores.get(id, 0)) + n
	return int(contadores[id])


# ---------------- Logros ----------------
func desbloquear(id: String) -> void:
	if logros.has(id) or Logros.datos(id).is_empty():
		return
	logros[id] = true
	logro_desbloqueado.emit(id)
	guardar()


# ---------------- Turnos ----------------
func cerrar_turno() -> void:
	turno_cerrado = true
	if estrellas_turno(turno) == 3 and int(estadisticas_turno(turno)["incidente"]) == 0:
		desbloquear("turno_limpio")
	if turno >= TURNO_MAXIMO:
		desbloquear("final")
	guardar()
	cambio_turno.emit()


func avanzar_turno() -> bool:
	if turno >= TURNO_MAXIMO:
		return false
	turno += 1
	turno_cerrado = false
	encargos_turno = 0
	escaner_turno = 0
	guardar()
	cambio_turno.emit()
	return true


## Nota de la evaluación final: 75 % aciertos en misiones principales + 25 % reputación.
func nota_final() -> Dictionary:
	var total := 0
	var bien := 0
	for t in range(1, TURNO_MAXIMO + 1):
		for c in Contenido.casos_del_turno(t):
			total += 1
			if str(misiones_hechas.get(c["id"], "")) == "ok":
				bien += 1
	var pct := 100.0 * bien / maxi(total, 1)
	var puntaje := pct * 0.75 + reputacion * 0.25
	var letra := "D"
	var titulo := "Aprendiz en apuros"
	var color := Tema.PELIGRO
	if puntaje >= 92.0:
		letra = "S"
		titulo = "Defensor de élite"
		color = Tema.AVISO
	elif puntaje >= 80.0:
		letra = "A"
		titulo = "Analista experto"
		color = Tema.OK
	elif puntaje >= 65.0:
		letra = "B"
		titulo = "Técnico confiable"
		color = Tema.ACENTO
	elif puntaje >= 50.0:
		letra = "C"
		titulo = "Técnico en formación"
		color = Tema.ACENTO_2
	return {
		"letra": letra,
		"titulo": titulo,
		"color": color,
		"aciertos": bien,
		"total": total,
		"porcentaje": int(round(pct)),
		"puntaje": int(round(puntaje)),
	}
