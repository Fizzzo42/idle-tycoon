class_name BizRow
extends Control
## One business row: icon + owned badge, progress bar with revenue, buy button with cost, timer.

signal run_pressed(i: int)
signal buy_pressed(i: int)

const ROW_H := 108.0
var idx := 0
var icon: BizIcon
var buy: Button
var buy_l: Label
var buy_r: Label
var bar_l: Label
var count_l: Label
var timer_l: Label
var timer_box: Panel
var mgr_l: Label
var hit: Button
var prog := 0.0
var fast := false
var owned := 0
var ms_frac := 0.0
var flash := 0.0
var _t := 0.0
var _bg := UI.sb(Color("fff8e1"), 18, 3, UI.INK, 5)
var _bar_bg := UI.sb(Color("5d4037"), 12, 3, UI.INK, 0)
var _bar_fill := UI.sb(Color("66bb6a"), 10, 0, UI.INK, 0)
var _badge := UI.sb(Color("3e2723"), 10, 2, UI.INK, 0)
var _badge_fill := UI.sb(Color("ffb300"), 8, 0, UI.INK, 0)

func setup(i: int) -> void:
	idx = i
	custom_minimum_size = Vector2(300, ROW_H)
	icon = BizIcon.new(); icon.kind = i; icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon)
	hit = Button.new(); hit.flat = true; hit.focus_mode = Control.FOCUS_NONE
	for k in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		hit.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	hit.button_down.connect(func(): run_pressed.emit(idx))
	add_child(hit)
	count_l = UI.label("0", 17, Color.WHITE, 5); add_child(count_l)
	bar_l = UI.label("", 21, Color.WHITE, 7); add_child(bar_l)
	mgr_l = UI.label("", 13, Color("fff59d"), 4); add_child(mgr_l)
	buy = Button.new(); UI.style_button(buy, Color("ff9800"), 18)
	buy.pressed.connect(func(): buy_pressed.emit(idx))
	add_child(buy)
	buy_l = UI.label("Buy\nx1", 16, Color.WHITE, 5, HORIZONTAL_ALIGNMENT_LEFT); buy.add_child(buy_l)
	buy_r = UI.label("$4", 19, Color.WHITE, 6, HORIZONTAL_ALIGNMENT_RIGHT); buy.add_child(buy_r)
	buy_r.clip_text = true
	timer_box = Panel.new(); timer_box.add_theme_stylebox_override("panel", UI.sb(Color("8d6e63"), 12, 3, UI.INK, 0))
	timer_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(timer_box)
	timer_l = UI.label("00:00:00", 15, Color.WHITE, 4); timer_box.add_child(timer_l)
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	var w := size.x
	var isz := 80.0
	icon.position = Vector2(8, 2); icon.size = Vector2(isz, isz)
	hit.position = Vector2(0, 0); hit.size = Vector2(isz + 16, ROW_H)
	count_l.position = Vector2(8, 80); count_l.size = Vector2(isz, 22)
	var x0 := isz + 18.0
	var rw := w - x0 - 10.0
	bar_l.position = Vector2(x0, 6); bar_l.size = Vector2(rw, 36)
	mgr_l.position = Vector2(x0 + 10, 34); mgr_l.size = Vector2(rw - 20, 14)
	mgr_l.clip_text = true
	var tw := clampf(rw * 0.27, 74.0, 100.0)
	buy.position = Vector2(x0, 56); buy.size = Vector2(rw - tw - 8, 46)
	buy_l.position = Vector2(10, 2); buy_l.size = Vector2(60, 40)
	buy_r.position = Vector2(54, 2); buy_r.size = Vector2(buy.size.x - 64, 40)
	timer_box.position = Vector2(w - 10 - tw, 58); timer_box.size = Vector2(tw, 42)
	timer_l.position = Vector2.ZERO; timer_l.size = timer_box.size
	queue_redraw()

func refresh(e: Econ) -> void:
	owned = e.owned[idx]
	var b: Dictionary = e.biz[idx]
	var ct := e.cycle_time(idx)
	icon.dim = owned == 0
	fast = owned > 0 and ct < 0.3 and (e.managers[idx] or e.running[idx])
	prog = 1.0 if fast else clampf(e.progress[idx], 0.0, 1.0)
	count_l.text = str(owned)
	var prev := e.prev_milestone(idx); var nxt := e.next_milestone(idx)
	ms_frac = 1.0 if nxt < 0 else float(owned - prev) / float(nxt - prev)
	if owned == 0:
		bar_l.text = b.name
		mgr_l.text = "%s per cycle" % Fmt.money(b.rev * e.global_mult())
	else:
		bar_l.text = Fmt.money(e.revenue(idx)) + ("/sec" if fast else "")
		if e.managers[idx]:
			mgr_l.text = "%s · run by %s" % [b.name, b.mname]
		elif e.running[idx]:
			mgr_l.text = b.name
		else:
			mgr_l.text = "%s · tap the icon to work!" % b.name
	_fit(mgr_l, 13, 9, b.name)
	var n := e.buy_amount(idx)
	var cost := e.cost_for(idx, n)
	buy_l.text = "Buy\nx%d" % n if int(e.settings.buy_mode) != 3 else "Buy\nMax %d" % n
	buy_r.text = Fmt.money(cost).replace(" ", "\n") if Fmt.money(cost).length() > 11 else Fmt.money(cost)
	buy_r.add_theme_font_size_override("font_size", 16 if buy_r.text.contains("\n") else 19)
	buy.disabled = cost > e.money * 1.0000001
	var remaining: float = ct * (1.0 - e.progress[idx]) if (e.running[idx] or e.managers[idx]) else ct
	timer_l.text = Fmt.clock(remaining) if not fast else "MAX!"
	queue_redraw()

func pulse() -> void:
	icon.bounce = 1.0
	flash = 1.0

func _process(delta: float) -> void:
	_t += delta
	if flash > 0.0: flash = maxf(0.0, flash - delta * 3.0)
	if fast or flash > 0.0: queue_redraw()

func _draw() -> void:
	var w := size.x
	draw_style_box(_bg, Rect2(Vector2(2, 0), Vector2(w - 4, ROW_H - 4)))
	# owned badge with milestone fill
	var br := Rect2(Vector2(10, 82), Vector2(76, 20))
	draw_style_box(_badge, br)
	if ms_frac > 0.0 and owned > 0:
		draw_style_box(_badge_fill, Rect2(br.position + Vector2(2, 2), Vector2(maxf(14.0, (br.size.x - 4) * ms_frac), br.size.y - 4)))
	# progress bar
	var x0 := 98.0
	var bar := Rect2(Vector2(x0, 8), Vector2(w - x0 - 10, 42))
	draw_style_box(_bar_bg, bar)
	if prog > 0.0:
		var fr := Rect2(bar.position + Vector2(3, 3), Vector2(maxf(18.0, (bar.size.x - 6) * prog), bar.size.y - 6))
		var col := Color("66bb6a")
		if fast:
			col = Color("66bb6a").lerp(Color("b2ff59"), 0.5 + 0.5 * sin(_t * 9.0))
		_bar_fill.bg_color = col
		draw_style_box(_bar_fill, fr)
		draw_rect(Rect2(fr.position + Vector2(8, 3), Vector2(maxf(0.0, fr.size.x - 16), 6)), Color(1, 1, 1, 0.35))
	if flash > 0.0:
		var g := UI.sb(Color(1, 1, 0.6, 0.0), 14, 4, Color(1, 0.95, 0.4, flash), 0)
		draw_style_box(g, bar.grow(3))

var _fit_cache := ""
## shrink small text to fit the bar; fall back to a shorter text if it still doesn't fit
func _fit(l: Label, big: int, small: int, short_text: String) -> void:
	var key := l.text + str(l.size.x)
	if key == _fit_cache: return
	var f := UI.FONT
	var w := l.size.x - 4.0
	var sz := big
	while sz > small and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w: sz -= 1
	if f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
		l.text = short_text
		sz = big
		while sz > small and f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w: sz -= 1
	l.add_theme_font_size_override("font_size", sz)
	_fit_cache = key
