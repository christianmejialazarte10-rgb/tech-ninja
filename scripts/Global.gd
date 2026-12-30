extends Node

var nombres := {1: "Jugador 1", 2: "Jugador 2"}
var modo: String = "solo"    # "solo" o "versus"

var nivel_actual: int = 1

# Definimos ambas por compatibilidad con los scripts de nivel:
var nivel_desbloqueado: int = 3
var max_nivel_solo: int = 3
var max_nivel_versus: int = 3

# Variable global para almacenar la ruta de la partida que se está cargando
var partida_cargada_path: String = ""

# --- RANKING PLAYER (solo modo 1 jugador) ---
const RANKING_PATH := "user://ranking_player.json"
var ranking_lista: Array = []

# Seguimiento para modo 1 jugador
var nombre_uno: String = ""
var puntajes_uno: Dictionary = {1: 0, 2: 0, 3: 0}
var niveles_completados_uno: Array = []
var _ya_guardado_ranking_auto: bool = false

# Para flujo desde menú Player 1 -> elegir nivel -> volver a menú
var desde_menu_elegir_nivel: bool = false
var nivel_elegido_desde_menu: int = 0

func _ready() -> void:
	# Limpiar ranking al iniciar el juego (según solicitud)
	ranking_lista.clear()
	guardar_ranking()
	cargar_ranking()
	reiniciar_seguimiento_uno()
	nivel_elegido_desde_menu = 0
	desde_menu_elegir_nivel = false

func cargar_ranking() -> void:
	ranking_lista.clear()
	if FileAccess.file_exists(RANKING_PATH):
		var f := FileAccess.open(RANKING_PATH, FileAccess.READ)
		if f:
			var txt := f.get_as_text()
			f.close()
			var data = JSON.parse_string(txt)
			if data is Array:
				ranking_lista = data
	ranking_lista.sort_custom(func(a,b): return a.get("total",0) > b.get("total",0))

func guardar_ranking() -> void:
	ranking_lista.sort_custom(func(a,b): return a.get("total",0) > b.get("total",0))
	var f := FileAccess.open(RANKING_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(ranking_lista))
		f.close()

func agregar_al_ranking(nombre: String, total: int) -> void:
	if nombre.strip_edges() == "":
		return
	ranking_lista.append({
		"nombre": nombre.strip_edges(),
		"total": int(round(float(total))),
		"fecha": Time.get_datetime_string_from_system()
	})
	guardar_ranking()
	cargar_ranking()
	# Reiniciar progreso de niveles para el siguiente jugador
	reiniciar_seguimiento_uno()
	_ya_guardado_ranking_auto = false

func registrar_puntaje_nivel(nivel: int, puntos: int) -> void:
	if modo != "solo" and modo != "1":
		return
	if not puntajes_uno.has(nivel):
		return
	puntajes_uno[nivel] = max(int(puntajes_uno.get(nivel, 0)), int(puntos))
	if nivel not in niveles_completados_uno:
		niveles_completados_uno.append(nivel)

func reiniciar_seguimiento_uno() -> void:
	puntajes_uno = {1:0,2:0,3:0}
	niveles_completados_uno = []
	nombre_uno = nombres.get(1, "")
	_ya_guardado_ranking_auto = false

# F11 permite salir de pantalla completa durante las pruebas.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var ventana := get_window()
		ventana.mode = Window.MODE_WINDOWED if ventana.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()
