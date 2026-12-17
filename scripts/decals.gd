class_name Decals
extends Node2D
## Marques persistantes sur le décor : impacts d'explosion (brûlures) et éclaboussures de sang.

var items: Array = []


func add_decal(p: Vector2, r: float, col: Color) -> void:
	items.append([p, r, col])
	if items.size() > 450:
		items.pop_front()
	queue_redraw()


func _draw() -> void:
	for it in items:
		draw_circle(it[0], it[1], it[2])
