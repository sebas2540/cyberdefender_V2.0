# CyberDefender — Registro completo del juego (versión 2.0)

> Simulador de ciberseguridad hecho en **Godot 4.7**. Eres el técnico de guardia de una empresa ficticia y tu trabajo es detectar correos maliciosos, contener ataques y mantener sana la red.

---

## 1. ¿De qué trata?

**CyberDefender** te pone frente al escritorio de un sistema operativo ficticio, **CyberOS**, en tu puesto de **técnico de seguridad de `empresa.local`**. Cada jornada (turno) llega a tu bandeja una tanda de correos. Algunos son normales (avisos de Recursos Humanos, reuniones, facturas reales…) y otros son **ataques**: phishing, adjuntos con virus, suplantación del jefe, robo de contraseñas o de códigos de verificación.

Tu misión es **leer con atención, investigar las pistas y decidir**:

- **✔ Es legítimo**: el correo es seguro.
- **⚑ Reportar**: el correo es un ataque.

Si caes en la trampa (abres un adjunto o un enlace peligroso antes de decidir), se dispara un **incidente de seguridad**: un sobresalto en pantalla seguido de un minijuego de contención contra reloj.

El objetivo educativo es que el jugador aprenda a reconocer las **señales reales de un ataque** (dominios falsos, dobles extensiones, macros, urgencia artificial, enlaces que no van a donde dicen…) y también a **confiar en lo legítimo**, porque reportarlo todo también es un error.

---

## 2. Cómo se juega (paso a paso)

### 2.1 Menú principal
| Botón | Qué hace |
|---|---|
| **▶ Continuar** | Retoma la última partida guardada. Solo está activo si existe un guardado. |
| **✚ Nueva partida** | Empieza desde el turno 1. Si ya hay partida, pide confirmación (se guarda una copia de respaldo). |
| **⟲ Cargar respaldo** | Restaura la copia de seguridad anterior (`guardado.bak`) y entra. |
| **⚙ Opciones** | Accesibilidad, imagen y sonido. |
| **⏻ Salir** | Cierra el juego. |

Debajo de los botones se ve un resumen de la partida guardada (turno, nivel y créditos) y, abajo, un **consejo de seguridad** que cambia cada 7 segundos.

### 2.2 Inicio de turno
Al entrar al escritorio aparece una pantalla tipo terminal con el número de turno, su título y la misión del día. **Haz clic para saltarla.** Después llega un aviso: *“Tienes N correos nuevos”*.

### 2.3 El escritorio (CyberOS)
- **Iconos** (arriba a la izquierda): Correo, Turno, Escáner, Tienda, Logros, Guía y Opciones. El icono de **Correo** muestra una insignia roja con los correos pendientes; el de **Turno** muestra **!** cuando puedes cerrar o avanzar de turno.
- **Barra de objetivo** (arriba al centro): siempre te dice qué hacer a continuación.
- **Barra de tareas** (abajo): botón **⬢ Inicio** (guardar, guía, logros, volver al menú, salir), botones de las ventanas abiertas, **🔥 racha**, **🛡 reputación de la red**, **⭐ nivel y XP**, **₵ créditos** y reloj.
- **Ventanas**: se arrastran por la barra de título, se minimizan con **—** y se cierran con **✕** o **Esc**.

### 2.4 Resolver un correo
La aplicación **Correo** tiene el aspecto de un cliente de correo web (estilo Gmail, en colores claros y esquinas rectas):
- **Barra superior:** logo, **buscador** (filtra por remitente, dirección, asunto o texto) y el progreso del turno (ej. 1/4) con la racha.
- **Lateral:** botón **✏ Encargo extra** (pide correos adicionales) y las carpetas **📥 Recibidos** (con el número de pendientes), **🕑 Pendientes**, **⭐ Destacados** (encargos extra) y **✔ Resueltos**.
- **Lista:** cada fila muestra remitente, hora, asunto y vista previa. Los pendientes van en **negrita**, los resueltos en gris con su etiqueta (✔ Correcto / ✖ Error / ⚠ Incidente) y el abierto se resalta en azul.
- **Lectura:** arriba la barra de acciones (**⚑ Reportar phishing**, **✔ Es legítimo**, **💬 Verificar**); debajo el asunto, el remitente con su dirección, el mensaje, el enlace en azul y la tarjeta del archivo adjunto.

1. Abre **✉ Correo** y elige un mensaje de la lista.
2. Lee remitente, dirección, asunto y cuerpo.
3. Pulsa los chips **🔍 Examinar** (👤 Remitente, 🔗 Enlace, 📎 Adjunto, 📝 Mensaje). Cada uno revela una **pista** con efecto de escritura.
4. **Pasa el cursor sobre los enlaces**: debajo aparece su **destino real** en color ámbar.
5. Si dudas, pulsa **💬 Verificar**: aparece un chat que “escribe…” y responde.
6. Decide con **✔ Es legítimo** o **⚑ Reportar phishing** (barra de acciones, encima del correo).
7. Aparece un **sello** (CORRECTO / DECISIÓN INCORRECTA / INCIDENTE CONTENIDO), el premio obtenido y la **explicación** de por qué era legítimo o sospechoso.

> ⚠ Hacer clic en el adjunto o el enlace de un correo malicioso **antes de decidir** dispara un incidente. En un correo legítimo no pasa nada, pero abrirlo no cuenta como decidir.

### 2.5 Cerrar el turno
Cuando no quedan correos principales pendientes, abre **⏱ Turno → 🔒 Cerrar turno**. Las estrellas del turno aparecen una a una (con confeti si son 3). Luego pulsa **▶ Comenzar siguiente turno**. Al cerrar el **turno 4** aparece **🏆 Ver evaluación final**.

---

## 3. Sistemas de juego

### 3.1 Recompensas
Cada correo tiene un premio base de **créditos (₵)** y **experiencia (XP)**.

| Resultado | Créditos | XP | Racha | Reputación |
|---|---|---|---|---|
| Acierto | base × multiplicador | base × multiplicador | +1 | **+4** |
| Error | 0 | 5 | se reinicia | **−12** |
| Incidente contenido | 50 % (75 % con Póliza) | 50 % (75 %) | se reinicia | **−6** |

**Multiplicador por acierto:**
- **🔥 Racha:** +10 % por cada acierto seguido a partir del segundo, máximo **+50 %**.
- **🔍 Investigación completa:** **+20 %** si examinaste *todas* las zonas con pista del correo antes de acertar.

Ejemplo: con racha x4 e investigación completa → ×1,5 (1 + 0,3 + 0,2).

### 3.2 Nivel
Cada **100 XP** subes un nivel (con confeti, sonido y aviso).

### 3.3 🛡 Reputación de la red
Empieza en **70 %** y va de 0 a 100. Su barra cambia de color: verde (≥60), amarillo (≥35), rojo. Pesa un 25 % en la nota final.

### 3.4 ★ Estrellas del turno
Se calculan sobre los correos principales del turno:
- ★★★ todos correctos
- ★★ como máximo un fallo
- ★ el resto

### 3.5 ★ Encargos extra
Al terminar los correos principales de un turno puedes **pedir encargos extra** (2 por turno; 3 con *Café doble*). Se generan al azar a partir de **6 plantillas** (factura falsa, recibo real, acceso suspendido, bono falso, aviso de TI real, petición de documento) con nombres, días, montos y dominios variables. Repetir la misma plantilla paga **35 % menos** cada vez (mínimo 25 %).

### 3.6 Evaluación final
Nota = **75 % aciertos** en los 16 correos principales + **25 % reputación**.

| Nota | Puntuación | Título |
|---|---|---|
| **S** | ≥ 92 | Defensor de élite |
| **A** | ≥ 80 | Analista experto |
| **B** | ≥ 65 | Técnico confiable |
| **C** | ≥ 50 | Técnico en formación |
| **D** | < 50 | Aprendiz en apuros |

La pantalla final muestra también aciertos, reputación, nivel, mejor racha, créditos, logros, récord del Escáner y las estrellas de cada turno, junto con un consejo personalizado.

---

## 4. Incidentes (minijuegos de contención)

Se disparan al abrir un adjunto o enlace peligroso. Secuencia:

1. **Sobresalto** (2,6 s): empieza la música de terror y una cara monstruosa aparece entre la interferencia de señal con un chillido digital, destellos rojos, franjas de interferencia, cursor falso, ventanas de error, alarma y pantalla temblando. *(Se puede desactivar en Opciones: entonces solo aparece un mensaje.)*
2. **Panel de recuperación** con temporizador de **75 s** (barra verde → amarilla → roja; en los últimos 10 s suena un tic y el contador late). Se puede quitar el temporizador en Opciones.
3. **Explicación** del caso y botón *Continuar*.

Si fallas o se acaba el tiempo, **nunca pierdes la partida**: el minijuego se reinicia con **un nivel más de ayuda** y te avisa cuántos intentos quedan. Solo puedes **equivocarte 2 veces**: al segundo error el equipo de TI contiene el incidente por ti, se muestra **la solución correcta** con su explicación y continúas con la recompensa reducida (sin el logro “Superviviente”).

### 4.1 Contención de archivo malicioso (adjuntos)
Alarma a las **10:47** por una conexión externa. Aparece un registro con 5 archivos (hora, origen, actividad, firma). Hay que elegir el culpable y pulsar **☣ Poner en cuarentena**.
- *Solución:* el archivo que llegó **por correo**, a las **10:42**, **sin firma digital**, que **abrió una conexión a internet**.
- Ayuda 1: pista de texto. Ayuda 2: se descartan 2 archivos inocentes.
- Mejora *Análisis múltiple*: muestra la ficha de todos los archivos a la vez.

### 4.2 Contraseña expuesta (enlaces de phishing)
Se ven tus sesiones activas (tu equipo y un dispositivo desconocido). Hay que aplicar 3 acciones **en orden**; las casillas Paso 1-2-3 se rellenan en verde.
- *Orden correcto:* **🚪 Cerrar sesiones desconocidas → 🔑 Cambiar la contraseña → 📱 Activar verificación adicional.**
- Trampas: *Reenviar el correo a todos* (lo propaga) y *No hacer nada* (deja al atacante dentro).
- Ayuda 1: pista “echa al intruso, cambia la llave, refuerza la puerta”. Ayuda 2: se desactivan las trampas.

---

## 5. ⚡ Escáner rápido (minijuego arcade)

- Duración: **30 segundos**.
- Aparece un elemento (enlace, archivo o remitente) y hay que clasificarlo: **✔ Seguro** (tecla **←** o **A**) o **⚠ Peligroso** (tecla **→** o **D**).
- Acierto: **10 puntos + 5 por cada nivel de combo** (máx. +30). Error: combo a cero, **−3 segundos** y se muestra la explicación.
- 27 elementos educativos (13 seguros y 14 peligrosos) que se barajan en cada partida.
- **Premio:** las 2 primeras partidas de cada turno dan `puntos ÷ 8` créditos (máx. 60) y `puntos ÷ 15` XP. Después solo da un poco de XP (modo práctica).
- Guarda tu récord; superarlo lanza confeti.

---

## 6. 🛒 Tienda

### Mejoras
| Mejora | Precio | Efecto |
|---|---|---|
| 🔗 Vista previa de enlaces | 80 ₵ | Muestra siempre el destino real de los enlaces. |
| ☕ Café doble | 100 ₵ | +1 encargo extra por turno (3 en vez de 2). |
| 📓 Cuaderno de pistas | 120 ₵ | Conserva todas las pistas examinadas, no solo la última. |
| 🧯 Póliza de contención | 140 ₵ | Los incidentes contenidos pagan el 75 % en vez del 50 %. |
| 🧪 Análisis múltiple | 150 ₵ | En incidentes de archivo, compara todas las fichas a la vez. |

### Fondos de escritorio
Azul Cyber (gratis), Noche, Aurora y Clásico (60 ₵ cada uno), Neón, Matriz y Brasa (90 ₵ cada uno). El color cambia con una transición suave.

---

## 7. 🏆 Logros (11)

| Logro | Cómo se consigue |
|---|---|
| 📨 Primer día | Resuelve tu primer correo. |
| 🔍 Detective | Examina todas las pistas de un correo antes de acertar. |
| 💬 Mejor preguntar | Verifica 5 correos con un compañero. |
| 🦅 Ojo de halcón | 5 decisiones correctas seguidas. |
| 🛡 Superviviente | Contén un incidente. |
| 🧼 Turno impecable | Cierra un turno con 3 estrellas y sin incidentes. |
| 🛒 Inversión | Compra tu primera mejora. |
| 🎨 Coleccionista | Consigue todos los fondos. |
| ⚡ Reflejos de acero | 300 puntos en el Escáner. |
| ⭐ Veterano | Llega al nivel 5. |
| 🏆 Defensor certificado | Termina todos los turnos. |

---

## 8. Contenido: los 4 turnos y sus 16 correos

> ⚠ **Contiene las soluciones.** Útil para probar el juego o para un docente.

### Turno 1 — Primer día
| Correo | Remitente | Solución | Señales |
|---|---|---|---|
| Factura de octubre, urgente | marta.nunez@**empresa-1ocal.com** | **Reportar** (incidente de adjunto) | Dominio con un “1”, adjunto `factura_octubre.pdf.exe`, prisa y multa. |
| Tu cuenta será bloqueada | seguridad@banco-andino-verifica**.xyz** | **Reportar** (incidente de contraseña) | Dominio .xyz, el enlace dice bancoandino.ec pero va a otro sitio, amenaza. |
| Mantenimiento programado el viernes | soporte@empresa.local | **Legítimo** | Dominio correcto, sin enlaces ni adjuntos, no pide nada. |
| Reunión de equipo, jueves 10:00 | carlos.vega@empresa.local | **Legítimo** | Remitente interno, mensaje cotidiano. |

### Turno 2 — Adjuntos y cuarentena
| Correo | Remitente | Solución | Señales |
|---|---|---|---|
| Mi currículum para la vacante | javier.solis.empleo@mail-rapido.net | **Reportar** (adjunto) | `CV_Javier_Solis.docm` con macros, pide “activar macros”, no hay vacante. |
| Calendario de vacaciones 2027 | rrhh@empresa.local | **Legítimo** | Interno, `.xlsx` sin macros, esperado. |
| No pudimos entregar tu paquete | no-responder@envio-express-entregas**.top** | **Reportar** (adjunto) | Dominio .top, `guia_entrega.zip` inesperado, mensaje genérico. |
| Cotización pedida el martes | ventas@distribuciones-andes.ec | **Legítimo** | Proveedor conocido, contexto real, PDF normal. |

### Turno 3 — Incidente combinado
| Correo | Remitente | Solución | Señales |
|---|---|---|---|
| Favor confidencial | laura.rios.gerencia@mail-rapido.net | **Reportar** | Suplantación del jefe: pide tarjetas regalo, secreto y evita llamar. |
| Tu contraseña vence hoy | ayuda@empresa-soporte.info | **Reportar** (contraseña) | Dominio falso, enlace “interno” que va fuera, urgencia. |
| Comprobante de nómina de noviembre | finanzas@empresa.local | **Legítimo** | Mensual, área correcta, PDF habitual. |
| Factura vencida, último aviso | facturas@contabilidad-norte.co | **Reportar** (adjunto) | `comprobante_pago.scr` ejecutable, proveedor desconocido, “último aviso”. |

### Turno 4 — Ingeniería social *(nuevo)*
| Correo | Remitente | Solución | Señales |
|---|---|---|---|
| ¿Fuiste tú? Aprueba este inicio de sesión | alertas@**empresa-login.net** | **Reportar** (contraseña) | Pide el código del móvil (fatiga MFA); el enlace va a empresa-login.net. |
| Carlos Vega compartió «Plan_Q1.xlsx» contigo | notificaciones@empresa.local | **Legítimo** | Enlace y destino coinciden y son internos; contexto real. |
| ¡Ganaste una memoria USB de 128 GB! | premios@regalos-tech**.shop** | **Reportar** (adjunto) | Premio nunca pedido, plazo de 24 h, `catalogo_premios.pdf.lnk`. |
| Encuesta anónima de clima laboral | rrhh@empresa.local | **Legítimo** | Interno, enlace coherente, plazo razonable, no pide contraseñas. |

---

## 9. Opciones

| Opción | Efecto |
|---|---|
| Permitir sobresaltos | Activa la cara entre la interferencia, destellos y alarma de los incidentes. Desactivada: solo un mensaje. |
| Incidentes sin temporizador | Quita la cuenta atrás de 75 s. |
| Reducir animaciones | Quita sacudidas, rebotes, destellos fuertes, confeti y efectos de escritura. |
| Pantalla completa | También con **F11** en cualquier momento. |
| Volumen | Volumen general (suena un tic de prueba al moverlo). |

Los ajustes se guardan aparte (`user://ajustes.cfg`) y valen para cualquier partida.

---

## 10. Controles y atajos

| Acción | Control |
|---|---|
| Abrir aplicación | Clic en su icono |
| Mover ventana | Arrastrar la barra de título |
| Minimizar / restaurar | Botón **—** / botón de la ventana en la barra de tareas |
| Cerrar ventana activa | **Esc** o **✕** |
| Pantalla completa | **F11** |
| Escáner: seguro / peligroso | **←** o **A** / **→** o **D** |
| Saltar pantalla de turno | Clic |

---

## 11. Guardado

- **Autoguardado** tras cada correo resuelto, compra, logro, partida del Escáner y cierre de turno.
- Manual: **⬢ Inicio → 💾 Guardar partida**.
- Archivo principal `user://guardado.json` y copia de respaldo automática `user://guardado.bak` (en Windows: `%APPDATA%\Godot\app_userdata\CyberDefender\`).
- **Compatibilidad:** las partidas de la versión anterior se cargan sin problema; los datos nuevos (racha, reputación, logros…) empiezan con valores por defecto.

---

## 12. Mejoras de esta versión (registro de cambios 1.0 → 2.0)

### Interfaz y aspecto
- **Tema visual completo “CyberOS”** con **esquinas rectas y colores sólidos**: ninguna caja, botón, ventana, barra, insignia ni avatar tiene esquinas redondeadas, y todos los rellenos y bordes son opacos (sin transparencias ni sombras difuminadas). Se aplica a todos los controles (botones con estados, listas, barras, pestañas, menús, tooltips y diálogos).
- **Fuentes del sistema** (Segoe UI, Consolas) con respaldo para emojis: los símbolos ✉ 🛒 ⚙ 🔍 ya no salen como cuadros.
- Resolución base subida a **1280×720**.
- **Menú principal nuevo**: fondo animado (rejilla en perspectiva, lluvia de código, barrido y líneas de monitor), escudo con candado y anillos girando, título con efecto glitch, botones que entran escalonados y crecen al pasar el cursor, resumen de la partida y consejos rotativos.
- **Escritorio nuevo**: fondo con degradado, luces flotantes, ondas y marca de agua; iconos en baldosas de color con insignias; barra de objetivo; barra de tareas con racha, reputación, nivel/XP, créditos con contador animado, reloj y fecha.
- **Iconos del escritorio** ilustrados (sobre, disco, escáner, carrito, trofeo, libro y engranaje) con flecha de acceso directo.
- **Ventanas** de bordes rectos, borde que se ilumina al enfocarlas y animaciones al abrir, cerrar y minimizar.
- **Correo rediseñado**: avatar con iniciales, dirección en fuente monoespaciada, cuerpo en panel, enlace con destino real, adjunto como chip, chips de examen que se marcan ✓, panel de pistas, chat con el compañero que “escribe…”, botones de decisión de colores y panel de resultado con sello animado.
- **Avisos emergentes** (toasts) para correos nuevos, compras, logros, subidas de nivel y guardado.
- **Pantalla de inicio de turno** tipo terminal con texto que se escribe solo.
- **Transiciones** con fundido entre menú y escritorio.

### Efectos y sonido
- **Sonidos sintetizados por código** (sin archivos): clic y hover en todos los botones, abrir/cerrar ventanas, acierto, error, monedas, subida de nivel, logro, correo nuevo, teclado, tic del temporizador, glitch, alarma y un **chillido digital** cuando aparece la cara.
- **Música de terror** generada por código (bucle de 12 s): zumbido grave en tritono, latido, notas agudas disonantes que crecen y se apagan, chirridos metálicos y susurros. Suena durante el incidente (fuerte en el sobresalto y más baja en el minijuego) y se apaga con un fundido al contenerlo. No suena si los sobresaltos están desactivados.
- Texto flotante “+60 ₵”, ventana que se tiñe de verde/rojo, sacudidas al fallar, confeti al subir de nivel, en turnos perfectos, récords y la evaluación final.
- **Interferencia de señal (glitch) con 16 fotogramas** (`recursos/glitch_frames.webp`, hoja de 4×4): en el **sobresalto del incidente** se reproducen en orden y una cara monstruosa aparece entre la interferencia, se acerca y se disuelve (sustituye a la antigua cara pixelada). Al **equivocarse** (correo, Escáner o minijuego del incidente) salta una ráfaga corta solo con los fotogramas de interferencia, en modo aditivo y con separación de color rojo/cian. Con *Reducir animaciones* se sustituye por un destello rojo suave, y con los sobresaltos desactivados la cara no aparece.
- Incidentes con fondo rojo animado, interferencia de señal, ventanas de error que aparecen de golpe, sacudidas, alarma, borde que late y temporizador de colores.

### Jugabilidad
- **Turno 4 “Ingeniería social”** con 4 correos nuevos (fatiga MFA, archivo compartido legítimo, premio con `.lnk`, encuesta legítima).
- **Racha** (+10 % por acierto seguido, máx. +50 %).
- **Bonificación por investigación completa** (+20 %).
- **Reputación de la red** (0-100 %).
- **Estrellas por turno** y estadísticas del turno (correos, aciertos, incidentes, créditos).
- **Evaluación final** con nota S-D.
- **11 logros** con ventana propia.
- **Escáner rápido**: nuevo minijuego arcade con 27 elementos educativos.
- **Guía del técnico** dentro del juego (5 pestañas).
- **Tienda ampliada**: 2 mejoras nuevas (Café doble, Póliza de contención) y 3 fondos nuevos.
- **2 plantillas nuevas** de encargos extra (bono falso, aviso de TI real).
- Minijuego de contraseña con casillas de progreso y sesiones visibles; minijuego de archivos con iconos y fichas.
- Objetivo siempre visible e insignias de pendientes.
- Opciones nuevas: reducir animaciones y pantalla completa (F11).

---

## 13. Estructura del proyecto (para desarrolladores)

| Archivo | Qué hace |
|---|---|
| `project.godot` | Configuración. Autoloads: **Estado** y **Sonido**. Escena principal: `control.tscn`. |
| `control.tscn` + `menu_principal.gd` + `opciones_menu.gd` | Menú principal (animaciones / lógica de botones). |
| `escritorio.tscn` + `escritorio.gd` | Escritorio: iconos, ventanas, barra de tareas, objetivo, intro de turno, incidentes y final. |
| `estado.gd` *(autoload)* | Datos de la partida, recompensas, racha, reputación, estadísticas, logros, nota final, guardado y ajustes. Aplica el tema global y F11. |
| `sonido.gd` *(autoload)* | Genera los sonidos y la música de terror al arrancar (la música en segundo plano) y conecta los sonidos a todos los botones. |
| `tema.gd` | Paleta de colores, fuentes y tema visual global. |
| `fx.gd` | Efectos reutilizables: aparecer, pulso, sacudir, teñir, destello, texto flotante, escritura, avisos, cambio de escena. |
| `contenido.gd` | Los 16 correos principales y los textos de cada turno. |
| `encargos.gd` | Generador de encargos extra (6 plantillas). |
| `logros.gd` | Lista de logros. |
| `ventana_base.gd` | Ventana base (arrastrar, foco, animaciones). Todas las ventanas heredan de ella. |
| `ventana_correo.gd`, `ventana_turno.gd`, `ventana_tienda.gd`, `ventana_opciones.gd`, `ventana_logros.gd`, `ventana_guia.gd`, `ventana_analizador.gd` | Cada aplicación del escritorio. |
| `incidente.gd`, `rec_adjunto.gd`, `rec_contrasena.gd` | Incidentes y sus minijuegos. |
| `pantalla_final.gd` | Evaluación final. |
| `glitch_frames.gd` + `recursos/glitch_frames.webp` | Interferencia de señal animada con los 16 fotogramas (se usa con `Fx.glitch()`). |
| `fondo_cyber.gd`, `fondo_escritorio.gd`, `icono_escritorio.gd`, `avatar.gd`, `notificaciones.gd`, `confeti.gd` | Componentes visuales. |
| `recursos/iconos/*.png` | Iconos del escritorio (Correo, Turno, Escáner, Tienda, Logros, Guía y Opciones) con fondo transparente y flecha de acceso directo. |

### Cómo añadir contenido
- **Un correo nuevo:** añade un diccionario a `CASOS` en `contenido.gd` con un `id` único que no vayas a cambiar. Si el turno es nuevo, añádelo también a `TURNOS` y sube `TURNO_MAXIMO` en `estado.gd`.
- **Un logro:** añádelo a `Logros.LISTA` y llama a `Estado.desbloquear("id")` donde corresponda.
- **Una mejora:** añádela a `MEJORAS` en `ventana_tienda.gd` y comprueba `Estado.mejoras.has("id")` donde deba tener efecto.
- **Un sonido:** añade una línea en `_generar_todos()` de `sonido.gd` y úsalo con `Sonido.tocar("nombre")`.

---

## 14. Pendiente / ideas futuras
- Navegador ficticio y explorador de archivos.
- Minijuegos de “programa sospechoso” y “archivos bloqueados”.
- Varios perfiles de jugador.
- Música de fondo.
- Más turnos (smishing por SMS, códigos QR, llamadas falsas).
