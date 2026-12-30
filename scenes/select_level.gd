extends Control

const Pantalla = preload("res://scripts/pantalla.gd")

@onready var btn_1: Button = $HBoxContainer/Button
@onready var btn_2: Button = $HBoxContainer/Button2
@onready var btn_3: Button = $HBoxContainer/Button3
@onready var btn_extra: Button = $HBoxContainer/Button4

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ajustar_pantalla()
	get_viewport().size_changed.connect(_ajustar_pantalla)
	Global.nivel_desbloqueado = 3
	Global.max_nivel_solo = 3
	Global.max_nivel_versus = 3
	Global.cargar_ranking()
	_actualizar_botones()
	_crear_boton_finish()
	_verificar_npc_completar()

func _actualizar_botones() -> void:
	btn_1.disabled = false
	var t1 = "1"
	if (Global.modo == "solo" or Global.modo == "1") and Global.niveles_completados_uno.has(1):
		t1 = "1 ✅"
	btn_1.text = t1
	btn_1.remove_theme_color_override("font_color")

	btn_2.disabled = false
	var t2 = "2"
	if (Global.modo == "solo" or Global.modo == "1") and Global.niveles_completados_uno.has(2):
		t2 = "2 ✅"
	btn_2.text = t2
	btn_2.remove_theme_color_override("font_color")

	btn_3.disabled = false
	var t3 = "3"
	if (Global.modo == "solo" or Global.modo == "1") and Global.niveles_completados_uno.has(3):
		t3 = "3 ✅"
	btn_3.text = t3
	btn_3.remove_theme_color_override("font_color")

	var btn4 = get_node_or_null("HBoxContainer/Button4")
	if btn4 and is_instance_valid(btn4):
		btn4.visible = false
		btn4.disabled = true
		btn4.queue_free()

	# Conectamos las señales de los botones
	if btn_1 and not btn_1.pressed.is_connected(_on_nivel_seleccionado.bind(1)):
		btn_1.pressed.connect(_on_nivel_seleccionado.bind(1))
	if btn_2 and not btn_2.pressed.is_connected(_on_nivel_seleccionado.bind(2)):
		btn_2.pressed.connect(_on_nivel_seleccionado.bind(2))
	if btn_3 and not btn_3.pressed.is_connected(_on_nivel_seleccionado.bind(3)):
		btn_3.pressed.connect(_on_nivel_seleccionado.bind(3))

func _ajustar_pantalla() -> void:
	var tam := get_viewport_rect().size
	Pantalla.ajustar_fondo($TechBackground, tam)
	var titulo: Label = $Label
	titulo.position = Vector2((tam.x - titulo.size.x) * 0.5, tam.y * 0.16)
	var botones: HBoxContainer = $HBoxContainer
	botones.custom_minimum_size = Vector2(0, 0)
	botones.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	botones.position = Vector2((tam.x - botones.size.x) * 0.5, tam.y * 0.42)
	if _btn_finish and is_instance_valid(_btn_finish):
		_btn_finish.position = Vector2((tam.x - 220)/2.0, botones.position.y + botones.size.y + 48)

func _crear_boton_finish() -> void:
	if not (Global.modo == "solo" or Global.modo == "1"):
		return
	if _btn_finish:
		_btn_finish.queue_free()
	_btn_finish = Button.new()
	_btn_finish.text = "Finish Game"
	_btn_finish.custom_minimum_size = Vector2(220, 48)
	var estb := StyleBoxFlat.new()
	estb.bg_color = Color(0.02,0.08,0.14,0.95)
	estb.border_color = Color(0,0.78,1.0)
	estb.set_border_width_all(2)
	estb.set_corner_radius_all(8)
	_btn_finish.add_theme_stylebox_override("normal", estb)
	_btn_finish.add_theme_font_size_override("font_size", 22)
	add_child(_btn_finish)
	var tam := get_viewport_rect().size
	var botones := $HBoxContainer
	_btn_finish.position = Vector2((tam.x - 220)/2.0, botones.position.y + botones.size.y + 40)
	_btn_finish.pressed.connect(_on_finish_game)

func _verificar_npc_completar() -> void:
	if not (Global.modo == "solo" or Global.modo == "1"):
		return
	var faltan := []
	if not Global.niveles_completados_uno.has(1): faltan.append(1)
	if not Global.niveles_completados_uno.has(2): faltan.append(2)
	if not Global.niveles_completados_uno.has(3): faltan.append(3)
	if faltan.is_empty():
		_guardar_automatico_ranking()
		return
	if Global.niveles_completados_uno.size() >= 1:
		_mostrar_npc("Complete level " + str(faltan[0]) + " to save to ranking")

func _guardar_automatico_ranking() -> void:
	if not (Global.modo == "solo" or Global.modo == "1"):
		return
	if Global._ya_guardado_ranking_auto:
		return
	Global._ya_guardado_ranking_auto = true
	var total := int(Global.puntajes_uno.get(1,0)) + int(Global.puntajes_uno.get(2,0)) + int(Global.puntajes_uno.get(3,0))
	var nom := Global.nombre_uno
	if nom.strip_edges() == "":
		nom = Global.nombres.get(1, "Jugador 1")
	Global.agregar_al_ranking(nom, total)
	_mostrar_npc("Saved to Ranking Player")
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/ranking_player.tscn")

func _mostrar_npc(texto: String) -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 99
	add_child(canvas)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0,0,0,0.55)
	canvas.add_child(bg)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(520, 110)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.02,0.07,0.13,0.98)
	estilo.border_color = Color(0,0.78,1.0)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", estilo)
	canvas.add_child(panel)
	panel.position = Vector2((get_viewport_rect().size.x - panel.custom_minimum_size.x)/2.0, get_viewport_rect().size.y * 0.72)
	var lbl := Label.new()
	lbl.text = texto
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(480, 0)
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	panel.add_child(lbl)
	await get_tree().create_timer(2.2).timeout
	canvas.queue_free()

func _on_finish_game() -> void:
	if not (Global.modo == "solo" or Global.modo == "1"):
		return
	if not (Global.niveles_completados_uno.has(1) and Global.niveles_completados_uno.has(2) and Global.niveles_completados_uno.has(3)):
		_mostrar_npc("Complete all 3 levels first")
		return
	var total := int(Global.puntajes_uno.get(1,0)) + int(Global.puntajes_uno.get(2,0)) + int(Global.puntajes_uno.get(3,0))
	var nom := Global.nombre_uno
	if nom.strip_edges() == "": nom = Global.nombres.get(1, "Jugador 1")
	Global.agregar_al_ranking(nom, total)
	_mostrar_npc("Saved to Ranking Player")
	await get_tree().create_timer(1.2).timeout
	get_tree().change_scene_to_file("res://scenes/ranking_player.tscn")

func _confirmar_rejugar(nivel: int) -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0,0,0,0.7)
	canvas.add_child(bg)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(420, 140)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.02,0.07,0.13,0.98)
	estilo.border_color = Color(0,0.78,1.0)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", estilo)
	canvas.add_child(panel)
	panel.position = Vector2((get_viewport_rect().size.x - 420)/2.0, (get_viewport_rect().size.y - 140)/2.0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)
	var lbl := Label.new()
	lbl.text = "Play Again?"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 32)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	v.add_child(lbl)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	var bsi := Button.new()
	bsi.text = "Yes"
	bsi.custom_minimum_size = Vector2(120, 40)
	h.add_child(bsi)
	var bno := Button.new()
	bno.text = "No"
	bno.custom_minimum_size = Vector2(120, 40)
	h.add_child(bno)
	bsi.pressed.connect(func():
		canvas.queue_free()
		Global.nivel_actual = nivel
		if nivel == 1: get_tree().change_scene_to_file("res://scenes/level1.tscn")
		elif nivel == 2: get_tree().change_scene_to_file("res://scenes/level2.tscn")
		elif nivel == 3: get_tree().change_scene_to_file("res://scenes/main.tscn")
	)
	bno.pressed.connect(func(): canvas.queue_free())

var _btn_finish: Button

func _on_nivel_seleccionado(nivel: int) -> void:
	if Global.desde_menu_elegir_nivel:
		Global.nivel_actual = nivel
		Global.nivel_elegido_desde_menu = nivel
		Global.desde_menu_elegir_nivel = false
		get_tree().change_scene_to_file("res://scenes/menu.tscn")
		return
	if (Global.modo == "solo" or Global.modo == "1") and Global.niveles_completados_uno.has(nivel):
		_confirmar_rejugar(nivel)
		return
	Global.nivel_actual = nivel
	
	if nivel == 1:
		get_tree().change_scene_to_file("res://scenes/level1.tscn")
	elif nivel == 2:
		get_tree().change_scene_to_file("res://scenes/level2.tscn")
	elif nivel == 3:
		get_tree().change_scene_to_file("res://scenes/main.tscn")
