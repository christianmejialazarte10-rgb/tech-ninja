extends RigidBody2D

var datos_frutas = [
	{
		"entera": preload("res://assets/battery.png"),
		"izq": preload("res://assets/battery left.png"),
		"der": preload("res://assets/battery right.png"),
		"es_basura": true,
		"escala": Vector2(0.4, 0.4)
	},
	{
		"entera": preload("res://assets/cable.png"),
		"izq": preload("res://assets/cable left.png"),
		"der": preload("res://assets/cable right.png"),
		"es_basura": true,
		"escala": Vector2(0.4, 0.4)
	},
	{
		"entera": preload("res://assets/command.png"),
		"izq": preload("res://assets/command left.png"),
		"der": preload("res://assets/command right.png"),
		"es_basura": false,
		"escala": Vector2(0.4, 0.4)
	},
	{
		"entera": preload("res://assets/laptop.png"),
		"izq": preload("res://assets/laptop left.png"),
		"der": preload("res://assets/laptop right.png"),
		"es_basura": false,
		"escala": Vector2(0.4, 0.4)
	},
	{
		"entera": preload("res://assets/mouse.png"),
		"izq": preload("res://assets/mouse left.png"),
		"der": preload("res://assets/mouse right.png"),
		"es_basura": false,
		"escala": Vector2(0.4, 0.4)
	},
	{
		"entera": preload("res://assets/phone.png"),
		"izq": preload("res://assets/phone left.png"),
		"der": preload("res://assets/phone right.png"),
		"es_basura": false,
		"escala": Vector2(0.4, 0.4)
	}
]

var fruta_actual: Dictionary
var escena_mitad = preload("res://scenes/fruit_half.tscn")

@export var fuerza_impulso: Vector2 = Vector2(150, -750)
## Sonido de corte: asignar un .ogg/.wav en el inspector del nodo
## "RigidBody2D" dentro de fruit.tscn (propiedad "Sfx Corte").
@export var sfx_corte: AudioStream

var frenado_aplicado: bool = false
var ya_cortada: bool = false
# 0 = sin limites (un jugador o partidas en SubViewport).
# 1 = zona izquierda; 2 = zona derecha de la pantalla compartida.
var jugador_destino: int = 0
const MARGEN_FRUTA: float = 40.0

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if jugador_destino == 0:
		return
	var ancho = get_viewport_rect().size.x
	var centro = ancho * 0.5
	var minimo = MARGEN_FRUTA if jugador_destino == 1 else centro + MARGEN_FRUTA
	var maximo = centro - MARGEN_FRUTA if jugador_destino == 1 else ancho - MARGEN_FRUTA
	var tr = state.transform
	var nueva_x = clampf(tr.origin.x, minimo, maximo)
	if nueva_x != tr.origin.x:
		tr.origin.x = nueva_x
		state.transform = tr
		var vel = state.linear_velocity
		vel.x = 0.0
		state.linear_velocity = vel


func _ready() -> void:
	add_to_group("frutas")
	collision_mask = 0

	var lista_disponible = []
	var escena_actual = get_tree().current_scene
	
	var ruta = ""
	var nombre_nodo = ""
	if escena_actual:
		ruta = escena_actual.scene_file_path.to_lower()
		nombre_nodo = escena_actual.name.to_lower()

	# Lógica de filtrado adaptada a "level1" / "nivel_1"
	if "level1" in ruta or "nivel_1" in ruta or "nivel1" in ruta or "level1" in nombre_nodo or "nivel_1" in nombre_nodo:
		# NIVEL 1: Sin basura (ni baterías ni cables)
		for f in datos_frutas:
			if not f.get("es_basura", false):
				lista_disponible.append(f)
				
	elif "level2" in ruta or "nivel_2" in ruta or "nivel2" in ruta or "level2" in nombre_nodo or "nivel_2" in nombre_nodo:
		# NIVEL 2: Baterías permitidas, se filtran los cables
		for f in datos_frutas:
			var es_cable = "cable" in f["entera"].resource_path.to_lower()
			if not es_cable:
				lista_disponible.append(f)
	else:
		# NIVEL 3 / MAIN: Modo completo con toda la basura
		lista_disponible = datos_frutas

	fruta_actual = lista_disponible.pick_random()

	$Sprite2D.texture = fruta_actual["entera"]

	var esc = fruta_actual.get("escala", Vector2(1, 1))
	$Sprite2D.scale = esc
	$CollisionShape2D.scale = esc

	apply_central_impulse(
		Vector2(randf_range(-100, 100), fuerza_impulso.y)
	)

func _physics_process(_delta: float) -> void:
	if not frenado_aplicado and linear_velocity.y >= -50 and linear_velocity.y <= 50:
		frenado_aplicado = true
		gravity_scale = 0.2
		await get_tree().create_timer(0.5).timeout
		gravity_scale = 1.0

	if position.y > 800:
		queue_free()

func cortar(jugador: int) -> void:
	if ya_cortada:
		return
	# No cortar ni sumar/restar puntos del lado contrario.
	if jugador_destino != 0 and jugador_destino != jugador:
		return

	ya_cortada = true

	# --- SONIDO DE CORTE (solo al contacto real puntero/objeto) ---
	_reproducir_sfx_corte()
	# ---------------------------------------------------------------

	var nodo_actual = get_parent()

	while nodo_actual != null and not nodo_actual.has_method("sumar_punto"):
		nodo_actual = nodo_actual.get_parent()

	if nodo_actual != null:
		if fruta_actual.get("es_basura", false):
			if nodo_actual.has_method("restar_punto"):
				nodo_actual.restar_punto(jugador)
		else:
			nodo_actual.sumar_punto(jugador)

	# --- SOLO LAS CHISPITAS ELÉCTRICAS AL CORTAR ---
	_crear_chispas_circuito(global_position, jugador, fruta_actual.get("es_basura", false))
	# -----------------------------------------------

	var esc = fruta_actual.get("escala", Vector2(1, 1))

	crear_mitad(
		fruta_actual["izq"],
		Vector2(-150, -200),
		-15,
		esc
	)

	crear_mitad(
		fruta_actual["der"],
		Vector2(150, -200),
		15,
		esc
	)

	queue_free()

# --- AUDIO: volumen del corte y ducking de la música ---
const VOL_SFX_CORTE: float = 6.0          # +6 dB: corte fuerte y claro
const VOL_MUSICA_DUCK: float = -13.0      # música atenuada mientras suena el corte
const TIEMPO_DUCK: float = 0.08           # bajada casi instantánea
const TIEMPO_RECUPERACION: float = 0.35   # subida fluida al terminar el corte

func _reproducir_sfx_corte() -> void:
	if sfx_corte == null:
		return

	var contenedor = get_tree().current_scene
	if contenedor == null:
		return

	var sfx = AudioStreamPlayer2D.new()
	sfx.stream = sfx_corte
	sfx.volume_db = VOL_SFX_CORTE
	sfx.global_position = global_position
	sfx.pitch_scale = randf_range(0.95, 1.08)
	sfx.finished.connect(sfx.queue_free)

	# Ducking: atenúa la música mientras suena este corte
	_duckear_musica(sfx, contenedor)

	contenedor.add_child(sfx)
	sfx.play()

func _duckear_musica(sfx: AudioStreamPlayer2D, contenedor: Node) -> void:
	var musica := _buscar_musica()
	if musica == null:
		return

	# Guardar el volumen normal una sola vez (por si ya hubo duckings previos)
	if not musica.has_meta("vol_normal_duck"):
		musica.set_meta("vol_normal_duck", musica.volume_db)
	var vol_normal: float = musica.get_meta("vol_normal_duck")

	# Cancelar el tween activo si hay un corte anterior en curso
	if musica.has_meta("duck_tween"):
		var tween_previo: Variant = musica.get_meta("duck_tween")
		if tween_previo is Tween and tween_previo.is_valid():
			tween_previo.kill()

	var bajada := musica.create_tween()
	bajada.tween_property(musica, "volume_db", VOL_MUSICA_DUCK, TIEMPO_DUCK)
	musica.set_meta("duck_tween", bajada)

	# Restaurar el volumen cuando termine el corte (si no hay otro sonando)
	sfx.finished.connect(func() -> void:
		var hay_otro := false
		for c in contenedor.get_children():
			if c is AudioStreamPlayer2D and c.playing:
				hay_otro = true
				break
		if hay_otro:
			return
		if musica.has_meta("duck_tween"):
			var activo: Variant = musica.get_meta("duck_tween")
			if activo is Tween and activo.is_valid():
				activo.kill()
		var subida := musica.create_tween()
		subida.tween_property(musica, "volume_db", vol_normal, TIEMPO_RECUPERACION)
		musica.set_meta("duck_tween", subida)
	, CONNECT_ONE_SHOT)

func _buscar_musica() -> AudioStreamPlayer:
	# Busca el nodo MusicaFondo subiendo por los padres de la fruta
	# (funciona tanto en niveles sueltos como en SubViewports de versus)
	var nodo: Node = get_parent()
	while nodo != null:
		if nodo.has_node("MusicaFondo"):
			var m: Node = nodo.get_node("MusicaFondo")
			if m is AudioStreamPlayer:
				return m
		nodo = nodo.get_parent()
	return null

func crear_mitad(
	textura: Texture2D,
	impulso: Vector2,
	offset_x: float,
	esc: Vector2
) -> void:
	var mitad = escena_mitad.instantiate()
	mitad.jugador_destino = jugador_destino

	mitad.position = position + Vector2(offset_x, 0)

	var sprite_mitad = mitad.get_node("Sprite2D")
	sprite_mitad.texture = textura
	sprite_mitad.scale = esc

	get_parent().add_child(mitad)
	mitad.apply_central_impulse(impulso)

# --- FUNCIÓN DE CHISPAS ELÉCTRICAS ---
func _crear_chispas_circuito(pos: Vector2, id_jugador: int, es_basura: bool) -> void:
	var particulas = CPUParticles2D.new()
	particulas.global_position = pos
	particulas.emitting = true
	particulas.one_shot = true
	particulas.explosiveness = 0.95
	particulas.amount = 18
	particulas.lifetime = 0.4
	particulas.spread = 180.0
	particulas.gravity = Vector2(0, 350)
	particulas.initial_velocity_min = 140.0
	particulas.initial_velocity_max = 260.0
	particulas.scale_amount_min = 3.0
	particulas.scale_amount_max = 7.0
	
	particulas.color = Color(1.0, 0.4, 0.2) if es_basura else (Color(0.2, 1.0, 0.5) if id_jugador == 1 else Color(0.1, 0.7, 1.0))
	
	if get_tree().current_scene:
		get_tree().current_scene.add_child(particulas)
	
	await get_tree().create_timer(0.45).timeout
	particulas.queue_free()
