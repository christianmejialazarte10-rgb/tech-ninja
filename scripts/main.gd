extends Node2D

signal partida_terminada(jugador: int, puntos: int)

const Pantalla = preload("res://scripts/pantalla.gd")
var escena_fruta = preload("res://scenes/fruit.tscn")

@onready var spawneador = $Spawneador
@onready var timer_lanzamiento = $TimerLanzamiento
@onready var timer_juego = $TimerJuego
@onready var texto_puntos = $CanvasLayer/TextoPuntos
@onready var texto_tiempo = $CanvasLayer/TextoTiempo

# Los asigna versus.gd / control.gd antes de añadir la escena
var jugador_id: int = 1
var es_ia: bool = false

var puntos: int = 0
var puntos_j2: int = 0
var texto_puntos_j2: Label = null
var es_versus_compartido: bool = false
var juego_terminado: bool = false
var separador: Line2D = null

func _ready() -> void:
	timer_lanzamiento.timeout.connect(_on_timer_lanzamiento_timeout)
	timer_juego.timeout.connect(_on_timer_juego_timeout)
	# Nivel 3 compartido: dos jugadores en la misma escena.
	# Las antiguas partidas con SubViewports conservan un jugador por escena.
	es_versus_compartido = (Global.modo == "versus" or Global.modo == "2") and not (get_viewport() is SubViewport)
	$fondo.visible = Global.modo == "versus" or Global.modo == "2"
	$fondosolo.visible = not $fondo.visible
	_crear_cursor(jugador_id)
	if es_versus_compartido:
		_crear_cursor(2)
		_crear_separador()
		texto_puntos_j2 = Label.new()
		texto_puntos_j2.add_theme_font_size_override("font_size", 28)
		texto_puntos_j2.position = Vector2(get_viewport_rect().size.x - 220, 20)
		$CanvasLayer.add_child(texto_puntos_j2)
		_agregar_boton_retorno_versus()

	# --- Marcador de Puntos ---
	texto_puntos.visible = true
	texto_puntos.position = Vector2(20, 20)
	texto_puntos.add_theme_font_size_override("font_size", 28)
	texto_puntos.text = Global.nombres[jugador_id] + ": 0"
	if texto_puntos_j2:
		texto_puntos_j2.text = Global.nombres[2] + ": 0"
	
	# --- Marcador de Tiempo ---
	texto_tiempo.visible = true
	texto_tiempo.position = Vector2(180, 20)
	texto_tiempo.add_theme_font_size_override("font_size", 28)

	# --- DETERMINAR EL TIEMPO INICIAL ANTES DE ARRANCAR EL TIMER ---
	var tiempo_inicial = 30
	if "partida_cargada_path" in Global and Global.partida_cargada_path != "":
		if FileAccess.file_exists(Global.partida_cargada_path):
			var archivo = FileAccess.open(Global.partida_cargada_path, FileAccess.READ)
			if archivo:
				var datos = JSON.parse_string(archivo.get_line())
				archivo.close()
				if datos is Dictionary and datos.has("tiempo_guardado"):
					var tiempo_guardado = datos["tiempo_guardado"]
					if tiempo_guardado > 0:
						tiempo_inicial = tiempo_guardado
						print("⏱️ Tiempo restaurado correctamente en el nivel: ", tiempo_inicial)
		Global.partida_cargada_path = "" # Limpiamos la variable global

	timer_juego.wait_time = max(1.0, tiempo_inicial)
	timer_juego.one_shot = true

	_ajustar_pantalla()
	get_viewport().size_changed.connect(_ajustar_pantalla)
	# Iniciar temporizadores
	timer_lanzamiento.start(0.6)
	timer_juego.start()

func _ajustar_pantalla() -> void:
	var tam := get_viewport_rect().size
	Pantalla.ajustar_fondo($fondo, tam)
	Pantalla.ajustar_fondo($fondosolo, tam)
	spawneador.position = Vector2(tam.x * 0.5, tam.y - 20.0)
	if texto_puntos_j2:
		texto_puntos_j2.position = Vector2(tam.x - 245.0, 20.0)
	if not juego_terminado:
		texto_tiempo.position = Vector2(tam.x * 0.5 - 60.0, 20.0)
	Pantalla.actualizar_separador(separador, tam)

func _process(_delta: float) -> void:
	if not juego_terminado:
		texto_tiempo.text = "Time: " + str(int(timer_juego.time_left))

func _on_timer_lanzamiento_timeout() -> void:
	if juego_terminado:
		return

	var ancho = get_viewport_rect().size.x
	var nueva_fruta = escena_fruta.instantiate()
	if es_versus_compartido:
		var lado = randi() % 2
		nueva_fruta.get_node("RigidBody2D").jugador_destino = lado + 1
		if lado == 0:
			nueva_fruta.position = Vector2(randf_range(ancho * 0.05, ancho * 0.45), spawneador.position.y)
		else:
			nueva_fruta.position = Vector2(randf_range(ancho * 0.55, ancho * 0.95), spawneador.position.y)
		# Balance: ~20 buenas / ~7 malas por jugador (aprox)
		var fruta_rb = nueva_fruta.get_node_or_null("RigidBody2D")
		if fruta_rb and fruta_rb.has_method("establecer_tipo_equilibrado"):
			fruta_rb.establecer_tipo_equilibrado(lado + 1)
		elif fruta_rb:
			var roll = randf()
			if roll < 0.74:
				if "es_mala" in fruta_rb: fruta_rb.es_mala = false
			else:
				if "es_mala" in fruta_rb: fruta_rb.es_mala = true
	else:
		nueva_fruta.position = Vector2(randf_range(ancho * 0.1, ancho * 0.9), spawneador.position.y)
	add_child(nueva_fruta)

func sumar_punto(jugador: int = 0) -> void:
	if juego_terminado:
		return
	if es_versus_compartido and jugador == 2:
		puntos_j2 += 1
		texto_puntos_j2.text = Global.nombres[2] + ": " + str(puntos_j2)
	else:
		puntos += 1
		texto_puntos.text = Global.nombres[jugador_id] + ": " + str(puntos)

func restar_punto(jugador: int = 0) -> void:
	if juego_terminado:
		return
	if es_versus_compartido and jugador == 2:
		puntos_j2 = max(0, puntos_j2 - 1)
		texto_puntos_j2.text = Global.nombres[2] + ": " + str(puntos_j2)
	else:
		puntos = max(0, puntos - 1)
		texto_puntos.text = Global.nombres[jugador_id] + ": " + str(puntos)

func _on_timer_juego_timeout() -> void:
	juego_terminado = true
	timer_lanzamiento.stop()
	
	texto_puntos.visible = false
	if texto_puntos_j2:
		texto_puntos_j2.visible = false
	
	texto_tiempo.add_theme_font_size_override("font_size", 46)
	if es_versus_compartido:
		var ganador = Global.nombres[1] if puntos > puntos_j2 else Global.nombres[2]
		texto_tiempo.text = "¡DRAW!" if puntos == puntos_j2 else "¡WIN " + ganador + "!"
		texto_tiempo.text += "\n" + str(puntos) + " - " + str(puntos_j2)
		partida_terminada.emit(jugador_id, puntos)
		texto_tiempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto_tiempo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		texto_tiempo.size = Vector2(640, 200)
		var tamv2 := get_viewport_rect().size
		texto_tiempo.position = Vector2((tamv2.x - 640.0) / 2.0, (tamv2.y - 200.0) / 2.0)
	else:
		var pts3 = int(puntos)
		texto_tiempo.text = "¡NIVEL 3 SUPERADO!\nPoints: " + str(pts3)
		if (Global.modo == "solo" or Global.modo == "1"):
			Global.registrar_puntaje_nivel(3, pts3)
		partida_terminada.emit(jugador_id, pts3)
		texto_tiempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto_tiempo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		texto_tiempo.size = Vector2(640, 200)
		var tamv3 := get_viewport_rect().size
		texto_tiempo.position = Vector2((tamv3.x - 640.0) / 2.0, (tamv3.y - 200.0) / 2.0)
		await get_tree().create_timer(2.5).timeout
		get_tree().change_scene_to_file("res://scenes/select_level.tscn")
		return

func _crear_separador() -> void:
	var tam = get_viewport_rect().size
	separador = Line2D.new()
	separador.width = 4.0
	separador.default_color = Color(0.2, 0.9, 1.0, 0.75)
	separador.add_point(Vector2(tam.x * 0.5, 0))
	separador.add_point(Vector2(tam.x * 0.5, tam.y))
	add_child(separador)

func _crear_cursor(id_jugador: int) -> void:
	var c = Area2D.new()
	c.set_script(preload("res://scripts/cursor.gd"))
	c.jugador = id_jugador
	c.modo = "webcam"
	c.restringir_zona = es_versus_compartido
	var tam = get_viewport_rect().size
	c.position = Vector2(tam.x * (0.25 if id_jugador == 1 else 0.75), tam.y * 0.5) if es_versus_compartido else tam / 2.0
	var col = CollisionShape2D.new()
	var forma = CircleShape2D.new()
	forma.radius = 25
	col.shape = forma
	c.add_child(col)
	add_child(c)

var _btn_retorno_vs: Button

func _agregar_boton_retorno_versus() -> void:
	if not es_versus_compartido:
		return
	if _btn_retorno_vs and is_instance_valid(_btn_retorno_vs):
		return
	_btn_retorno_vs = Button.new()
	_btn_retorno_vs.text = "←"
	_btn_retorno_vs.custom_minimum_size = Vector2(64, 64)
	var estb := StyleBoxFlat.new()
	estb.bg_color = Color(0.02,0.08,0.14,0.95)
	estb.border_color = Color(0,0.78,1.0)
	estb.set_border_width_all(2)
	estb.set_corner_radius_all(12)
	_btn_retorno_vs.add_theme_stylebox_override("normal", estb)
	_btn_retorno_vs.add_theme_stylebox_override("hover", estb)
	_btn_retorno_vs.add_theme_stylebox_override("pressed", estb)
	_btn_retorno_vs.add_theme_font_size_override("font_size", 38)
	$CanvasLayer.add_child(_btn_retorno_vs)
	var tam := get_viewport_rect().size
	_btn_retorno_vs.position = Vector2(tam.x - 88, 16)
	_btn_retorno_vs.pressed.connect(_confirmar_retorno_menu_vs)
	get_viewport().size_changed.connect(_reposicionar_retorno_vs)

func _reposicionar_retorno_vs() -> void:
	if _btn_retorno_vs and is_instance_valid(_btn_retorno_vs):
		var tam := get_viewport_rect().size
		_btn_retorno_vs.position = Vector2(tam.x - 88, 16)

func _confirmar_retorno_menu_vs() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 120
	add_child(canvas)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0,0,0,0.7)
	canvas.add_child(bg)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(460, 150)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.02,0.07,0.13,0.98)
	estilo.border_color = Color(0,0.78,1.0)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", estilo)
	canvas.add_child(panel)
	panel.position = Vector2((get_viewport_rect().size.x - 460)/2.0, (get_viewport_rect().size.y - 150)/2.0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	var lbl := Label.new()
	lbl.text = "Return to the menu, yes or no"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	v.add_child(lbl)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 18)
	v.add_child(h)
	var byes := Button.new()
	byes.text = "Yes"
	byes.custom_minimum_size = Vector2(140, 46)
	h.add_child(byes)
	var bno := Button.new()
	bno.text = "No"
	bno.custom_minimum_size = Vector2(140, 46)
	h.add_child(bno)
	byes.pressed.connect(func(): canvas.queue_free(); get_tree().change_scene_to_file("res://scenes/seleccion.tscn"))
	bno.pressed.connect(func(): canvas.queue_free())

# --- MÉTODOS PARA EL SISTEMA DE GUARDADO ---

func obtener_tiempo_restante() -> float:
	if timer_juego:
		return timer_juego.time_left
	return 0.0

func cargar_tiempo_guardado(tiempo_guardado: float) -> void:
	if timer_juego:
		timer_juego.wait_time = max(1.0, tiempo_guardado)
		timer_juego.start()
