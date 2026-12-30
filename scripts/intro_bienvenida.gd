extends CanvasLayer
class_name IntroBienvenida

signal terminado

const TIEMPO_INTRO: float = 7.0

func _ready() -> void:
	layer = 20

	# Fondo oscuro semitransparente sobre toda la pantalla
	var oscurecedor = ColorRect.new()
	oscurecedor.set_anchors_preset(Control.PRESET_FULL_RECT)
	oscurecedor.color = Color(0.0, 0.02, 0.05, 0.72)
	oscurecedor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(oscurecedor)

	# Panel de diálogo estilo cyberpunk, centrado en la ventana global
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.02, 0.07, 0.13, 0.97)
	estilo.border_color = Color(0.0, 0.85, 1.0)
	estilo.set_border_width_all(3)
	estilo.set_corner_radius_all(16)
	estilo.set_content_margin_all(10)
	# Resplandor neón exterior
	estilo.shadow_color = Color(0.0, 0.85, 1.0, 0.55)
	estilo.shadow_size = 20
	estilo.shadow_offset = Vector2.ZERO
	panel.add_theme_stylebox_override("panel", estilo)
	add_child(panel)

	# Borde interior (doble marco tecnológico)
	var marco_int = PanelContainer.new()
	var estilo_int = StyleBoxFlat.new()
	estilo_int.bg_color = Color(0.03, 0.1, 0.18, 1.0)
	estilo_int.border_color = Color(0.0, 0.45, 0.65, 0.9)
	estilo_int.set_border_width_all(1)
	estilo_int.set_corner_radius_all(12)
	estilo_int.set_content_margin_all(24)
	marco_int.add_theme_stylebox_override("panel", estilo_int)
	panel.add_child(marco_int)

	var caja = VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	marco_int.add_child(caja)

	# Barra superior neón
	var barra_sup = ColorRect.new()
	barra_sup.custom_minimum_size = Vector2(0, 3)
	barra_sup.color = Color(0.0, 0.85, 1.0, 0.85)
	barra_sup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(barra_sup)

	var titulo = Label.new()
	titulo.text = "NINJAS IN ACTION!"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 38)
	titulo.add_theme_color_override("font_color", Color(1, 1, 1))
	titulo.add_theme_color_override("font_outline_color", Color(0.0, 0.85, 1.0))
	titulo.add_theme_constant_override("outline_size", 6)
	caja.add_child(titulo)

	var separador = ColorRect.new()
	separador.custom_minimum_size = Vector2(360, 2)
	separador.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	separador.color = Color(0.0, 0.55, 0.75, 0.8)
	separador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(separador)

	var mensaje = Label.new()
	mensaje.text = "Move your hands in front of the camera and destroy every object."
	mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mensaje.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mensaje.add_theme_font_size_override("font_size", 22)
	mensaje.add_theme_color_override("font_color", Color(0.78, 0.92, 1.0))
	mensaje.custom_minimum_size = Vector2(480, 0)
	caja.add_child(mensaje)

	var lema = Label.new()
	lema.text = "Let the Ninja battle begin!"
	lema.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lema.add_theme_font_size_override("font_size", 26)
	lema.add_theme_color_override("font_color", Color(0.0, 0.9, 1.0))
	lema.add_theme_color_override("font_outline_color", Color(0.0, 0.35, 0.5))
	lema.add_theme_constant_override("outline_size", 4)
	caja.add_child(lema)

	# Barra inferior neón
	var barra_inf = ColorRect.new()
	barra_inf.custom_minimum_size = Vector2(0, 3)
	barra_inf.color = Color(0.0, 0.85, 1.0, 0.85)
	barra_inf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(barra_inf)

	get_tree().create_timer(TIEMPO_INTRO).timeout.connect(_terminar)

func _terminar() -> void:
	terminado.emit()
	queue_free()
