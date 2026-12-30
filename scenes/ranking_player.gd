extends Control

const Pantalla = preload("res://scripts/pantalla.gd")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ajustar_fondo()
	get_viewport().size_changed.connect(_ajustar_fondo)
	_ocultar_pausa()
	Global.cargar_ranking()
	_construir_ui()

func _ocultar_pausa() -> void:
	get_tree().paused = false
	var pausa = get_node_or_null("/root/Pausa")
	if pausa == null:
		var root := get_tree().root
		if root.has_node("Pausa"):
			pausa = root.get_node("Pausa")
	if pausa:
		if pausa.has_method("_cerrar_pausa"):
			pausa.call("_cerrar_pausa")
		if "canvas_layer" in pausa and pausa.canvas_layer:
			pausa.canvas_layer.visible = false
		if "boton_pausa_flotante" in pausa and pausa.boton_pausa_flotante:
			pausa.boton_pausa_flotante.visible = false

func _ajustar_fondo() -> void:
	var tam := get_viewport_rect().size
	if has_node("TechBackground"):
		Pantalla.ajustar_fondo($TechBackground, tam)

func _construir_ui() -> void:
	var tam := get_viewport_rect().size
	
	var titulo := Label.new()
	titulo.text = "RANKING PLAYER"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 56)
	titulo.add_theme_color_override("font_color", Color.WHITE)
	titulo.add_theme_color_override("font_outline_color", Color(0,0.78,1.0))
	titulo.add_theme_constant_override("outline_size", 6)
	titulo.position = Vector2((tam.x - 700)/2.0, tam.y * 0.12)
	titulo.custom_minimum_size = Vector2(700, 80)
	add_child(titulo)
	
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.02,0.07,0.13,0.97)
	estilo.border_color = Color(0,0.78,1.0)
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(12)
	estilo.shadow_color = Color(0,0.78,1.0,0.4)
	estilo.shadow_size = 16
	panel.add_theme_stylebox_override("panel", estilo)
	add_child(panel)
	panel.position = Vector2((tam.x - 640)/2.0, (tam.y - 320)/2.0 + 70)
	
	var marco := PanelContainer.new()
	var est_int := StyleBoxFlat.new()
	est_int.bg_color = Color(0.03,0.1,0.18,1.0)
	est_int.border_color = Color(0,0.45,0.65,0.9)
	est_int.set_border_width_all(1)
	est_int.set_corner_radius_all(10)
	est_int.set_content_margin_all(20)
	marco.add_theme_stylebox_override("panel", est_int)
	panel.add_child(marco)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	marco.add_child(vbox)
	
	var sub := Label.new()
	sub.text = "TOP 5 - TOTAL SCORE (3 LEVELS)"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.7,0.9,1.0))
	vbox.add_child(sub)
	
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(580, 2)
	sep.color = Color(0,0.55,0.75,0.8)
	sep.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(sep)
	
	var lista = Global.ranking_lista
	var mostrados := 0
	var count = min(lista.size(), 5)
	for i in range(count):
		mostrados += 1
		var entry = lista[i]
		var nombre = str(entry.get("nombre", ""))
		var pts_val = int(round(float(entry.get("total", 0))))
		var fila := HBoxContainer.new()
		fila.custom_minimum_size = Vector2(580, 40)
		fila.add_theme_constant_override("separation", 16)
		
		var pos_lbl := Label.new()
		if i == 0:
			pos_lbl.text = "🥇 1"
			pos_lbl.add_theme_color_override("font_color", Color(1.0,0.84,0.0))
		elif i == 1:
			pos_lbl.text = "🥈 2"
			pos_lbl.add_theme_color_override("font_color", Color(0.75,0.75,0.75))
		elif i == 2:
			pos_lbl.text = "🥉 3"
			pos_lbl.add_theme_color_override("font_color", Color(0.8,0.5,0.2))
		else:
			pos_lbl.text = str(i+1) + "."
			pos_lbl.add_theme_color_override("font_color", Color.WHITE)
		pos_lbl.custom_minimum_size = Vector2(90, 0)
		pos_lbl.add_theme_font_size_override("font_size", 24)
		fila.add_child(pos_lbl)
		
		var nom_lbl := Label.new()
		nom_lbl.text = nombre
		nom_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom_lbl.add_theme_font_size_override("font_size", 24)
		nom_lbl.add_theme_color_override("font_color", Color.WHITE)
		fila.add_child(nom_lbl)
		
		var pts_lbl := Label.new()
		pts_lbl.text = str(pts_val)
		pts_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pts_lbl.custom_minimum_size = Vector2(120, 0)
		pts_lbl.add_theme_font_size_override("font_size", 26)
		if i == 0 or i == 1 or i == 2:
			pts_lbl.add_theme_color_override("font_color", Color(0,0.9,1.0))
		else:
			pts_lbl.add_theme_color_override("font_color", Color(0.8,0.9,1.0))
		fila.add_child(pts_lbl)
		
		if i == 0 or i == 1 or i == 2:
			var star := Label.new()
			star.text = "⭐"
			star.add_theme_font_size_override("font_size", 22)
			fila.add_child(star)
		
		vbox.add_child(fila)
	
	if mostrados == 0:
		var vacio := Label.new()
		vacio.text = "No records yet"
		vacio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vacio.add_theme_font_size_override("font_size", 22)
		vacio.add_theme_color_override("font_color", Color(0.7,0.8,0.9))
		vbox.add_child(vacio)
	
	var btn_volver := Button.new()
	btn_volver.text = "BACK"
	btn_volver.custom_minimum_size = Vector2(200, 50)
	btn_volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_volver.add_theme_font_size_override("font_size", 24)
	var estb := StyleBoxFlat.new()
	estb.bg_color = Color(0.02,0.08,0.14,0.9)
	estb.border_color = Color(0,0.78,1.0)
	estb.set_border_width_all(2)
	estb.set_corner_radius_all(8)
	btn_volver.add_theme_stylebox_override("normal", estb)
	btn_volver.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/seleccion.tscn"))
	vbox.add_child(btn_volver)
