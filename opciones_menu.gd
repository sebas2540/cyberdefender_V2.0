extends VBoxContainer
## Botones del menú principal. Este script está en OpcionesMenu (VBoxContainer),
## por eso $NuevaPartida, $Salir... son hijos directos de este nodo.

const ESCENA_ESCRITORIO := "res://escritorio.tscn"

var _confirmar: ConfirmationDialog
var _ventana_opciones: VentanaOpciones
var _saliendo := false


func _ready() -> void:
	$NuevaPartida.pressed.connect(_nueva_partida)
	$CargarPantalla.pressed.connect(_cargar_respaldo)
	$Continuar.pressed.connect(_continuar)
	$Opciones.pressed.connect(_abrir_opciones)
	$Salir.pressed.connect(_salir)

	# Aviso antes de sobrescribir un perfil existente.
	_confirmar = ConfirmationDialog.new()
	_confirmar.title = "Nueva partida"
	_confirmar.dialog_text = "Ya existe una partida guardada.\nSi empiezas una nueva, se reemplazará (se conserva una copia de respaldo).\n¿Continuar?"
	_confirmar.ok_button_text = "Sí, empezar de nuevo"
	_confirmar.cancel_button_text = "Cancelar"
	_confirmar.confirmed.connect(_empezar_nueva)
	add_child(_confirmar)

	_actualizar_botones()


func _actualizar_botones() -> void:
	# Continuar solo se habilita si existe un guardado válido.
	$Continuar.disabled = not Estado.existe_guardado_valido()
	$CargarPantalla.disabled = not _hay_respaldo()
	if not $Continuar.disabled:
		$Continuar.grab_focus.call_deferred()
	else:
		$NuevaPartida.grab_focus.call_deferred()


func _hay_respaldo() -> bool:
	return FileAccess.file_exists(Estado.RUTA_RESPALDO) and _respaldo_valido()


func _respaldo_valido() -> bool:
	var d = JSON.parse_string(FileAccess.get_file_as_string(Estado.RUTA_RESPALDO))
	return typeof(d) == TYPE_DICTIONARY and int(d.get("version", 0)) == Estado.VERSION_GUARDADO


func _ir_al_escritorio() -> void:
	if _saliendo:
		return
	_saliendo = true
	Sonido.tocar("abrir")
	Fx.cambiar_escena(get_tree(), ESCENA_ESCRITORIO)


func _nueva_partida() -> void:
	if Estado.existe_guardado_valido():
		_confirmar.popup_centered()
	else:
		_empezar_nueva()


func _empezar_nueva() -> void:
	Estado.nueva_partida()
	_ir_al_escritorio()


func _continuar() -> void:
	if Estado.continuar():
		_ir_al_escritorio()


func _cargar_respaldo() -> void:
	# Restaura la copia de respaldo como guardado principal y entra.
	if not _hay_respaldo():
		return
	DirAccess.copy_absolute(Estado.RUTA_RESPALDO, Estado.RUTA)
	if Estado.continuar():
		_ir_al_escritorio()


func _abrir_opciones() -> void:
	if _ventana_opciones == null:
		_ventana_opciones = VentanaOpciones.new()
		_ventana_opciones.configurar("Opciones", Vector2(520, 420), "⚙")
		get_tree().current_scene.add_child(_ventana_opciones)
		var pantalla := get_viewport().get_visible_rect().size
		_ventana_opciones.position = (pantalla - Vector2(520, 420)) / 2.0
	if _ventana_opciones.abierta:
		_ventana_opciones.enfocar()
	else:
		_ventana_opciones.abrir()


func _salir() -> void:
	get_tree().quit()
