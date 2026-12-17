class_name SkinPreview
extends Control

var skin := 0
var t := 0.0


func _process(dt: float) -> void:
	t += dt
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.05, 0.92))
	draw_rect(Rect2(Vector2.ZERO, size), UI.OLIVE, false, 2.0)
	draw_circle(Vector2(size.x * 0.5, size.y * 0.55), size.x * 0.4, Color(1, 1, 1, 0.04))
	draw_line(Vector2(12, size.y - 36), Vector2(size.x - 12, size.y - 36), UI.OLIVE, 2.0)
	var aim := Vector2.from_angle(sin(t * 1.2) * 0.3)
	CharArt.draw(self, skin, 1, aim, t, false, false, "ak", 0.0, 1.0, Vector2(size.x * 0.5, size.y - 36.0), 5.0, false)
