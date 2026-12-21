class_name SombraMoradia
extends Node2D
## Sombra de contato no piso. Não pinta a parede e não entra no save.

var raio := Vector2(24, 6)
var cor := Color(0.11, 0.06, 0.05, 0.32)


func _draw() -> void:
	if raio.x <= 0.0 or raio.y <= 0.0:
		return
	draw_set_transform(Vector2.ZERO, 0.0, raio)
	draw_circle(Vector2.ZERO, 1.0, cor)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
