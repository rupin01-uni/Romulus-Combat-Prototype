extends Sprite2D

func _draw() -> void:
	for x in range(-2000, 2001, 50):
		draw_line(Vector2(x, -2000), Vector2(x, 2000), Color.DIM_GRAY)

	for y in range(-2000, 2001, 50):
		draw_line(Vector2(-2000, y), Vector2(2000, y), Color.DIM_GRAY)