extends RefCounted

# Ajuste del fondo completo para cualquier tamano de ventana/monitor.
static func ajustar_fondo(sprite: Sprite2D, tam: Vector2) -> void:
    if sprite == null or sprite.texture == null:
        return
    var tam_textura := sprite.texture.get_size()
    if tam_textura.x <= 0 or tam_textura.y <= 0:
        return
    sprite.centered = true
    sprite.position = tam * 0.5
    sprite.scale = Vector2(tam.x / tam_textura.x, tam.y / tam_textura.y)

static func actualizar_separador(separador: Line2D, tam: Vector2) -> void:
    if separador == null:
        return
    separador.clear_points()
    separador.add_point(Vector2(tam.x * 0.5, 0))
    separador.add_point(Vector2(tam.x * 0.5, tam.y))
