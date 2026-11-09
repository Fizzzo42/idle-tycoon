class_name BizIcon
extends Control
## Procedurally drawn cartoon icons (all original). kind 0..9 = businesses, -1 = mascot.

var kind := 0
var dim := false
var glow := 0.0
var bounce := 0.0
var helmet := false   # mascot wears a space helmet on the Moon

const OUT := Color("2b1d0e")

func _process(delta: float) -> void:
	if bounce > 0.0 or glow > 0.0:
		bounce = maxf(0.0, bounce - delta * 3.0)
		queue_redraw()

func _draw() -> void:
	var r := minf(size.x, size.y) * 0.5
	var c := size * 0.5
	draw_set_transform(c, 0.0, Vector2.ONE * (1.0 + 0.12 * sin(bounce * PI)))
	var base: Color = Color("ffd54f") if kind < 0 else (Econ.EARTH[kind].col if kind < 10 else Econ.MOON[kind - 10].col)
	if dim: base = base.lerp(Color(0.55, 0.55, 0.6), 0.75)
	if glow > 0.0:
		draw_circle(Vector2.ZERO, r * 1.0, Color(1, 1, 0.6, 0.35 * glow))
	draw_circle(Vector2(0, r * 0.06), r * 0.92, Color(0, 0, 0, 0.25))
	draw_circle(Vector2.ZERO, r * 0.9, OUT)
	draw_circle(Vector2.ZERO, r * 0.82, Color.WHITE)
	draw_circle(Vector2.ZERO, r * 0.74, base.lightened(0.55) if kind != 9 else Color("ffe082"))
	var s := r / 50.0
	match kind:
		-1: _mascot(s)
		0: _lemon(s)
		1: _paper(s)
		2: _car(s)
		3: _pizza(s)
		4: _donut(s)
		5: _boat(s)
		6: _pin(s)
		7: _film(s)
		8: _pig(s)
		9: _derrick(s)
		10: _cheese(s)
		11: _golf(s)
		12: _bounce(s)
		13: _icecream(s)
		14: _balloon(s)
		15: _rover(s)
		16: _lodge(s)
		17: _sat(s)
		18: _bank(s)
		19: _rocket(s)
	if kind == -1 and helmet:
		draw_arc(Vector2(0, -4 * s), 40 * s, 0, TAU, 40, Color(0.75, 0.9, 1.0, 0.9), 4.0 * s)
		draw_arc(Vector2(0, -4 * s), 36 * s, PI * 1.15, PI * 1.5, 12, Color(1, 1, 1, 0.8), 4.0 * s)
		draw_circle(Vector2(0, -4 * s), 38 * s, Color(0.7, 0.9, 1.0, 0.12))
	if dim:
		draw_circle(Vector2.ZERO, r * 0.74, Color(0.3, 0.3, 0.35, 0.45))
	# shine
	draw_arc(Vector2.ZERO, r * 0.66, PI * 1.1, PI * 1.45, 12, Color(1, 1, 1, 0.55), 4.0 * s)

func _poly(pts: PackedVector2Array, col: Color, s: float, outline := true) -> void:
	draw_colored_polygon(pts, col)
	if outline:
		var p2 := pts.duplicate(); p2.append(pts[0])
		draw_polyline(p2, OUT, 3.0 * s, true)

func _circ(p: Vector2, rad: float, col: Color, s: float) -> void:
	draw_circle(p, rad + 2.0 * s, OUT)
	draw_circle(p, rad, col)

func _ell(center: Vector2, rx: float, ry: float, n := 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var a := TAU * i / n
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

func _rect(x: float, y: float, w: float, h: float, s: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y) * s, Vector2(x + w, y) * s, Vector2(x + w, y + h) * s, Vector2(x, y + h) * s])

func _lemon(s: float) -> void:
	var pts := _ell(Vector2.ZERO, 26 * s, 19 * s)
	pts[0] = Vector2(33 * s, 0); pts[14] = Vector2(-33 * s, 0)
	_poly(pts, Color("ffe135"), s)
	draw_circle(Vector2(-8, -7) * s, 5 * s, Color(1, 1, 1, 0.7))
	_poly(PackedVector2Array([Vector2(2, -18) * s, Vector2(16, -32) * s, Vector2(22, -22) * s]), Color("7cb342"), s)

func _paper(s: float) -> void:
	_poly(_rect(-26, -30, 52, 60, s), Color("fafafa"), s)
	draw_rect(Rect2(Vector2(-20, -24) * s, Vector2(40, 10) * s), OUT)
	for k in range(4):
		draw_line(Vector2(-20, -6 + k * 8) * s, Vector2(k % 2 * -6 + 20, -6 + k * 8) * s, Color("757575"), 3 * s)
	draw_rect(Rect2(Vector2(-20, -8) * s, Vector2(14, 14) * s), Color("90a4ae"))

func _car(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-34, 8) * s, Vector2(-30, -6) * s, Vector2(-16, -8) * s, Vector2(-8, -20) * s, Vector2(14, -20) * s,
		Vector2(22, -8) * s, Vector2(34, -4) * s, Vector2(34, 10) * s]), Color("e53935"), s)
	_poly(PackedVector2Array([Vector2(-5, -16) * s, Vector2(11, -16) * s, Vector2(16, -8) * s, Vector2(-11, -8) * s]), Color("b3e5fc"), s, false)
	_circ(Vector2(-18, 12) * s, 7 * s, Color("424242"), s)
	_circ(Vector2(20, 12) * s, 7 * s, Color("424242"), s)
	for b in [Vector2(-22, -26), Vector2(-30, -16), Vector2(26, -26)]:
		draw_arc(b * s, 5 * s, 0, TAU, 14, Color("29b6f6"), 2.5 * s)

func _pizza(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-28, -24) * s, Vector2(28, -24) * s, Vector2(0, 32) * s]), Color("ffca28"), s)
	draw_rect(Rect2(Vector2(-30, -30) * s, Vector2(60, 9) * s), Color("d7a35a"))
	for p in [Vector2(-10, -12), Vector2(10, -10), Vector2(0, 8)]:
		_circ(p * s, 6 * s, Color("e53935"), s)

func _donut(s: float) -> void:
	_circ(Vector2.ZERO, 30 * s, Color("d7a35a"), s)
	draw_circle(Vector2.ZERO, 26 * s, Color("f06292"))
	_circ(Vector2.ZERO, 9 * s, Color.WHITE, s)
	var cols := [Color("fff176"), Color("4fc3f7"), Color("aed581"), Color.WHITE]
	for k in range(10):
		var a := TAU * k / 10.0 + 0.3
		var p := Vector2(cos(a), sin(a)) * 18 * s
		draw_line(p, p + Vector2(cos(a * 3.0), sin(a * 3.0)) * 5 * s, cols[k % 4], 3 * s)

func _boat(s: float) -> void:
	draw_rect(Rect2(Vector2(-36, 14) * s, Vector2(72, 20) * s), Color("29b6f6"))
	_poly(PackedVector2Array([Vector2(-32, 2) * s, Vector2(32, 2) * s, Vector2(22, 18) * s, Vector2(-24, 18) * s]), Color("ef5350"), s)
	_poly(_rect(-14, -14, 22, 16, s), Color("fafafa"), s)
	draw_line(Vector2(14, 2) * s, Vector2(14, -30) * s, OUT, 3 * s)
	draw_line(Vector2(14, -30) * s, Vector2(30, -10) * s, OUT, 2 * s)
	_poly(PackedVector2Array([Vector2(26, -14) * s, Vector2(34, -18) * s, Vector2(34, -10) * s]), Color("90a4ae"), s)

func _pin(s: float) -> void:
	var pts := PackedVector2Array()
	for k in range(25):
		var y := -32.0 + k * 2.6
		var w := 7.0 + 6.0 * sin(clampf((y + 32.0) / 14.0, 0.0, 1.0) * PI) * 0.6
		if y > -12.0: w = 6.0 + 9.0 * sin(clampf((y + 12.0) / 44.0, 0.0, 1.0) * PI * 0.8)
		pts.append(Vector2(w + 4, y) * s)
	for k in range(24, -1, -1):
		pts.append(Vector2(-pts[k].x, pts[k].y))
	_poly(pts, Color("fafafa"), s)
	draw_line(Vector2(-9, -14) * s, Vector2(9, -14) * s, Color("e53935"), 4 * s)
	draw_line(Vector2(-10, -8) * s, Vector2(10, -8) * s, Color("e53935"), 4 * s)
	_circ(Vector2(-22, 18) * s, 13 * s, Color("7e57c2"), s)
	draw_circle(Vector2(-24, 13) * s, 2.2 * s, OUT); draw_circle(Vector2(-18, 15) * s, 2.2 * s, OUT)

func _film(s: float) -> void:
	_poly(_rect(-30, -14, 60, 40, s), Color("37474f"), s)
	_poly(PackedVector2Array([Vector2(-30, -16) * s, Vector2(30, -26) * s, Vector2(28, -36) * s, Vector2(-32, -26) * s]), Color("fafafa"), s)
	for k in range(4):
		draw_line(Vector2(-22 + k * 15, -20 - k * 2.5) * s, Vector2(-16 + k * 15, -30 - k * 2.5) * s, OUT, 4 * s)
	draw_string(get_theme_default_font(), Vector2(-22, 18) * s, "MOVIE", HORIZONTAL_ALIGNMENT_LEFT, -1, int(15 * s), Color("ffd54f"))

func _pig(s: float) -> void:
	_poly(_ell(Vector2(0, 4) * s, 30 * s, 23 * s), Color("f8a5c2"), s)
	_poly(PackedVector2Array([Vector2(-18, -14) * s, Vector2(-14, -30) * s, Vector2(-4, -18) * s]), Color("f48fb1"), s)
	_poly(_ell(Vector2(24, 6) * s, 8 * s, 10 * s, 16), Color("f48fb1"), s)
	draw_circle(Vector2(22, 2) * s, 1.8 * s, OUT); draw_circle(Vector2(22, 10) * s, 1.8 * s, OUT)
	draw_circle(Vector2(8, -6) * s, 3 * s, OUT)
	draw_rect(Rect2(Vector2(-8, -20) * s, Vector2(14, 4) * s), OUT)
	_circ(Vector2(-2, -32) * s, 8 * s, Color("ffc107"), s)

func _derrick(s: float) -> void:
	for x in [-1.0, 1.0]:
		draw_line(Vector2(x * 22, 30) * s, Vector2(x * 4, -32) * s, OUT, 4 * s)
	for k in range(4):
		var y := 18.0 - k * 14.0
		var w := 22.0 - (y * -1.0 + 30.0) * 0.0 - k * 4.5
		draw_line(Vector2(-w, y) * s, Vector2(w, y) * s, OUT, 3 * s)
	# gushing oil
	_poly(_ell(Vector2(0, -34) * s, 14 * s, 9 * s, 18), Color("212121"), s, false)
	for p in [Vector2(-14, -26), Vector2(14, -24), Vector2(-20, -14)]:
		draw_circle(p * s, 4 * s, Color("212121"))

func _mascot(s: float) -> void:  # "Mr. Buckley": a gold coin with a top hat, monocle and moustache
	_circ(Vector2(0, 8) * s, 28 * s, Color("ffc107"), s)
	draw_arc(Vector2(0, 8) * s, 22 * s, 0, TAU, 32, Color("ffa000"), 3 * s)
	_poly(_rect(-18, -46, 36, 30, s), Color("263238"), s)
	_poly(_rect(-28, -18, 56, 7, s), Color("263238"), s)
	draw_rect(Rect2(Vector2(-18, -24) * s, Vector2(36, 6) * s), Color("e53935"))
	draw_circle(Vector2(-9, 2) * s, 3.5 * s, OUT)
	draw_arc(Vector2(10, 2) * s, 7 * s, 0, TAU, 20, OUT, 2.5 * s)
	draw_circle(Vector2(10, 2) * s, 3 * s, OUT)
	draw_line(Vector2(17, 4) * s, Vector2(22, 24) * s, OUT, 1.5 * s)
	_poly(PackedVector2Array([Vector2(0, 12) * s, Vector2(-16, 18) * s, Vector2(-20, 12) * s, Vector2(-8, 10) * s]), Color("5d4037"), s, false)
	_poly(PackedVector2Array([Vector2(0, 12) * s, Vector2(16, 18) * s, Vector2(20, 12) * s, Vector2(8, 10) * s]), Color("5d4037"), s, false)
	draw_arc(Vector2(0, 18) * s, 9 * s, 0.4, PI - 0.4, 12, OUT, 2.5 * s)


# ---------------- Moon icons (kinds 10..19) ----------------
func _cheese(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-30, 18) * s, Vector2(30, 18) * s, Vector2(30, -4) * s, Vector2(-30, -22) * s]), Color("ffd54f"), s)
	for h in [Vector2(-14, 4), Vector2(8, 8), Vector2(18, -2), Vector2(-4, -8)]:
		draw_circle(h * s, 4.5 * s, Color("e0a800"))

func _golf(s: float) -> void:
	draw_line(Vector2(-6, 26) * s, Vector2(-6, -28) * s, OUT, 4.0 * s)
	_poly(PackedVector2Array([Vector2(-6, -28) * s, Vector2(22, -20) * s, Vector2(-6, -12) * s]), Color("e53935"), s)
	_poly(_ell(Vector2(4, 26) * s, 26 * s, 6 * s), Color("78909c"), s)
	_circ(Vector2(16, 14) * s, 6 * s, Color.WHITE, s)

func _bounce(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-28, 26) * s, Vector2(28, 26) * s, Vector2(28, -6) * s, Vector2(-28, -6) * s]), Color("f06292"), s)
	for x in [-28, -10, 8]:
		_poly(PackedVector2Array([Vector2(x, -6) * s, Vector2(x + 20, -6) * s, Vector2(x + 10, -24) * s]), Color("ffee58"), s)
	_circ(Vector2(0, 10) * s, 7 * s, Color("4fc3f7"), s)

func _icecream(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-14, -2) * s, Vector2(14, -2) * s, Vector2(0, 30) * s]), Color("ffb74d"), s)
	_circ(Vector2(0, -10) * s, 15 * s, Color("80deea"), s)
	_circ(Vector2(0, -26) * s, 10 * s, Color("f8bbd0"), s)
	draw_circle(Vector2(-6, -12) * s, 2.5 * s, Color.WHITE)

func _balloon(s: float) -> void:
	draw_line(Vector2(0, 8) * s, Vector2(4, 32) * s, OUT, 2.5 * s)
	_poly(_ell(Vector2(0, -10) * s, 20 * s, 23 * s), Color("ce93d8"), s)
	draw_circle(Vector2(-7, -18) * s, 4 * s, Color(1, 1, 1, 0.7))

func _rover(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-26, 8) * s, Vector2(26, 8) * s, Vector2(20, -12) * s, Vector2(-20, -12) * s]), Color("ffab40"), s)
	draw_line(Vector2(14, -12) * s, Vector2(18, -28) * s, OUT, 3.0 * s)
	_circ(Vector2(18, -28) * s, 5 * s, Color("90caf9"), s)
	for x in [-18, 0, 18]:
		_circ(Vector2(x, 14) * s, 7 * s, Color("546e7a"), s)

func _lodge(s: float) -> void:
	_poly(_ell(Vector2(0, 10) * s, 30 * s, 22 * s), Color("e8eaf6"), s)
	_circ(Vector2(-10, 2) * s, 5 * s, Color("fff176"), s)
	_circ(Vector2(10, 2) * s, 5 * s, Color("fff176"), s)
	_poly(PackedVector2Array([Vector2(-30, 12) * s, Vector2(30, 12) * s, Vector2(30, 18) * s, Vector2(-30, 18) * s]), Color("9fa8da"), s)

func _sat(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-34, -8) * s, Vector2(-14, -8) * s, Vector2(-14, 8) * s, Vector2(-34, 8) * s]), Color("42a5f5"), s)
	_poly(PackedVector2Array([Vector2(14, -8) * s, Vector2(34, -8) * s, Vector2(34, 8) * s, Vector2(14, 8) * s]), Color("42a5f5"), s)
	_circ(Vector2.ZERO, 12 * s, Color("b0bec5"), s)
	draw_arc(Vector2(0, -18) * s, 10 * s, PI * 0.1, PI * 0.9, 10, OUT, 3.0 * s)

func _bank(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-30, -8) * s, Vector2(0, -28) * s, Vector2(30, -8) * s]), Color("fff176"), s)
	for x in [-22, -8, 6, 20]:
		draw_rect(Rect2(Vector2(x - 3, -6) * s, Vector2(7, 26) * s), Color("eceff1"))
		draw_rect(Rect2(Vector2(x - 3, -6) * s, Vector2(7, 26) * s), OUT, false, 2.0 * s)
	_poly(PackedVector2Array([Vector2(-32, 20) * s, Vector2(32, 20) * s, Vector2(32, 28) * s, Vector2(-32, 28) * s]), Color("cfd8dc"), s)

func _rocket(s: float) -> void:
	_poly(PackedVector2Array([Vector2(-8, 22) * s, Vector2(0, 34) * s, Vector2(8, 22) * s]), Color("ffab00"), s)
	_poly(PackedVector2Array([Vector2(-12, 22) * s, Vector2(-22, 26) * s, Vector2(-12, 6) * s]), Color("ef5350"), s)
	_poly(PackedVector2Array([Vector2(12, 22) * s, Vector2(22, 26) * s, Vector2(12, 6) * s]), Color("ef5350"), s)
	_poly(PackedVector2Array([Vector2(-12, 22) * s, Vector2(12, 22) * s, Vector2(12, -12) * s, Vector2(0, -32) * s, Vector2(-12, -12) * s]), Color("eceff1"), s)
	_circ(Vector2(0, -4) * s, 6 * s, Color("4fc3f7"), s)
