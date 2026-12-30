extends Node

# La webcam envia coordenadas por el puerto 4242.
# Godot envia el modo elegido a Python por el puerto 4243.
const PUERTO_CAMARA: int = 4242
const PUERTO_MODO: int = 4243
const INTERVALO_MODO: float = 0.25
const TIMEOUT_CAMARA: float = 0.65

var udp := PacketPeerUDP.new()
var udp_modo := PacketPeerUDP.new()
var tiempo_modo: float = INTERVALO_MODO
var tiempo_sin_camara: float = 0.0

var pos_j1 := Vector2.ZERO
var pos_j2 := Vector2.ZERO
var j1_detectado: bool = false
var j2_detectado: bool = false

func _ready() -> void:
    # Siempre activo, incluso cuando la partida esta pausada.
    process_mode = Node.PROCESS_MODE_ALWAYS
    if udp.bind(PUERTO_CAMARA) != OK:
        push_warning("No se pudo abrir el puerto UDP de la camara: " + str(PUERTO_CAMARA))
    else:
        print("Camara: recibiendo posiciones UDP en ", PUERTO_CAMARA)
    udp_modo.set_dest_address("127.0.0.1", PUERTO_MODO)
    _enviar_modo()

func _process(delta: float) -> void:
    tiempo_modo += delta
    if tiempo_modo >= INTERVALO_MODO:
        tiempo_modo = 0.0
        _enviar_modo()

    tiempo_sin_camara += delta
    while udp.get_available_packet_count() > 0:
        var paquete := udp.get_packet()
        var datos = JSON.parse_string(paquete.get_string_from_utf8())
        if not (datos is Dictionary):
            continue
        tiempo_sin_camara = 0.0
        var tam := get_viewport().get_visible_rect().size
        var escala := Vector2(tam.x / 640.0, tam.y / 480.0)
        if datos.has("1") and datos["1"] is Dictionary:
            j1_detectado = true
            pos_j1 = Vector2(float(datos["1"].get("x", 0.0)), float(datos["1"].get("y", 0.0))) * escala
        else:
            j1_detectado = false
        # En modo 1 Player el segundo jugador queda deshabilitado por completo.
        if _es_versus() and datos.has("2") and datos["2"] is Dictionary:
            j2_detectado = true
            pos_j2 = Vector2(float(datos["2"].get("x", 0.0)), float(datos["2"].get("y", 0.0))) * escala
        else:
            j2_detectado = false

    if tiempo_sin_camara > TIMEOUT_CAMARA:
        j1_detectado = false
        j2_detectado = false
    if not _es_versus():
        j2_detectado = false

func _es_versus() -> bool:
    return Global.modo == "versus" or Global.modo == "2"

func _enviar_modo() -> void:
    var modo := "versus" if _es_versus() else "solo"
    udp_modo.put_packet(modo.to_utf8_buffer())
