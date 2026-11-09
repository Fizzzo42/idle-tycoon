class Confetti extends Control:
	var vel := Vector2.ZERO
	var life := 0.0
	var col := Color.WHITE
	var spin := 0.0
	func _process(d: float) -> void:
		life += d
		vel.y += 380.0 * d; vel.x *= 0.99
		position += vel * d
		rotation += spin * d
		modulate.a = clampf(2.6 - life, 0.0, 1.0)
		if life > 2.6: queue_free()
	func _draw() -> void:
		draw_rect(Rect2(-6, -3, 12, 6), col)

class MoneyBag extends Control:
	signal caught
	var t := 0.0
	var life := 10.0
	var y0 := 0.0
	var vx := 120.0
	var done := false
	func _ready() -> void:
		size = Vector2(76, 76); pivot_offset = size * 0.5
		mouse_filter = Control.MOUSE_FILTER_STOP
	func _gui_input(ev: InputEvent) -> void:
		if done: return
		if (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed):
			catch()
	func catch() -> void:
		if done: return
		done = true; caught.emit()
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "scale", Vector2(1.8, 1.8), 0.25)
		tw.tween_property(self, "modulate:a", 0.0, 0.25)
		tw.chain().tween_callback(queue_free)
	func _process(d: float) -> void:
		t += d
		if done: return
		position.x += vx * d
		position.y = y0 + sin(t * 2.2) * 40.0
		rotation = sin(t * 4.0) * 0.18
		if t > life: queue_free()
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var g := 0.5 + 0.5 * sin(t * 8.0)
		draw_circle(c, 36, Color(1, 0.95, 0.4, 0.25 + 0.25 * g))
		var body := PackedVector2Array()
		for k in range(24):
			var a := TAU * k / 24.0
			body.append(c + Vector2(cos(a) * 26, sin(a) * 22 + 8))
		draw_colored_polygon(body, Color("2b1d0e"))
		var inner := PackedVector2Array()
		for q in body: inner.append(c + (q - c) * 0.88)
		draw_colored_polygon(inner, Color("f9c74f"))
		draw_rect(Rect2(c + Vector2(-10, -22), Vector2(20, 12)), Color("2b1d0e"))
		draw_rect(Rect2(c + Vector2(-8, -20), Vector2(16, 8)), Color("e0a526"))
		draw_line(c + Vector2(-14, -10), c + Vector2(14, -10), Color("c0392b"), 4)
		draw_string(UI.FONT, c + Vector2(-9, 22), "$", HORIZONTAL_ALIGNMENT_CENTER, -1, 30, Color("2e7d32"))
		for k in range(3):
			var a := t * 3.0 + k * TAU / 3.0
			draw_circle(c + Vector2(cos(a) * 34, sin(a) * 30), 2.5, Color(1, 1, 1, 0.9 * g))
