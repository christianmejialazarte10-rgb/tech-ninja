extends Control

@onready var nombre_j1: LineEdit = %NombreJ1
@onready var nombre_j2: LineEdit = %NombreJ2
@onready var go_button: Button = $Button
@onready var title_label: Label = $Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$TechBackground.visible = false  # evita un segundo fondo fijo de 1152x648
	var fondo: TextureRect = $TextureRect
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_SCALE
	_ajustar_menu()
	get_viewport().size_changed.connect(_ajustar_menu)
	go_button.pivot_offset = go_button.size / 2
	go_button.scale = Vector2(1,1)
	go_button.modulate = Color(1,1,1,1)
	title_label.pivot_offset = title_label.size / 2
	animar_titulo()

	# Si el modo elegido en el menú anterior es de 1 solo jugador, ocultamos al Jugador 2
	if Global.modo == "solo" or Global.modo == "1":
		if nombre_j2:
			nombre_j2.visible = false
		_crear_boton_choose_level()
		_mostrar_nivel_seleccionado()
		_eliminar_boton_retorno_multijugador()
		_crear_boton_retorno_player1()
	else:
		_ocultar_boton_choose_level()
		_crear_boton_retorno_multijugador()
		_eliminar_boton_retorno_player1()

func _ajustar_menu() -> void:
	var tam := get_viewport_rect().size
	# Fondo, titulo y botones conservan proporciones en distintas pantallas.
	var escala := minf(tam.x / 1152.0, tam.y / 648.0)
	var ancho_campo := minf(490.0 * escala, tam.x * 0.42)
	var alto_campo := 63.0 * escala
	var espacio := 30.0 * escala
	nombre_j1.size = Vector2(ancho_campo, alto_campo)
	nombre_j2.size = Vector2(ancho_campo, alto_campo)
	if Global.modo == "solo" or Global.modo == "1":
		nombre_j1.position = Vector2((tam.x - ancho_campo) / 2.0, tam.y * 0.45)
		if has_node("GoButton") and get_node("GoButton").visible:
			var gb = get_node("GoButton")
			gb.size = Vector2(220.0, 59.0) * escala
			gb.position = Vector2((tam.x - gb.size.x) / 2.0, tam.y * 0.72)
			gb.pivot_offset = gb.size * 0.5
		else:
			go_button.size = Vector2(220.0, 59.0) * escala
			go_button.position = Vector2((tam.x - go_button.size.x) / 2.0, tam.y * 0.72)
			go_button.pivot_offset = go_button.size * 0.5
	else:
		nombre_j1.position = Vector2(tam.x * 0.5 - espacio * 0.5 - ancho_campo, tam.y * 0.45)
		nombre_j2.position = Vector2(tam.x * 0.5 + espacio * 0.5, tam.y * 0.45)
		go_button.size = Vector2(220.0, 59.0) * escala
		go_button.position = Vector2((tam.x - go_button.size.x) / 2.0, tam.y * 0.66)
		go_button.pivot_offset = go_button.size * 0.5
	title_label.size = Vector2(tam.x * 0.9, 104.0 * escala)
	title_label.position = Vector2(tam.x * 0.05, tam.y * 0.18)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reposicionar_botones_1p()

func animar_go() -> void:
	pass

func animar_titulo() -> void:
	var pos_original = title_label.position
	title_label.modulate.a = 0.0
	title_label.position = pos_original + Vector2(0, -20)

	var t = create_tween()
	t.set_parallel(true)
	t.tween_property(title_label, "modulate", Color(1, 1, 1, 1), 0.8)
	t.tween_property(title_label, "position", pos_original, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _on_button_pressed() -> void:
	var n1 = nombre_j1.text.strip_edges()
	var n2 = nombre_j2.text.strip_edges()

	if Global.modo == "solo" or Global.modo == "1":
		if n1 == "":
			_mostrar_alerta("Enter your name")
			return
		if Global.nivel_elegido_desde_menu < 1:
			_mostrar_alerta("Please select a level")
			return
		Global.nombres[1] = n1
		Global.nombre_uno = n1
		Global.reiniciar_seguimiento_uno()
		Global.nivel_actual = Global.nivel_elegido_desde_menu
		if Global.nivel_actual < 1:
			Global.nivel_actual = 1

		var intro = preload("res://scripts/intro_bienvenida.gd").new()
		add_child(intro)
		await intro.terminado
		if Global.nivel_actual == 1:
			get_tree().change_scene_to_file("res://scenes/level1.tscn")
		elif Global.nivel_actual == 2:
			get_tree().change_scene_to_file("res://scenes/level2.tscn")
		elif Global.nivel_actual == 3:
			get_tree().change_scene_to_file("res://scenes/main.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/level1.tscn")
		return

	if Global.modo == "versus" or Global.modo == "2":
		if n1 == "" or n2 == "":
			_mostrar_alerta("Enter your name")
			return
		Global.nombres[1] = n1
		Global.nombres[2] = n2
		Global.nivel_actual = 1
		var intro2 = preload("res://scripts/intro_bienvenida.gd").new()
		add_child(intro2)
		await intro2.terminado
		get_tree().change_scene_to_file("res://scenes/main.tscn")
		return

	Global.nombres[1] = n1 if n1 != "" else "Jugador 1"
	Global.nombres[2] = n2 if n2 != "" else "Jugador 2"
	Global.nivel_actual = 1
	var intro = preload("res://scripts/intro_bienvenida.gd").new()
	add_child(intro)
	await intro.terminado
	get_tree().change_scene_to_file("res://scenes/level1.tscn")

var _btn_choose_level: Button
var _lbl_nivel_sel: Label

func _crear_boton_choose_level() -> void:
	if _btn_choose_level and is_instance_valid(_btn_choose_level):
		_btn_choose_level.queue_free()
	_btn_choose_level = Button.new()
	_btn_choose_level.text = "Choose Level"
	_btn_choose_level.custom_minimum_size = Vector2(280, 56)
	var estb := StyleBoxFlat.new()
	estb.bg_color = Color(0.02,0.08,0.14,0.95)
	estb.border_color = Color(0,0.78,1.0)
	estb.set_border_width_all(2)
	estb.set_corner_radius_all(10)
	_btn_choose_level.add_theme_stylebox_override("normal", estb)
	_btn_choose_level.add_theme_stylebox_override("hover", estb)
	_btn_choose_level.add_theme_stylebox_override("pressed", estb)
	_btn_choose_level.add_theme_font_size_override("font_size", 26)
	add_child(_btn_choose_level)
	_posicionar_choose_level()
	_btn_choose_level.pressed.connect(_on_btn_choose_level_pressed)

func _ocultar_boton_choose_level() -> void:
	if _btn_choose_level and is_instance_valid(_btn_choose_level):
		_btn_choose_level.visible = false
	if _lbl_nivel_sel and is_instance_valid(_lbl_nivel_sel):
		_lbl_nivel_sel.visible = false

func _posicionar_choose_level() -> void:
	if not _btn_choose_level: return
	var tam := get_viewport_rect().size
	var escala := minf(tam.x / 1152.0, tam.y / 648.0)
	var ancho_campo := minf(490.0 * escala, tam.x * 0.42)
	var alto_campo := 63.0 * escala
	var pos_campo := Vector2((tam.x - ancho_campo) / 2.0, tam.y * 0.45)
	_btn_choose_level.size = Vector2(300.0 * escala, 58.0 * escala)
	_btn_choose_level.position = Vector2((tam.x - _btn_choose_level.size.x) / 2.0, pos_campo.y + alto_campo + 16.0 * escala)
	_btn_choose_level.pivot_offset = _btn_choose_level.size * 0.5
	if _lbl_nivel_sel and is_instance_valid(_lbl_nivel_sel):
		_lbl_nivel_sel.position = Vector2((tam.x - _lbl_nivel_sel.size.x) / 2.0, _btn_choose_level.position.y + _btn_choose_level.size.y + 8.0 * escala)

func _mostrar_nivel_seleccionado() -> void:
	if _lbl_nivel_sel and is_instance_valid(_lbl_nivel_sel):
		_lbl_nivel_sel.queue_free()
	_lbl_nivel_sel = Label.new()
	_lbl_nivel_sel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_nivel_sel.add_theme_font_size_override("font_size", 22)
	_lbl_nivel_sel.add_theme_color_override("font_color", Color(0,0.9,1.0))
	add_child(_lbl_nivel_sel)
	if Global.nivel_elegido_desde_menu >= 1:
		_lbl_nivel_sel.text = "Selected: Level " + str(Global.nivel_elegido_desde_menu)
	else:
		_lbl_nivel_sel.text = "No level selected"
	var tam := get_viewport_rect().size
	var escala := minf(tam.x / 1152.0, tam.y / 648.0)
	if _btn_choose_level:
		_lbl_nivel_sel.position = Vector2((tam.x - 200)/2.0, _btn_choose_level.position.y + _btn_choose_level.size.y + 8.0 * escala)
		_lbl_nivel_sel.custom_minimum_size = Vector2(200, 30)

func _on_btn_choose_level_pressed() -> void:
	Global.desde_menu_elegir_nivel = true
	Global.nivel_actual = 0
	get_tree().change_scene_to_file("res://scenes/select_level.tscn")

var _btn_retorno_mpj: Button
var _btn_retorno_p1: Button

func _crear_boton_retorno_multijugador() -> void:
	if _btn_retorno_mpj and is_instance_valid(_btn_retorno_mpj):
		return
	_btn_retorno_mpj = Button.new()
	_btn_retorno_mpj.text = "←"
	_btn_retorno_mpj.custom_minimum_size = Vector2(64, 64)
	var estb := StyleBoxFlat.new()
	estb.bg_color = Color(0.02,0.08,0.14,0.95)
	estb.border_color = Color(0,0.78,1.0)
	estb.set_border_width_all(2)
	estb.set_corner_radius_all(12)
	_btn_retorno_mpj.add_theme_stylebox_override("normal", estb)
	_btn_retorno_mpj.add_theme_stylebox_override("hover", estb)
	_btn_retorno_mpj.add_theme_stylebox_override("pressed", estb)
	_btn_retorno_mpj.add_theme_font_size_override("font_size", 38)
	add_child(_btn_retorno_mpj)
	var tam := get_viewport_rect().size
	_btn_retorno_mpj.position = Vector2(24, 24)
	_btn_retorno_mpj.pressed.connect(_confirmar_retorno_menu)

func _crear_boton_retorno_player1() -> void:
	if _btn_retorno_p1 and is_instance_valid(_btn_retorno_p1):
		return
	_btn_retorno_p1 = Button.new()
	_btn_retorno_p1.text = "←"
	_btn_retorno_p1.custom_minimum_size = Vector2(64, 64)
	var estb := StyleBoxFlat.new()
	estb.bg_color = Color(0.02,0.08,0.14,0.95)
	estb.border_color = Color(0,0.78,1.0)
	estb.set_border_width_all(2)
	estb.set_corner_radius_all(12)
	_btn_retorno_p1.add_theme_stylebox_override("normal", estb)
	_btn_retorno_p1.add_theme_stylebox_override("hover", estb)
	_btn_retorno_p1.add_theme_stylebox_override("pressed", estb)
	_btn_retorno_p1.add_theme_font_size_override("font_size", 38)
	add_child(_btn_retorno_p1)
	var tam := get_viewport_rect().size
	_btn_retorno_p1.position = Vector2(24, 24)
	_btn_retorno_p1.pressed.connect(_confirmar_retorno_menu)

func _eliminar_boton_retorno_multijugador() -> void:
	if _btn_retorno_mpj and is_instance_valid(_btn_retorno_mpj):
		_btn_retorno_mpj.queue_free()
		_btn_retorno_mpj = null

func _eliminar_boton_retorno_player1() -> void:
	if _btn_retorno_p1 and is_instance_valid(_btn_retorno_p1):
		_btn_retorno_p1.queue_free()
		_btn_retorno_p1 = null

func _confirmar_retorno_menu() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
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

func _reposicionar_botones_1p() -> void:
	if not (Global.modo == "solo" or Global.modo == "1"): return
	var tam := get_viewport_rect().size
	var escala := minf(tam.x / 1152.0, tam.y / 648.0)
	var ancho_campo := minf(490.0 * escala, tam.x * 0.42)
	var alto_campo := 63.0 * escala
	var pos_campo := Vector2((tam.x - ancho_campo) / 2.0, tam.y * 0.45)
	if _btn_choose_level and is_instance_valid(_btn_choose_level):
		_btn_choose_level.size = Vector2(300.0 * escala, 58.0 * escala)
		_btn_choose_level.position = Vector2((tam.x - _btn_choose_level.size.x) / 2.0, pos_campo.y + alto_campo + 26.0 * escala)
	if _lbl_nivel_sel and is_instance_valid(_lbl_nivel_sel):
		var panel_sel = get_node_or_null("__nivel_panel")
		if panel_sel == null:
			panel_sel = PanelContainer.new()
			panel_sel.name = "__nivel_panel"
			add_child(panel_sel)
		var estp := StyleBoxFlat.new()
		estp.bg_color = Color(0.02,0.08,0.14,0.98)
		estp.border_color = Color(0,0.78,1.0)
		estp.set_border_width_all(2)
		estp.set_corner_radius_all(10)
		panel_sel.add_theme_stylebox_override("panel", estp)
		panel_sel.custom_minimum_size = Vector2(360, 52)
		var hbox = panel_sel.get_node_or_null("HBox")
		if hbox == null:
			hbox = HBoxContainer.new()
			hbox.name = "HBox"
			hbox.alignment = BoxContainer.ALIGNMENT_CENTER
			hbox.add_theme_constant_override("separation", 8)
			panel_sel.add_child(hbox)
		if _lbl_nivel_sel.get_parent() != hbox:
			if _lbl_nivel_sel.get_parent():
				_lbl_nivel_sel.get_parent().remove_child(_lbl_nivel_sel)
			hbox.add_child(_lbl_nivel_sel)
		_lbl_nivel_sel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl_nivel_sel.add_theme_font_size_override("font_size", 24)
		panel_sel.position = Vector2((tam.x - 360)/2.0, (_btn_choose_level.position.y if _btn_choose_level else pos_campo.y) - 72.0 * escala)
	var gb = go_button
	gb.size = Vector2(220.0, 59.0) * escala
	gb.position = Vector2((tam.x - gb.size.x) / 2.0, tam.y * 0.76)
	gb.pivot_offset = gb.size * 0.5
	gb.scale = Vector2(1,1)
	gb.modulate = Color(1,1,1,1)
	if _btn_retorno_p1 and is_instance_valid(_btn_retorno_p1):
		_btn_retorno_p1.position = Vector2(28, 28)

func _mostrar_alerta(texto: String) -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0,0,0,0.7)
	canvas.add_child(bg)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(420, 120)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.05,0.08,0.14,0.98)
	estilo.border_color = Color(0,0.78,1.0)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", estilo)
	canvas.add_child(panel)
	panel.position = Vector2((get_viewport_rect().size.x - panel.custom_minimum_size.x)/2.0, (get_viewport_rect().size.y - panel.custom_minimum_size.y)/2.0)
	var lbl := Label.new()
	lbl.text = texto
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 32)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	panel.add_child(lbl)
	await get_tree().create_timer(1.8).timeout
	canvas.queue_free()
