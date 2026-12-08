class_name Contenido
## Datos de las misiones principales. Solo texto: ninguna regla de ventanas aquí.
## Cada caso tiene un id estable (se usa en el guardado, no lo cambies después).
##
## Campos de un caso:
##   id, turno, remitente, direccion, asunto, cuerpo
##   enlace   -> {"texto": lo que se ve, "destino": adónde lleva de verdad} o {}
##   adjunto  -> nombre del archivo o ""
##   sospechoso -> true si lo correcto es reportar
##   incidente  -> "adjunto" | "contrasena" | "" (qué pasa si el jugador cae)
##   pistas     -> lista de {"zona": "remitente|enlace|adjunto|cuerpo", "texto": ...}
##   verificacion -> lo que responde el compañero cuando se le consulta
##   explicacion  -> se muestra DESPUÉS de decidir
##   credito, xp  -> recompensa base

const DOMINIO := "empresa.local"

const TURNOS := {
	1: {
		"titulo": "Turno 1: Primer día",
		"intro": "Bienvenido, técnico. Hoy revisas la bandeja de entrada del equipo. Decide qué es legítimo y qué hay que reportar.",
	},
	2: {
		"titulo": "Turno 2: Adjuntos y cuarentena",
		"intro": "Hoy llegan muchos archivos. Fíjate en el nombre real del adjunto y en quién lo envía.",
	},
	3: {
		"titulo": "Turno 3: Incidente combinado",
		"intro": "Día complicado: correos y archivos se mezclan. Si algo sale mal, tendrás que contener el equipo.",
	},
	4: {
		"titulo": "Turno 4: Ingeniería social",
		"intro": "Los atacantes ya no solo envían virus: intentan que les des tus códigos o que abras «premios». Comprueba cada destino antes de confiar.",
	},
}


static func casos_del_turno(t: int) -> Array:
	var salida := []
	for c in CASOS:
		if c["turno"] == t:
			salida.append(c)
	return salida


static func caso_por_id(id: String) -> Dictionary:
	for c in CASOS:
		if c["id"] == id:
			return c
	return {}


const CASOS := [
	# ---------------- TURNO 1 ----------------
	{
		"id": "t1_factura", "turno": 1,
		"remitente": "Marta Núñez", "direccion": "marta.nunez@empresa-1ocal.com",
		"asunto": "Factura de octubre, urgente",
		"cuerpo": "Hola, te paso la factura de octubre. Ábrela hoy mismo porque contabilidad cierra a las 5 y si no, nos multan. Gracias.",
		"enlace": {}, "adjunto": "factura_octubre.pdf.exe",
		"sospechoso": true, "incidente": "adjunto",
		"pistas": [
			{"zona": "remitente", "texto": "El dominio es empresa-1ocal.com (con el número 1). El real es empresa.local."},
			{"zona": "adjunto", "texto": "Parece un PDF, pero termina en .exe: es un programa, no un documento."},
			{"zona": "cuerpo", "texto": "Mete prisa y amenaza con una multa para que no pienses."},
		],
		"verificacion": "Marta responde por chat: «¿Yo? No te mandé ninguna factura hoy. Tampoco uso otra dirección que la de la empresa.»",
		"explicacion": "Un archivo que muestra «.pdf» pero termina en «.exe» es un truco clásico. Además el dominio imitaba al de la empresa y el mensaje metía prisa. Lo correcto era verificar con Marta por otro canal y reportarlo.",
		"credito": 60, "xp": 40,
	},
	{
		"id": "t1_banco", "turno": 1,
		"remitente": "Banco Andino", "direccion": "seguridad@banco-andino-verifica.xyz",
		"asunto": "Tu cuenta será bloqueada",
		"cuerpo": "Detectamos un acceso extraño. Para evitar el bloqueo, confirma tus datos ahora en el enlace de abajo.",
		"enlace": {"texto": "https://bancoandino.ec/seguro", "destino": "http://banco-andino-verifica.xyz/login"},
		"adjunto": "", "sospechoso": true, "incidente": "contrasena",
		"pistas": [
			{"zona": "remitente", "texto": "El dominio termina en .xyz y no coincide con el del banco."},
			{"zona": "enlace", "texto": "El texto del enlace dice bancoandino.ec, pero el destino real es otro sitio."},
			{"zona": "cuerpo", "texto": "Amenaza con bloquear la cuenta y pide datos por correo; los bancos no lo hacen."},
		],
		"verificacion": "Un compañero de seguridad confirma: «El banco nunca pide claves por correo. Entra siempre escribiendo la dirección tú mismo.»",
		"explicacion": "El enlace mostraba una dirección y llevaba a otra. Pasar el cursor sobre un enlace antes de hacer clic revela el destino real. Lo correcto era reportarlo sin abrir nada.",
		"credito": 50, "xp": 35,
	},
	{
		"id": "t1_ti", "turno": 1,
		"remitente": "Soporte TI", "direccion": "soporte@empresa.local",
		"asunto": "Mantenimiento programado el viernes",
		"cuerpo": "El viernes de 18:00 a 19:00 el correo estará en mantenimiento. No necesitas hacer nada. Guarda tu trabajo antes de esa hora.",
		"enlace": {}, "adjunto": "", "sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "El dominio es el de la empresa y coincide con avisos anteriores de Soporte."},
			{"zona": "cuerpo", "texto": "No pide datos, no trae enlaces ni adjuntos y no mete prisa."},
		],
		"verificacion": "Soporte TI confirma el aviso en el tablón interno.",
		"explicacion": "Este era legítimo: dominio correcto, ningún enlace ni adjunto y no pide nada. Reportar todo sin mirar también es un error: se pierde tiempo y se ignoran avisos reales.",
		"credito": 30, "xp": 20,
	},
	{
		"id": "t1_reunion", "turno": 1,
		"remitente": "Carlos Vega (Jefe de área)", "direccion": "carlos.vega@empresa.local",
		"asunto": "Reunión de equipo, jueves 10:00",
		"cuerpo": "Buenos días. Recordatorio de la reunión del jueves a las 10:00 en la sala 2. Trae tus pendientes.",
		"enlace": {}, "adjunto": "", "sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "Dirección interna correcta y conversación previa con el mismo asunto."},
			{"zona": "cuerpo", "texto": "Mensaje normal: sin enlaces, sin adjuntos, sin urgencia."},
		],
		"verificacion": "Carlos confirma en persona: la reunión sigue en pie.",
		"explicacion": "Legítimo: remitente interno, contenido cotidiano y nada que abrir.",
		"credito": 30, "xp": 20,
	},
	# ---------------- TURNO 2 ----------------
	{
		"id": "t2_cv", "turno": 2,
		"remitente": "Javier Solís", "direccion": "javier.solis.empleo@mail-rapido.net",
		"asunto": "Mi currículum para la vacante",
		"cuerpo": "Adjunto mi currículum. Para verlo bien, activa el contenido o las macros cuando Word te lo pida.",
		"enlace": {}, "adjunto": "CV_Javier_Solis.docm",
		"sospechoso": true, "incidente": "adjunto",
		"pistas": [
			{"zona": "adjunto", "texto": "La extensión .docm es un documento con macros, que son pequeños programas."},
			{"zona": "cuerpo", "texto": "Pide activar macros: un currículum normal nunca lo necesita."},
			{"zona": "remitente", "texto": "Dirección de un servicio gratuito desconocido, no hay vacante abierta."},
		],
		"verificacion": "RR. HH. responde: «No tenemos ninguna vacante abierta con ese nombre.»",
		"explicacion": "Pedir «activar macros» es una señal fuerte. El archivo .docm puede ejecutar código al abrirse. Lo correcto era no abrirlo y reportarlo.",
		"credito": 70, "xp": 45,
	},
	{
		"id": "t2_rrhh", "turno": 2,
		"remitente": "Recursos Humanos", "direccion": "rrhh@empresa.local",
		"asunto": "Calendario de vacaciones 2027",
		"cuerpo": "Adjuntamos el calendario de vacaciones para que lo revises. Si hay conflictos, responde antes del lunes.",
		"enlace": {}, "adjunto": "calendario_vacaciones.xlsx",
		"sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "Dirección interna y mismo remitente de otros avisos de RR. HH."},
			{"zona": "adjunto", "texto": "Un .xlsx sin macros (no es .xlsm) y es lo que se esperaba recibir."},
		],
		"verificacion": "RR. HH. confirma que envió el calendario hoy.",
		"explicacion": "Legítimo: remitente interno, adjunto esperado y de un tipo sin macros.",
		"credito": 35, "xp": 25,
	},
	{
		"id": "t2_paquete", "turno": 2,
		"remitente": "EnvíoExpress", "direccion": "no-responder@envio-express-entregas.top",
		"asunto": "No pudimos entregar tu paquete",
		"cuerpo": "Tu paquete está retenido. Descarga la guía de entrega adjunta y preséntala en la oficina.",
		"enlace": {}, "adjunto": "guia_entrega.zip",
		"sospechoso": true, "incidente": "adjunto",
		"pistas": [
			{"zona": "remitente", "texto": "Dominio .top desconocido; nadie en la oficina espera un paquete."},
			{"zona": "adjunto", "texto": "Una guía de entrega no debería venir comprimida en .zip."},
			{"zona": "cuerpo", "texto": "No menciona nombre, dirección ni número de seguimiento."},
		],
		"verificacion": "Recepción dice: «Hoy no esperábamos ninguna entrega.»",
		"explicacion": "Los mensajes genéricos de «paquete retenido» son comunes. Un .zip inesperado puede esconder un programa. Lo correcto era consultar y reportar.",
		"credito": 60, "xp": 40,
	},
	{
		"id": "t2_proveedor", "turno": 2,
		"remitente": "Distribuciones Andes", "direccion": "ventas@distribuciones-andes.ec",
		"asunto": "Cotización pedida el martes",
		"cuerpo": "Como acordamos por teléfono, aquí va la cotización de papelería. Quedamos atentos.",
		"enlace": {}, "adjunto": "cotizacion_papeleria.pdf",
		"sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "Mismo dominio que los correos anteriores de este proveedor."},
			{"zona": "cuerpo", "texto": "Hace referencia a una llamada real que sí ocurrió."},
			{"zona": "adjunto", "texto": "Es un PDF real: termina en .pdf y no tiene doble extensión."},
		],
		"verificacion": "Compras confirma: «Sí, pedimos esa cotización el martes.»",
		"explicacion": "Legítimo: proveedor conocido, contexto coherente y adjunto esperado.",
		"credito": 35, "xp": 25,
	},
	# ---------------- TURNO 3 ----------------
	{
		"id": "t3_gerente", "turno": 3,
		"remitente": "Laura Ríos (Gerente)", "direccion": "laura.rios.gerencia@mail-rapido.net",
		"asunto": "Favor confidencial",
		"cuerpo": "Estoy en una reunión y no puedo llamar. Necesito que compres 5 tarjetas de regalo de 100 dólares y me envíes los códigos por aquí. No se lo digas a nadie.",
		"enlace": {}, "adjunto": "", "sospechoso": true, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "La gerente escribe desde su correo de la empresa, no desde un servicio gratuito."},
			{"zona": "cuerpo", "texto": "Pide dinero, códigos y secreto, y dice que no puede hablar."},
		],
		"verificacion": "Laura responde en persona: «Yo no escribí eso. Avisa a seguridad.»",
		"explicacion": "Es una suplantación de jefe. No trae enlaces ni archivos, pero pide dinero, secreto y evita que verifiques. Lo correcto era confirmar por otro medio y reportar.",
		"credito": 80, "xp": 50,
	},
	{
		"id": "t3_clave", "turno": 3,
		"remitente": "Mesa de Ayuda", "direccion": "ayuda@empresa-soporte.info",
		"asunto": "Tu contraseña vence hoy",
		"cuerpo": "Tu contraseña vence en pocas horas. Ingresa desde el botón para renovarla y no perder el acceso.",
		"enlace": {"texto": "https://empresa.local/renovar", "destino": "http://empresa-soporte.info/renovar-clave"},
		"adjunto": "", "sospechoso": true, "incidente": "contrasena",
		"pistas": [
			{"zona": "remitente", "texto": "Dominio empresa-soporte.info; el de Soporte TI es empresa.local."},
			{"zona": "enlace", "texto": "El texto parece interno, pero el destino es un sitio externo."},
			{"zona": "cuerpo", "texto": "Genera urgencia con una fecha límite de horas."},
		],
		"verificacion": "Soporte TI: «Nosotros no enviamos enlaces para renovar claves. Se hace desde el equipo.»",
		"explicacion": "Un enlace que parece interno pero lleva fuera es una página falsa para robar contraseñas. Si ya se escribió la clave, hay que cambiarla y activar verificación adicional.",
		"credito": 70, "xp": 45,
	},
	{
		"id": "t3_nomina", "turno": 3,
		"remitente": "Finanzas", "direccion": "finanzas@empresa.local",
		"asunto": "Comprobante de nómina de noviembre",
		"cuerpo": "Tu comprobante de nómina de noviembre está adjunto en PDF. Cualquier diferencia, responde a este correo.",
		"enlace": {}, "adjunto": "nomina_noviembre.pdf",
		"sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "Dirección interna correcta, mismo formato mensual de siempre."},
			{"zona": "adjunto", "texto": "PDF simple con el nombre habitual, sin doble extensión."},
		],
		"verificacion": "Finanzas confirma que ya envió los comprobantes del mes.",
		"explicacion": "Legítimo: es mensual, llega del área correcta y el adjunto coincide con lo habitual.",
		"credito": 35, "xp": 25,
	},
	{
		"id": "t3_factura2", "turno": 3,
		"remitente": "Contabilidad Norte", "direccion": "facturas@contabilidad-norte.co",
		"asunto": "Factura vencida, último aviso",
		"cuerpo": "Su factura está vencida. Abra el comprobante adjunto para evitar cargos. Es el último aviso.",
		"enlace": {}, "adjunto": "comprobante_pago.scr",
		"sospechoso": true, "incidente": "adjunto",
		"pistas": [
			{"zona": "adjunto", "texto": "La extensión .scr es un programa ejecutable disfrazado de comprobante."},
			{"zona": "remitente", "texto": "Proveedor desconocido: no aparece en ninguna orden de compra."},
			{"zona": "cuerpo", "texto": "«Último aviso» y «evitar cargos»: urgencia sin detalles de la factura."},
		],
		"verificacion": "Compras: «No tenemos ningún proveedor con ese nombre.»",
		"explicacion": "Extensiones como .scr, .exe o .js nunca son comprobantes. Un proveedor desconocido más urgencia es motivo para verificar y reportar.",
		"credito": 80, "xp": 55,
	},
	# ---------------- TURNO 4 ----------------
	{
		"id": "t4_mfa", "turno": 4,
		"remitente": "Seguridad de Cuentas", "direccion": "alertas@empresa-login.net",
		"asunto": "¿Fuiste tú? Aprueba este inicio de sesión",
		"cuerpo": "Detectamos un inicio de sesión desde un equipo nuevo. Si fuiste tú, entra al enlace y escribe el código de 6 dígitos que te llegó al móvil para aprobarlo.",
		"enlace": {"texto": "https://login.empresa.local/aprobar", "destino": "http://empresa-login.net/aprobar-codigo"},
		"adjunto": "", "sospechoso": true, "incidente": "contrasena",
		"pistas": [
			{"zona": "remitente", "texto": "empresa-login.net no es empresa.local: el sistema real no escribe desde otro dominio."},
			{"zona": "enlace", "texto": "El texto aparenta ser interno, pero el destino real es empresa-login.net."},
			{"zona": "cuerpo", "texto": "Pide el código de verificación del móvil: ese código nunca se comparte con nadie."},
		],
		"verificacion": "Soporte TI: «Jamás te pediremos el código del móvil. Si no iniciaste sesión, alguien ya tiene tu contraseña.»",
		"explicacion": "Cuando un atacante ya tiene tu contraseña, intenta que le dictes el código de verificación. Ese código es solo tuyo: compartirlo es entregar la cuenta. Lo correcto era reportarlo y cambiar la contraseña.",
		"credito": 85, "xp": 55,
	},
	{
		"id": "t4_nube", "turno": 4,
		"remitente": "Nube Empresa", "direccion": "notificaciones@empresa.local",
		"asunto": "Carlos Vega compartió «Plan_Q1.xlsx» contigo",
		"cuerpo": "Carlos Vega te dio acceso de edición al archivo Plan_Q1.xlsx, el que presentó en la reunión del jueves. Puedes abrirlo desde la nube interna.",
		"enlace": {"texto": "https://nube.empresa.local/archivo/Plan_Q1", "destino": "https://nube.empresa.local/archivo/Plan_Q1"},
		"adjunto": "", "sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "Dirección interna del sistema de la nube de la empresa."},
			{"zona": "enlace", "texto": "El texto y el destino real coinciden y son del dominio interno."},
			{"zona": "cuerpo", "texto": "Menciona algo real: el archivo que Carlos presentó en la reunión."},
		],
		"verificacion": "Carlos confirma: «Sí, te lo compartí para que lo revises.»",
		"explicacion": "Legítimo: el enlace lleva exactamente a donde dice, dentro de la empresa, y el contexto es real. Comprobar el destino también sirve para confiar en lo que sí es seguro.",
		"credito": 40, "xp": 30,
	},
	{
		"id": "t4_premio", "turno": 4,
		"remitente": "Tech Regalos", "direccion": "premios@regalos-tech.shop",
		"asunto": "¡Ganaste una memoria USB de 128 GB!",
		"cuerpo": "Felicidades, fuiste elegido en nuestro sorteo anual. Abre el catálogo adjunto, elige tu premio y confirma tus datos antes de 24 horas.",
		"enlace": {}, "adjunto": "catalogo_premios.pdf.lnk",
		"sospechoso": true, "incidente": "adjunto",
		"pistas": [
			{"zona": "remitente", "texto": "Nunca participaste en un sorteo de esta tienda .shop."},
			{"zona": "adjunto", "texto": "Termina en .lnk: es un acceso directo que puede ejecutar comandos ocultos."},
			{"zona": "cuerpo", "texto": "Premio inesperado más un plazo de 24 horas: cebo clásico."},
		],
		"verificacion": "Marketing de la empresa: «No organizamos ningún sorteo con ese proveedor.»",
		"explicacion": "Los premios que nunca pediste son un cebo. El adjunto .lnk se disfraza de PDF pero lanza comandos al abrirse. Lo correcto era no abrirlo y reportarlo.",
		"credito": 75, "xp": 50,
	},
	{
		"id": "t4_encuesta", "turno": 4,
		"remitente": "Recursos Humanos", "direccion": "rrhh@empresa.local",
		"asunto": "Encuesta anónima de clima laboral",
		"cuerpo": "Como cada año, te invitamos a responder la encuesta de clima laboral. Es anónima, dura 5 minutos y no pide datos personales ni contraseñas. Fecha límite: fin de mes.",
		"enlace": {"texto": "https://intranet.empresa.local/encuesta", "destino": "https://intranet.empresa.local/encuesta"},
		"adjunto": "", "sospechoso": false, "incidente": "",
		"pistas": [
			{"zona": "remitente", "texto": "Dirección interna de RR. HH., la de siempre."},
			{"zona": "enlace", "texto": "El enlace lleva a la intranet de la empresa, igual que su texto."},
			{"zona": "cuerpo", "texto": "Plazo amplio, sin amenazas y aclara que no pide contraseñas."},
		],
		"verificacion": "RR. HH. confirma que la encuesta salió esta mañana.",
		"explicacion": "Legítimo: remitente interno, enlace coherente y sin presión. Un plazo razonable no es lo mismo que la urgencia artificial.",
		"credito": 35, "xp": 25,
	},
]
