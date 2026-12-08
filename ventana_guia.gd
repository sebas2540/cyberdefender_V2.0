class_name VentanaGuia
extends VentanaBase
## Guía del técnico: cómo se juega, señales de alerta, incidentes, progreso y atajos.

const PESTANAS := [
	["Cómo jugar", """[font_size=18][b]Tu papel[/b][/font_size]
Eres el técnico de seguridad de [b]empresa.local[/b]. Cada turno llega una tanda de correos y tú decides cuáles son [color=#34d399]legítimos[/color] y cuáles hay que [color=#f87171]reportar[/color].

[font_size=18][b]Un turno, paso a paso[/b][/font_size]
[b]1.[/b] Abre [b]✉ Correo[/b] y elige un mensaje de la bandeja.
[b]2.[/b] Pulsa los botones [b]🔍 Examinar[/b] (Remitente, Enlace, Adjunto, Mensaje) para descubrir pistas.
[b]3.[/b] Pasa el cursor sobre los enlaces: debajo aparece su [b]destino real[/b].
[b]4.[/b] Si dudas, pulsa [b]💬 Verificar con compañero[/b]: te responde por chat.
[b]5.[/b] Decide: [b]✔ Es legítimo[/b] o [b]⚑ Reportar[/b]. Verás si acertaste y por qué.
[b]6.[/b] Cuando resuelvas todos los correos, ve a [b]⏱ Turno[/b] → [b]Cerrar turno[/b] y luego [b]Comenzar siguiente turno[/b].

[font_size=18][b]Cuidado[/b][/font_size]
Si haces clic en un adjunto o enlace peligroso [b]antes[/b] de decidir, se dispara un [color=#f87171]incidente[/color]: tendrás que contener el ataque en un minijuego. Nunca pierdes la partida: si fallas, se reinicia con más ayuda."""],
	["Señales de alerta", """[font_size=18][b]Remitente[/b][/font_size]
• Dominios parecidos pero distintos: [code]empresa-1ocal.com[/code] (un 1 en lugar de la l), [code]empresa-soporte.info[/code].
• Jefes o compañeros escribiendo desde correos gratuitos ([code]mail-rapido.net[/code]).
• Dominios raros: [code].xyz .top .shop[/code] que no tienen nada que ver con quien dicen ser.

[font_size=18][b]Enlaces[/b][/font_size]
• El texto visible puede mentir: lo que cuenta es el [b]destino real[/b].
• [code]bancoandino.ec.verifica-cuenta.xyz[/code] es de [b]verifica-cuenta.xyz[/b]: manda lo último antes de la primera barra.

[font_size=18][b]Adjuntos[/b][/font_size]
• Doble extensión: [code]factura.pdf.exe[/code] es un programa.
• Ejecutables disfrazados: [code].exe .scr .js .bat .lnk[/code].
• Macros: [code].docm .xlsm[/code] y mensajes que piden «activar contenido».
• Archivos [code].zip[/code] que nadie esperaba.

[font_size=18][b]Mensaje[/b][/font_size]
• Prisa, amenazas, multas, «último aviso».
• Premios que nunca pediste.
• Piden contraseñas, códigos del móvil, tarjetas regalo o secreto.

[font_size=18][b]Y lo legítimo...[/b][/font_size]
Dominio correcto, contexto real, sin presión y nada raro que abrir. [b]Reportarlo todo también es un error.[/b]"""],
	["Incidentes", """[font_size=18][b]Contención de archivo malicioso[/b][/font_size]
Aparece un registro de archivos con su hora, origen, actividad y firma. Debes encontrar el que causó la alarma (10:47) y ponerlo en [b]cuarentena[/b]. Cruza los datos: ¿quién llegó por correo, sin firma, y abrió una conexión justo antes de la alarma?

[font_size=18][b]Contraseña expuesta[/b][/font_size]
Escribiste tu contraseña en una página falsa. Aplica las acciones correctas [b]en orden[/b]. Piensa como en una casa: primero echas al intruso, luego cambias la llave y al final refuerzas la puerta. Hay acciones trampa que empeoran las cosas.

[font_size=18][b]Reglas[/b][/font_size]
• Tienes [b]75 segundos[/b] (puedes quitar el temporizador en Opciones).
• Si fallas o se acaba el tiempo, el minijuego se reinicia con [b]una ayuda más[/b].
• Al contenerlo cobras el [b]50 %[/b] del premio (75 % con la Póliza de contención) y la reputación baja un poco."""],
	["Progreso", """[font_size=18][b]₵ Créditos y ⭐ experiencia[/b][/font_size]
Cada correo resuelto da créditos y XP. Cada 100 XP subes un nivel.

[font_size=18][b]🔥 Racha[/b][/font_size]
Cada acierto seguido suma [b]+10 %[/b] al premio (máximo +50 %). Un error o un incidente la reinicia.

[font_size=18][b]🔍 Investigación completa[/b][/font_size]
Si examinas [b]todas[/b] las zonas de un correo antes de acertar, ganas [b]+20 %[/b] extra.

[font_size=18][b]🛡 Reputación de la red[/b][/font_size]
Empieza en 70 %. Sube con aciertos (+4) y baja con errores (−12) e incidentes (−6). Cuenta para la evaluación final.

[font_size=18][b]★ Estrellas del turno[/b][/font_size]
★★★ todo correcto · ★★ un fallo como máximo · ★ el resto.

[font_size=18][b]Otras formas de ganar[/b][/font_size]
• [b]★ Encargos extra[/b]: al terminar los correos principales puedes pedir 2 más por turno (repetirlos paga menos).
• [b]⚡ Escáner rápido[/b]: minijuego de reflejos; las 2 primeras partidas de cada turno dan créditos.
• [b]🛒 Tienda[/b]: mejoras útiles y fondos de escritorio.
• [b]🏆 Logros[/b]: 11 retos para completar.

[font_size=18][b]Evaluación final[/b][/font_size]
Al cerrar el turno 4 recibes una nota de [b]S[/b] a [b]D[/b]: 75 % por aciertos en correos principales y 25 % por la reputación de la red."""],
	["Atajos", """[font_size=18][b]Teclado y ratón[/b][/font_size]
• [b]Esc[/b]: cierra la ventana activa.
• [b]F11[/b]: pantalla completa.
• [b]← / →[/b] (o A / D): responder en el Escáner rápido.
• [b]Clic[/b] en la pantalla de inicio de turno: saltarla.
• Arrastra las ventanas desde su barra de título.
• Botón [b]—[/b]: minimiza la ventana a la barra de tareas; pulsa su botón abajo para recuperarla.

[font_size=18][b]Guardado[/b][/font_size]
El juego guarda solo tras cada correo, compra y cierre de turno. También puedes usar [b]Inicio → Guardar partida[/b]. Siempre se conserva una copia de respaldo."""],
]


func _construir_contenido() -> void:
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenido.add_child(tabs)
	for i in PESTANAS.size():
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.scroll_active = true
		rt.text = PESTANAS[i][1]
		tabs.add_child(rt)
		tabs.set_tab_title(i, PESTANAS[i][0])
