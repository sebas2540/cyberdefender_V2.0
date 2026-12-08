class_name Logros
## Lista de logros. Los ids se guardan en la partida: no los cambies después.
## Se desbloquean con Estado.desbloquear(id).

const LISTA := [
	{"id": "primer_caso", "icono": "📨", "nombre": "Primer día", "desc": "Resuelve tu primer correo."},
	{"id": "detective", "icono": "🔍", "nombre": "Detective", "desc": "Examina todas las pistas de un correo antes de acertar."},
	{"id": "verificador", "icono": "💬", "nombre": "Mejor preguntar", "desc": "Verifica 5 correos con un compañero."},
	{"id": "racha_5", "icono": "🦅", "nombre": "Ojo de halcón", "desc": "Consigue 5 decisiones correctas seguidas."},
	{"id": "superviviente", "icono": "🛡", "nombre": "Superviviente", "desc": "Contén un incidente de seguridad."},
	{"id": "turno_limpio", "icono": "🧼", "nombre": "Turno impecable", "desc": "Cierra un turno con 3 estrellas y sin incidentes."},
	{"id": "comprador", "icono": "🛒", "nombre": "Inversión", "desc": "Compra tu primera mejora en la Tienda."},
	{"id": "coleccionista", "icono": "🎨", "nombre": "Coleccionista", "desc": "Consigue todos los fondos de escritorio."},
	{"id": "escaner_300", "icono": "⚡", "nombre": "Reflejos de acero", "desc": "Logra 300 puntos en el Escáner rápido."},
	{"id": "nivel_5", "icono": "⭐", "nombre": "Veterano", "desc": "Llega al nivel 5."},
	{"id": "final", "icono": "🏆", "nombre": "Defensor certificado", "desc": "Termina todos los turnos."},
]


static func datos(id: String) -> Dictionary:
	for l in LISTA:
		if l["id"] == id:
			return l
	return {}
