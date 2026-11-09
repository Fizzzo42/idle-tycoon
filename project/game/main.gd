extends Control
## Boomtown Tycoon: main UI. Builds everything in code; economy lives in Econ.

const SAVE_PATH := "user://boomtown_save.json"
const AUTOSAVE_EVERY := 5.0
const BG_TOP := Color("4fb3d9")
const BG_BOTTOM := Color("2a7bb0")

var e := Econ.new()
var auto := AutoPlayer.new()
var earth: Econ = e                 # Earth economy: owns settings, stats and the trophy cabinet
var moon: Econ = null               # created when the Moon opens
var worlds := {"earth": e}
var autos := {"earth": auto}
var world := "earth"
var _tour_t := 0.0
var auto_btn: Button
var auto_l: Label
var fx_rows: Control
var _auto_t := 0.0
var _auto_sty_on: StyleBoxFlat
var sfx: Sfx
var music: AudioStreamPlayer
var bubble: Label
var _bag: Control = null
var _bag_t := 40.0
var _check_t := 0.0
var _new_trophies := 0
var _daily_auto_t := 0.0
var rows: Array[BizRow] = []

var bg: Bg
var side: Panel
var title_l: Label
var mascot: BizIcon
var mini_mascot: BizIcon
var menu: BoxContainer
var top: Panel
var money_l: Label
var rate_l: Label
var mode_btn: Button
var scroll: ScrollContainer
var grid: GridContainer
var fx: Control
var modal_root: Control
var modal_panel: Panel
var modal_title: Label
var modal_body: VBoxContainer
var modal_scroll: ScrollContainer
var modal_kind := ""
var modal_items: Array = []  # [button, cost_fn]
var badges := {}
var menu_btns := {}

var _autosave_t := 0.0
var _last_real := 0.0
var _pending := {}  # row -> amount for coin popups
var _pending_t := {}
var _t := 0.0
var _portrait := false
var _js_cb = null
var _hinted := false
var _ui_t := 0.0

class Bg extends Control:
	var t := 0.0
	var moon := false
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var top_c := Color("56c1e6"); var bot := Color("2a7bb0")
		if moon: top_c = Color("1a1446"); bot = Color("3b2f73")
		var n := 24
		for i in range(n):
			var y0 := size.y * i / n
			draw_rect(Rect2(0, y0, size.x, size.y / n + 1), top_c.lerp(bot, float(i) / n))
		# sunburst-ish diagonal stripes, slowly scrolling
		var off := fmod(t * 12.0, 80.0)
		var x := -size.y - 80.0 + off
		while x < size.x + 80.0:
			draw_colored_polygon(PackedVector2Array([Vector2(x, size.y), Vector2(x + 40, size.y), Vector2(x + 40 + size.y, 0), Vector2(x + size.y, 0)]), Color(1, 1, 1, 0.06))
			x += 80.0
		if moon:
			var rng := RandomNumberGenerator.new(); rng.seed = 7
			for k in range(90):
				var p := Vector2(rng.randf() * size.x, rng.randf() * size.y)
				var tw := 0.5 + 0.5 * sin(t * (1.0 + rng.randf() * 2.0) + k)
				draw_circle(p, 1.0 + rng.randf() * 1.6, Color(1, 1, 0.9, 0.25 + 0.6 * tw))
			draw_circle(Vector2(size.x - 120, size.y - 90), 70, Color(0.35, 0.6, 1.0, 0.25))
			draw_circle(Vector2(size.x - 120, size.y - 90), 56, Color(0.3, 0.55, 0.95, 0.35))
			return
		# faint dollar-sign dots
		var f := get_theme_default_font()
		for gx in range(0, int(size.x) + 120, 120):
			for gy in range(0, int(size.y) + 120, 120):
				var o := 60.0 if (gy / 120) % 2 == 1 else 0.0
				draw_string(f, Vector2(gx + o, gy + 40 + fmod(t * 6.0, 120.0)), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, 0.07))

class Coin extends Control:
	var vel := Vector2.ZERO
	var life := 0.0
	func _process(d: float) -> void:
		life += d
		vel.y += 900.0 * d
		position += vel * d
		modulate.a = clampf(1.4 - life * 1.6, 0.0, 1.0)
		rotation += d * 6.0
		if life > 0.9: queue_free()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 9, Color("8d5a00"))
		draw_circle(Vector2.ZERO, 7, Color("ffc107"))
		draw_circle(Vector2(-2, -2), 2.5, Color(1, 1, 1, 0.7))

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

func _ready() -> void:
	sfx = Sfx.new(); add_child(sfx)
	music = AudioStreamPlayer.new(); add_child(music)
	var ms: AudioStreamWAV = load("res://audio/music.wav")
	ms.loop_mode = AudioStreamWAV.LOOP_FORWARD; ms.loop_begin = 0
	ms.loop_end = int(ms.get_length() * ms.mix_rate) - 1
	music.stream = ms
	_build()
	_load()
	sfx.set_volume(e.settings.volume, e.settings.muted)
	_last_real = Time.get_unix_time_from_system()
	get_viewport().size_changed.connect(_layout)
	resized.connect(_layout)
	_layout()
	_refresh_all()
	if OS.has_feature("web"):
		_js_cb = JavaScriptBridge.create_callback(_on_visibility)
		var doc = JavaScriptBridge.get_interface("document")
		doc.addEventListener("visibilitychange", _js_cb)
		JavaScriptBridge.get_interface("window").addEventListener("pagehide", _js_cb)
	print("Boomtown Tycoon ready")

# ---------------- build ----------------
func _build() -> void:
	bg = Bg.new(); add_child(bg); bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll = ScrollContainer.new(); add_child(scroll)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	grid = GridContainer.new(); grid.columns = 1
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	for i in range(e.biz.size()):
		var r := BizRow.new(); r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(r); r.setup(i)
		r.run_pressed.connect(_on_run); r.buy_pressed.connect(_on_buy)
		rows.append(r)
	var pad := Control.new(); pad.custom_minimum_size = Vector2(10, 16); grid.add_child(pad)

	side = Panel.new(); add_child(side)
	var ss := UI.sb(Color("6d4c41"), 0, 0, UI.INK, 0)
	ss.border_width_right = 5; ss.border_width_top = 5; ss.border_color = UI.INK
	side.add_theme_stylebox_override("panel", ss)
	mascot = BizIcon.new(); mascot.kind = -1; side.add_child(mascot); mascot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_l = UI.label("BOOMTOWN\nTYCOON", 26, Color("ffd54f"), 8); side.add_child(title_l)
	menu = BoxContainer.new(); side.add_child(menu)
	menu.add_theme_constant_override("separation", 10)
	menu.alignment = BoxContainer.ALIGNMENT_CENTER
	for spec in [["managers", "Managers", Color("43a047")], ["upgrades", "Upgrades", Color("1e88e5")], ["pennies", "Investors", Color("8e24aa")], ["trophies", "Trophies", Color("f9a825")], ["travel", "Moon", Color("3949ab")], ["settings", "Settings", Color("757575")]]:
		var b := Button.new(); b.text = spec[1]
		UI.style_button(b, spec[2], 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 54)
		var kind: String = spec[0]
		b.pressed.connect(func(): _open(kind))
		menu.add_child(b)
		menu_btns[kind] = b
		var badge := UI.label("!", 18, Color.WHITE, 5)
		var bp := Panel.new(); bp.add_theme_stylebox_override("panel", UI.sb(Color("e53935"), 13, 3, UI.INK, 0))
		bp.size = Vector2(26, 26); bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.size = Vector2(26, 26); bp.add_child(badge)
		b.add_child(bp); bp.visible = false
		badges[kind] = bp
		b.resized.connect(func(): bp.position = Vector2(b.size.x - 18, -8))
	menu_btns.travel.visible = false

	top = Panel.new(); add_child(top)
	var ts := UI.sb(Color("1b5e20"), 0, 0, UI.INK, 0)
	ts.bg_color = Color("2e7d32"); ts.border_width_bottom = 5
	top.add_theme_stylebox_override("panel", ts)
	mini_mascot = BizIcon.new(); mini_mascot.kind = -1; top.add_child(mini_mascot); mini_mascot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money_l = UI.label("$0", 44, Color.WHITE, 10, HORIZONTAL_ALIGNMENT_LEFT); top.add_child(money_l)
	money_l.clip_text = true
	rate_l = UI.label("", 17, Color("c8e6c9"), 5, HORIZONTAL_ALIGNMENT_LEFT); top.add_child(rate_l)
	mode_btn = Button.new(); UI.style_button(mode_btn, Color("ff9800"), 20); top.add_child(mode_btn)
	mode_btn.pressed.connect(_cycle_mode)
	auto_btn = Button.new(); auto_btn.text = "AUTO\nOFF"; UI.style_button(auto_btn, Color("607d8b"), 20); top.add_child(auto_btn)
	auto_btn.pressed.connect(_toggle_auto)
	auto_l = UI.label("", 15, Color("fff59d"), 5, HORIZONTAL_ALIGNMENT_LEFT); top.add_child(auto_l)
	auto_l.clip_text = true

	bubble = UI.label("", 17, Color("4e342e"), 0); add_child(bubble)
	bubble.add_theme_stylebox_override("normal", UI.sb(Color.WHITE, 14, 3, UI.INK, 3))
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bubble.visible = false; bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_rows = Control.new(); add_child(fx_rows); fx_rows.clip_contents = true; fx_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx = Control.new(); add_child(fx); fx.set_anchors_preset(Control.PRESET_FULL_RECT); fx.mouse_filter = Control.MOUSE_FILTER_IGNORE

	modal_root = Control.new(); add_child(modal_root); modal_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new(); dim.name = "Dim"; dim.color = Color(0, 0, 0, 0.55); modal_root.add_child(dim); dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(ev): if (ev is InputEventMouseButton and ev.pressed) and modal_kind != "welcome": _close())
	modal_panel = Panel.new(); modal_root.add_child(modal_panel)
	modal_panel.add_theme_stylebox_override("panel", UI.sb(Color("fff8e1"), 24, 5, UI.INK, 8))
	var head := Panel.new(); head.name = "Head"; modal_panel.add_child(head)
	head.add_theme_stylebox_override("panel", UI.sb(Color("ff9800"), 18, 4, UI.INK, 0))
	modal_title = UI.label("", 30, Color.WHITE, 8); head.add_child(modal_title)
	var close := Button.new(); close.name = "Close"; close.text = "X"; UI.style_button(close, Color("e53935"), 22, 14)
	close.pressed.connect(_close); modal_panel.add_child(close)
	modal_scroll = ScrollContainer.new(); modal_panel.add_child(modal_scroll)
	modal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	modal_body = VBoxContainer.new(); modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_body.add_theme_constant_override("separation", 10)
	modal_scroll.add_child(modal_body)
	modal_root.visible = false

func _layout() -> void:
	var W := size.x; var H := size.y
	if W <= 0 or H <= 0: return
	_portrait = W < 760.0
	if not _portrait:
		var sw := 190.0
		side.position = Vector2(0, 0); side.size = Vector2(sw, H)
		mascot.visible = true; title_l.visible = true; mini_mascot.visible = false
		mascot.position = Vector2(35, 12); mascot.size = Vector2(120, 120)
		title_l.position = Vector2(0, 132); title_l.size = Vector2(sw, 70)
		menu.vertical = true
		menu.position = Vector2(14, 208); menu.size = Vector2(sw - 28, (6 if moon != null else 5) * 62)
		top.position = Vector2(sw, 0); top.size = Vector2(W - sw, 112)
		money_l.position = Vector2(20, 2); rate_l.position = Vector2(22, 58)
		auto_l.position = Vector2(22, 82)
		scroll.position = Vector2(sw + 12, 122); scroll.size = Vector2(W - sw - 22, H - 126)
		grid.columns = 2 if scroll.size.x >= 860.0 else 1
	else:
		var bh := 84.0
		side.position = Vector2(0, H - bh); side.size = Vector2(W, bh)
		mascot.visible = false; title_l.visible = false; mini_mascot.visible = true
		menu.vertical = false
		menu.position = Vector2(8, 14); menu.size = Vector2(W - 16, 58)
		top.position = Vector2.ZERO; top.size = Vector2(W, 116)
		mini_mascot.position = Vector2(8, 10); mini_mascot.size = Vector2(80, 80)
		money_l.position = Vector2(96, 4); rate_l.position = Vector2(98, 58)
		auto_l.position = Vector2(12, 88)
		scroll.position = Vector2(8, 124); scroll.size = Vector2(W - 16, H - 124 - bh - 6)
		grid.columns = 1
	for b in menu_btns.values():
		b.add_theme_font_size_override("font_size", 15 if _portrait else 20)
	var mw := 104.0
	var bw := 84.0 if _portrait else mw
	mode_btn.size = Vector2(bw, 70); mode_btn.position = Vector2(top.size.x - bw - 10, 10)
	auto_btn.size = Vector2(bw, 70); auto_btn.position = Vector2(mode_btn.position.x - bw - 8, 10)
	auto_btn.pivot_offset = auto_btn.size * 0.5
	money_l.size = Vector2(auto_btn.position.x - money_l.position.x - 8, 60)
	rate_l.size = Vector2(money_l.size.x, 26)
	auto_l.size = Vector2(top.size.x - auto_l.position.x - 12, 24)
	fx_rows.position = scroll.position; fx_rows.size = scroll.size
	money_l.add_theme_font_size_override("font_size", 36 if _portrait else 44)
	grid.custom_minimum_size.x = scroll.size.x - 6
	_layout_modal()

func _layout_modal() -> void:
	var W := size.x; var H := size.y
	var mw := minf(W - 24.0, 620.0); var mh := minf(H - 60.0, 640.0)
	if modal_kind == "welcome" or modal_kind.begins_with("confirm"): mh = minf(mh, 380.0)
	if modal_kind == "daily": mh = minf(mh, 440.0)
	modal_root.position = Vector2.ZERO; modal_root.size = Vector2(W, H)
	var dm: ColorRect = modal_root.get_node("Dim"); dm.position = Vector2.ZERO; dm.size = Vector2(W, H)
	modal_panel.size = Vector2(mw, mh); modal_panel.position = Vector2((W - mw) * 0.5, (H - mh) * 0.5 + 16.0)
	var head: Panel = modal_panel.get_node("Head")
	head.position = Vector2(16, -26); head.size = Vector2(mw - 32 - 50, 62)
	modal_title.position = Vector2.ZERO; modal_title.size = head.size
	var close: Button = modal_panel.get_node("Close")
	close.position = Vector2(mw - 62, -22); close.size = Vector2(54, 54)
	modal_scroll.position = Vector2(16, 48); modal_scroll.size = Vector2(mw - 32, mh - 64)
	modal_body.custom_minimum_size.x = mw - 44

# ---------------- loop ----------------
func _process(delta: float) -> void:
	_t += delta
	var now := Time.get_unix_time_from_system()
	var gap := now - _last_real
	_last_real = now
	if gap > 5.0 and gap > delta + 4.0:
		# tab was hidden / device asleep: treat as time away
		_welcome_back(gap)
	else:
		if moon != null: moon.link_mult = Econ.moon_link(earth.pennies)
		for wn in worlds:
			var w: Econ = worlds[wn]
			var comp := w.tick(minf(delta, 0.5))
			if w == e:
				for c in comp: _on_complete(c[0], c[1])
	if e.settings.auto:
		_run_auto(delta)
	_events(delta)
	_flush_popups(delta)
	_ui_t += delta
	_refresh_all()
	_autosave_t += delta
	if _js_cb != null and int(_t * 2.0) != int((_t - delta) * 2.0):
		# tiny read-only status for automated browser tests
		JavaScriptBridge.get_interface("window").__boomtown = JSON.stringify({"money": e.money, "owned": e.owned, "managers": e.managers, "pennies": e.pennies, "modal": modal_kind, "auto": e.settings.auto, "auto_status": auto.status, "bought": e.bought.count(true), "total": e.total_earnings, "bags": e.stats.bags, "trophies": e.trophies.size(), "frenzy": e.frenzy, "music": music.playing, "world": world, "moon": moon != null, "moon_owned": moon.owned if moon != null else []})
	if _autosave_t >= AUTOSAVE_EVERY:
		_autosave_t = 0.0
		_save()
	# beginner hint: make the lemon stand glow until it's tapped once
	if not _hinted:
		rows[0].icon.glow = 0.5 + 0.5 * sin(_t * 5.0)
		rows[0].icon.queue_redraw()

func _refresh_all() -> void:
	money_l.text = Fmt.money(e.money)
	var ps := 0.0
	for i in range(e.biz.size()):
		if e.managers[i]: ps += e.per_second(i)
	var t := "%s/sec" % Fmt.money(ps)
	if e.frenzy > 0.0: t = "FRENZY x7 (%ds)   ·   %s" % [int(ceil(e.frenzy)), t]
	if world == "moon" and e.link_mult > 1.0: t += "   ·   Earth Link x%.1f" % e.link_mult
	if e.pennies > 0: t += "   ·   %s %s (+%s%%)" % [Fmt.num(e.pennies), _pn(), Fmt.num(e.pennies * Econ.PENNY_BONUS * 100.0)]
	rate_l.text = t
	rate_l.add_theme_color_override("font_color", Color("ffb74d").lerp(Color("fff176"), 0.5 + 0.5 * sin(_t * 10.0)) if e.frenzy > 0.0 else Color("c8e6c9"))
	_update_auto_ui()
	mode_btn.text = ["BUY\nx1", "BUY\nx10", "BUY\nx100", "BUY\nMAX"][int(e.settings.buy_mode)]
	for r in rows: r.refresh(e)
	if _ui_t >= 0.25:
		_ui_t = 0.0
		var any_mgr := false; var any_up := false
		for i in range(e.biz.size()):
			if e.owned[i] > 0 and e.can_hire(i): any_mgr = true
		for j in range(e.upgrades.size()):
			if not e.bought[j] and e.money >= e.upgrades[j].cost: any_up = true; break
		badges.managers.visible = any_mgr
		badges.upgrades.visible = any_up
		badges.trophies.visible = _new_trophies > 0
		badges.pennies.visible = e.claimable_pennies() >= maxf(1.0, e.pennies)  # worth at least doubling
		if moon != null:
			var o: Econ = earth if world == "moon" else moon
			badges.travel.visible = _has_affordable(o)
		if modal_root.visible: _refresh_modal()

# ---------------- actions ----------------
func _on_run(i: int) -> void:
	if e.owned[i] <= 0:
		sfx.play("error", 1.0, 0.1); return
	if e.start(i):
		_hinted = true; rows[0].icon.glow = 0.0
		rows[i].icon.bounce = 1.0
		sfx.play("click", 1.0 + 0.1 * i)

func _on_buy(i: int) -> void:
	var was: int = e.owned[i]
	var n := e.buy(i)
	if n <= 0:
		sfx.play("error", 1.0, 0.1); return
	rows[i].pulse()
	_mascot_bounce()
	if was == 0:
		sfx.play("upgrade")
		_toast("%s is open for business!" % e.biz[i].name, rows[i])
	else:
		sfx.play("buy", 1.0 + randf() * 0.15)
	# milestone reached?
	for m in Econ.SPEED_MILESTONES + Econ.PROFIT_MILESTONES:
		if was < m and e.owned[i] >= m:
			sfx.play("upgrade", 1.1)
			_toast("%d %s: %s!" % [m, e.biz[i].name, "speed x2" if m in Econ.SPEED_MILESTONES else "profit x2"], rows[i])
	_burst(rows[i].buy.get_global_rect().get_center(), 4, fx_rows)

func _cycle_mode() -> void:
	e.settings.buy_mode = (int(e.settings.buy_mode) + 1) % 4
	sfx.play("click")

func _on_complete(i: int, amt: float) -> void:
	_pending[i] = float(_pending.get(i, 0.0)) + amt
	if not e.managers[i]:
		sfx.play("ding", 1.0 + 0.04 * i, 0.08)
		rows[i].pulse()

func _flush_popups(delta: float) -> void:
	for i in _pending.keys():
		_pending_t[i] = float(_pending_t.get(i, 0.0)) - delta
		if _pending_t[i] <= 0.0:
			var amt: float = _pending[i]
			_pending.erase(i)
			_pending_t[i] = 0.45
			_coin_text(i, amt)

func _coin_text(i: int, amt: float) -> void:
	var r := rows[i]
	if not r.is_visible_in_tree(): return
	var rr := r.get_global_rect()
	var srect := scroll.get_global_rect()
	if rr.end.y < srect.position.y or rr.position.y > srect.end.y: return
	var l := UI.label("+" + Fmt.money(amt), 22, Color("fff176"), 7)
	l.size = Vector2(260, 30)
	fx_rows.add_child(l)
	var start := Vector2(rr.position.x + 98 + randf() * maxf(10.0, rr.size.x - 360.0), rr.position.y + 40)
	l.position = start - fx_rows.global_position
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2(0.6, 0.6)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 56, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tw.chain().tween_callback(l.queue_free)
	if not e.managers[i] or randf() < 0.3:
		_burst(r.icon.get_global_rect().get_center(), 3, fx_rows)

func _burst(p: Vector2, n: int, layer: Control = null) -> void:
	if layer == null: layer = fx
	if layer.get_child_count() > 80: return
	for k in range(n):
		var c := Coin.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(c)
		c.position = p - layer.global_position
		c.vel = Vector2(randf_range(-160, 160), randf_range(-420, -260))

func _toast(text: String, near: Control) -> void:
	var l := UI.label(text, 24, Color("ffeb3b"), 9)
	l.size = Vector2(size.x, 40)
	fx.add_child(l)
	var y := clampf(near.get_global_rect().position.y - fx.global_position.y, 110.0, size.y - 160.0)
	l.position = Vector2(0, y)
	l.pivot_offset = l.size * 0.5; l.scale = Vector2(0.3, 0.3)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)

# ---------------- modal panels ----------------
func _open(kind: String) -> void:
	sfx.play("click")
	modal_kind = kind
	for c in modal_body.get_children(): c.queue_free()
	modal_items.clear()
	match kind:
		"managers": _build_managers()
		"upgrades": _build_upgrades()
		"pennies": _build_pennies()
		"settings": _build_settings()
		"trophies": _build_trophies()
		"travel":
			_travel("earth" if world == "moon" else "moon"); return
	modal_root.visible = true
	modal_scroll.scroll_vertical = 0
	_layout_modal()
	modal_panel.pivot_offset = modal_panel.size * 0.5
	modal_panel.scale = Vector2(0.85, 0.85)
	modal_panel.create_tween().tween_property(modal_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_refresh_modal()

func _close() -> void:
	if modal_kind == "welcome": sfx.play("ding")
	modal_root.visible = false
	modal_kind = ""
	modal_items.clear()

func _refresh_modal() -> void:
	for it in modal_items:
		var b: Button = it[0]
		if is_instance_valid(b): b.disabled = not it[1].call()
	if modal_kind == "pennies" and modal_body.has_node("PennyInfo"):
		_fill_penny_info(modal_body.get_node("PennyInfo"))

func _item(kind: int, title: String, desc: String, btn_text: String, col: Color, can: Callable, act: Callable) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.sb(Color.WHITE, 16, 3, UI.INK, 3))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); p.add_child(h)
	var ic := BizIcon.new(); ic.kind = kind; ic.custom_minimum_size = Vector2(62, 62); ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(ic)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var t := UI.label(title, 21, Color("4e342e"), 0, HORIZONTAL_ALIGNMENT_LEFT); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var d := UI.label(desc, 16, Color("6d4c41"), 0, HORIZONTAL_ALIGNMENT_LEFT); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t); v.add_child(d)
	var b := Button.new(); b.text = btn_text; UI.style_button(b, col, 17)
	b.custom_minimum_size = Vector2(150 if not _portrait else 128, 56)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		if act.call():
			sfx.play("upgrade")
			_burst(b.get_global_rect().get_center(), 8)
			var tw := p.create_tween(); tw.tween_property(p, "modulate:a", 0.0, 0.25); tw.tween_callback(func(): _open(modal_kind))
		else:
			sfx.play("error"))
	h.add_child(b)
	modal_body.add_child(p)
	modal_items.append([b, can])

func _note(text: String, size_ := 18, col := Color("5d4037")) -> Label:
	var l := UI.label(text, size_, col, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_body.add_child(l)
	return l

func _build_managers() -> void:
	modal_title.text = "Managers"
	_note("Managers run a business for you, forever, even while you're away.")
	var shown := 0
	for i in range(e.biz.size()):
		if e.managers[i]: continue
		var b: Dictionary = e.biz[i]
		var ii := i
		_item(i, b.mname, "Runs %s" % b.name, "Hire!\n" + Fmt.money(b.mgr), Color("43a047"),
			func(): return e.owned[ii] > 0 and e.can_hire(ii), func(): return e.hire(ii))
		shown += 1
	if shown == 0: _note("Every business has a manager. Nice!", 22)
	var hired := []
	for i in range(e.biz.size()):
		if e.managers[i]: hired.append(e.biz[i].mname)
	if hired.size() > 0: _note("On payroll: " + ", ".join(hired), 15, Color("8d6e63"))

func _build_upgrades() -> void:
	modal_title.text = "Upgrades"
	_note("Each upgrade triples the profit of a business.")
	var shown := 0
	for j in range(e.upgrades.size()):
		if e.bought[j]: continue
		var u: Dictionary = e.upgrades[j]
		var jj := j
		_item(u.biz if u.biz >= 0 else -1, u.name, u.desc, "Buy!\n" + Fmt.money(u.cost), Color("1e88e5"),
			func(): return e.money >= e.upgrades[jj].cost, func(): return e.buy_upgrade(jj))
		shown += 1
		if shown >= 24: break
	var nb := 0
	for x in e.bought: if x: nb += 1
	_note("%d of %d upgrades owned" % [nb, e.upgrades.size()], 15, Color("8d6e63"))

func _build_pennies() -> void:
	modal_title.text = _pn()
	var ic := BizIcon.new(); ic.kind = -1; ic.custom_minimum_size = Vector2(110, 110); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	modal_body.add_child(ic)
	_note("Wealthy investors love a winner. Cash out your %s empire to collect %s: each one you hold adds +2%% to ALL %s profits, forever." % [Econ.WORLDS[world].title, _pn(), Econ.WORLDS[world].title], 17)
	var info := _note("", 20, Color("4e342e")); info.name = "PennyInfo"
	_fill_penny_info(info)
	var b := Button.new(); b.text = "Cash Out & Restart"; UI.style_button(b, Color("8e24aa"), 22)
	b.custom_minimum_size = Vector2(0, 64)
	b.pressed.connect(_confirm_prestige)
	modal_body.add_child(b)
	modal_items.append([b, func(): return e.claimable_pennies() > 0])
	_note("You keep your " + _pn() + ". Money, businesses, managers and upgrades start over.", 15, Color("8d6e63"))

func _fill_penny_info(l: Label) -> void:
	var c := e.claimable_pennies()
	l.text = "You hold %s %s (+%s%% profit)\nCash out now for +%s more\nNext one at %s lifetime earnings" % [
		Fmt.num(e.pennies), _pn(), Fmt.num(e.pennies * 2.0), Fmt.num(c), Fmt.money(e.earnings_for_next_penny())]

func _confirm_prestige() -> void:
	var c := e.claimable_pennies()
	if c <= 0: return
	_confirm("Cash out?", "Restart %s with %s more %s?\nTotal bonus will be +%s%% profit." % [Econ.WORLDS[world].title, Fmt.num(c), _pn(), Fmt.num((e.pennies + c) * 2.0)], "Cash Out!", func():
		var got := e.prestige()
		_save()
		_close()
		sfx.play("jackpot")
		_toast("+%s %s!" % [Fmt.num(got), _pn()], rows[0])
		_burst(size * 0.5, 20))

func _confirm(title: String, text: String, ok_text: String, ok: Callable) -> void:
	modal_kind = "confirm"
	for c in modal_body.get_children(): c.queue_free()
	modal_items.clear()
	modal_title.text = title
	_note(text, 21, Color("4e342e"))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); modal_body.add_child(h)
	var no := Button.new(); no.text = "Never mind"; UI.style_button(no, Color("757575"), 20)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL; no.custom_minimum_size.y = 60; no.pressed.connect(_close)
	var yes := Button.new(); yes.text = ok_text; UI.style_button(yes, Color("e53935"), 20)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL; yes.custom_minimum_size.y = 60; yes.pressed.connect(ok)
	h.add_child(no); h.add_child(yes)
	modal_root.visible = true
	_layout_modal()

func _build_settings() -> void:
	modal_title.text = "Settings"
	_note("Volume", 20, Color("4e342e"))
	var sl := HSlider.new(); sl.min_value = 0.0; sl.max_value = 1.0; sl.step = 0.05; sl.value = e.settings.volume
	sl.custom_minimum_size = Vector2(0, 40)
	var grab := UI.sb(Color("ff9800"), 14, 3, UI.INK, 0); grab.content_margin_left = 14; grab.content_margin_top = 14
	sl.add_theme_stylebox_override("slider", UI.sb(Color("bcaaa4"), 8, 2, UI.INK, 0))
	sl.add_theme_stylebox_override("grabber_area", UI.sb(Color("ff9800"), 8, 2, UI.INK, 0))
	sl.add_theme_stylebox_override("grabber_area_highlight", UI.sb(Color("ffb74d"), 8, 2, UI.INK, 0))
	var gi := _grabber_icon()
	sl.add_theme_icon_override("grabber", gi); sl.add_theme_icon_override("grabber_highlight", gi)
	sl.value_changed.connect(func(v):
		e.settings.volume = v; sfx.set_volume(v, e.settings.muted); sfx.play("click", 1.0, 0.08))
	modal_body.add_child(sl)
	var mute := Button.new(); mute.toggle_mode = true; mute.button_pressed = e.settings.muted
	mute.text = "Sound: OFF" if e.settings.muted else "Sound: ON"
	UI.style_button(mute, Color("1e88e5"), 20); mute.custom_minimum_size.y = 56
	mute.toggled.connect(func(on):
		e.settings.muted = on; mute.text = "Sound: OFF" if on else "Sound: ON"
		sfx.set_volume(e.settings.volume, on); sfx.play("click"); _save())
	modal_body.add_child(mute)
	var mu := Button.new(); mu.toggle_mode = true; mu.button_pressed = e.settings.music
	mu.text = "Music: ON" if e.settings.music else "Music: OFF"
	UI.style_button(mu, Color("00897b"), 20); mu.custom_minimum_size.y = 56
	mu.toggled.connect(func(on):
		e.settings.music = on; mu.text = "Music: ON" if on else "Music: OFF"; _update_music(); sfx.play("click"); _save())
	modal_body.add_child(mu)
	var ap := Button.new(); ap.toggle_mode = true; ap.button_pressed = e.settings.auto_prestige
	ap.text = "AUTO cash-out: ON" if e.settings.auto_prestige else "AUTO cash-out: OFF"
	UI.style_button(ap, Color("8e24aa"), 20); ap.custom_minimum_size.y = 56
	ap.toggled.connect(func(on):
		e.settings.auto_prestige = on; ap.text = "AUTO cash-out: ON" if on else "AUTO cash-out: OFF"; sfx.play("click"); _save())
	modal_body.add_child(ap)
	_note("AUTO cash-out lets the AUTO player restart for Lucky Pennies when that's the faster way forward.", 14, Color("8d6e63"))
	_note("Lifetime earnings: %s\nPlay time: %s   ·   Cash-outs: %d" % [Fmt.money(e.total_earnings), Fmt.duration(e.play_time), e.resets], 17, Color("6d4c41"))
	var rs := Button.new(); rs.text = "Reset ALL progress"; UI.style_button(rs, Color("e53935"), 20); rs.custom_minimum_size.y = 56
	rs.pressed.connect(func(): _confirm("Reset everything?", "This wipes your save, including Lucky Pennies. No take-backs!", "Wipe it", func():
		_reset_all(); _hinted = false; _save(); _close(); sfx.set_volume(e.settings.volume, e.settings.muted)))
	modal_body.add_child(rs)
	_note("Your game saves itself every few seconds in this browser.\nFont: Lilita One (SIL Open Font License). Art, sounds and music are original and generated for this game.\nMade with Godot Engine (MIT license).", 14, Color("8d6e63"))

func _grabber_icon() -> Texture2D:
	var img := Image.create(30, 30, false, Image.FORMAT_RGBA8)
	for y in range(30):
		for x in range(30):
			var d := Vector2(x - 14.5, y - 14.5).length()
			if d <= 14.5: img.set_pixel(x, y, Color("2b1d0e") if d > 11.5 else Color("ffd54f"))
	return ImageTexture.create_from_image(img)

func _welcome_back(seconds: float) -> void:
	var amt := earth.apply_offline(seconds)
	var mamt := moon.apply_offline(seconds) if moon != null else 0.0
	if (amt <= 0.0 and mamt <= 0.0) or seconds < 20.0: return
	modal_kind = "welcome"
	for c in modal_body.get_children(): c.queue_free()
	modal_items.clear()
	modal_title.text = "Welcome Back!"
	var ic := BizIcon.new(); ic.kind = -1; ic.custom_minimum_size = Vector2(100, 100); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	modal_body.add_child(ic)
	_note("While you were away for %s\nyour managers earned" % Fmt.duration(seconds), 21, Color("4e342e"))
	_note(_earth_money(amt), 34, Color("2e7d32"))
	if mamt > 0.0: _note("+ %s on the Moon" % _moon_money(mamt), 24, Color("3949ab"))
	var ok := Button.new(); ok.text = "Collect!"; UI.style_button(ok, Color("43a047"), 24); ok.custom_minimum_size.y = 62
	ok.pressed.connect(func(): _close(); _burst(size * 0.5, 16))
	modal_body.add_child(ok)
	modal_root.visible = true
	_layout_modal()
	sfx.play("jackpot")
	_save()

# ---------------- save / load ----------------
func _save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("save failed: %s" % FileAccess.get_open_error()); return
	var d := {"v": 4, "world": world, "earth": earth.to_dict()}
	if moon != null: d["moon"] = moon.to_dict()
	f.store_string(JSON.stringify(d))
	f.close()

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH): return
	var txt := FileAccess.get_file_as_string(SAVE_PATH)
	var d = JSON.parse_string(txt)
	var ok := false
	if d is Dictionary and d.has("earth") and d.earth is Dictionary:
		ok = earth.from_dict(d.earth)       # v4+: one block per world
		if ok and d.get("moon") is Dictionary:
			var m := Econ.new("moon")
			if m.from_dict(d.moon): _attach_moon(m)
	elif d is Dictionary:
		ok = earth.from_dict(d)             # v1-v3: the whole file is the Earth economy
	if ok:
		_hinted = earth.total_earnings > 0.0
		if moon != null and str(d.get("world", "earth")) == "moon": call_deferred("_travel", "moon", true)
		var away := Time.get_unix_time_from_system() - earth.last_saved
		print("save loaded; away %.0f s" % away)
		if away > 0.0:
			call_deferred("_welcome_back", away)
	else:
		push_warning("save file unreadable, starting fresh")

func _on_visibility(_args) -> void:
	_save()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if e != null: _save()

func _input(ev: InputEvent) -> void:
	if not sfx.unlocked and ((ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventKey and ev.pressed)):
		sfx.unlocked = true
		_update_music()
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_ESCAPE: if modal_root.visible: _close()
			KEY_B: _cycle_mode()
			KEY_A: _toggle_auto()
			KEY_T: _open("trophies")
			KEY_W: if moon != null: _travel("earth" if world == "moon" else "moon")
			KEY_M:
				e.settings.muted = not e.settings.muted; sfx.set_volume(e.settings.volume, e.settings.muted); _update_music()

# ---------------- AUTO player ----------------
func _toggle_auto() -> void:
	e.settings.auto = not e.settings.auto
	auto.best_penny_rate = 0.0
	sfx.play("upgrade" if e.settings.auto else "click")
	_toast("AUTO is ON - sit back and watch!" if e.settings.auto else "AUTO off", rows[0])
	_save()

func _update_auto_ui() -> void:
	var on: bool = e.settings.auto
	auto_btn.text = "AUTO\nON" if on else "AUTO\nOFF"
	if on:
		if _auto_sty_on == null:
			_auto_sty_on = UI.sb(Color("fdd835"), 16, 3, UI.INK, 4); _auto_sty_on.border_width_bottom = 6
		var g := 0.5 + 0.5 * sin(_t * 6.0)
		_auto_sty_on.bg_color = Color("fbc02d").lerp(Color("fff59d"), g)
		_auto_sty_on.shadow_color = Color(1, 0.95, 0.3, 0.6 + 0.4 * g); _auto_sty_on.shadow_size = int(4 + 8 * g); _auto_sty_on.shadow_offset = Vector2.ZERO
		auto_btn.add_theme_stylebox_override("normal", _auto_sty_on)
		auto_btn.add_theme_stylebox_override("hover", _auto_sty_on)
		auto_l.text = "AUTO: " + auto.status
	else:
		auto_btn.add_theme_stylebox_override("normal", _auto_off_style())
		auto_btn.add_theme_stylebox_override("hover", _auto_off_style())
		auto_l.text = "Tap AUTO and the mascot runs your empire for you."

var _off_sty: StyleBoxFlat
func _auto_off_style() -> StyleBoxFlat:
	if _off_sty == null:
		_off_sty = UI.sb(Color("607d8b"), 16); _off_sty.border_width_bottom = 6
	return _off_sty

func _run_auto(delta: float) -> void:
	# AUTO runs every open world at once; only the world on screen shows the fireworks
	for wn in worlds:
		var taps: Array = autos[wn].tap_all(worlds[wn])
		if worlds[wn] == e:
			for i in taps:
				rows[i].icon.bounce = 1.0
				_hinted = true; rows[0].icon.glow = 0.0
	# sightseeing: with two worlds open, AUTO flies between them every minute so you can watch both
	if moon != null and not modal_root.visible:
		_tour_t += delta
		if _tour_t > 60.0:
			_tour_t = 0.0
			_travel("earth" if world == "moon" else "moon")
	_auto_t += delta
	if _auto_t < 0.3: return
	_auto_t = 0.0
	for wn in worlds:
		var w: Econ = worlds[wn]
		if w != e:
			for d in autos[wn].decide(w):
				if d.kind == "prestige":
					_toast("AUTO cashed out on %s: +%s %s" % [Econ.WORLDS[wn].title, Fmt.num(d.n), Econ.WORLDS[wn].penny], rows[0])
					_save()
			continue
		var before: Array = e.owned.duplicate()
		var done: Array = auto.decide(e)
		var rebuild := false
		for d in done:
			match d.kind:
				"biz":
					var i: int = d.i
					rows[i].pulse()
					UI._tw(rows[i].buy, 0.9, 0.05); rows[i].buy.create_tween().tween_property(rows[i].buy, "scale", Vector2.ONE, 0.25).set_delay(0.06).set_trans(Tween.TRANS_BACK)
					sfx.play("buy", 1.0 + randf() * 0.15, 0.12)
					_burst(rows[i].buy.get_global_rect().get_center(), 2, fx_rows)
				"mgr":
					_toast("AUTO hired %s!" % e.biz[d.i].mname, rows[d.i]); sfx.play("upgrade", 1.0, 0.3)
					_flash(menu_btns.managers); rebuild = rebuild or modal_kind == "managers"
				"up":
					_toast("AUTO bought %s" % e.upgrades[d.i].name, rows[0]); sfx.play("upgrade", 1.1, 0.3)
					_flash(menu_btns.upgrades); rebuild = rebuild or modal_kind == "upgrades"
				"prestige":
					sfx.play("jackpot"); _burst(size * 0.5, 24)
					_toast("AUTO cashed out: +%s %s!" % [Fmt.num(d.n), _pn()], rows[0])
					_say("Fresh start, richer than ever!")
					_flash(menu_btns.pennies)
					_save()
					return
		for i in range(e.biz.size()):
			if before[i] == 0 and e.owned[i] > 0:
				_toast("%s is open for business!" % e.biz[i].name, rows[i]); sfx.play("upgrade", 1.0, 0.3)
			for m in Econ.SPEED_MILESTONES + Econ.PROFIT_MILESTONES:
				if before[i] < m and e.owned[i] >= m:
					_toast("%d %s: %s!" % [m, e.biz[i].name, "speed x2" if m in Econ.SPEED_MILESTONES else "profit x2"], rows[i])
		if rebuild and modal_root.visible: _open(modal_kind)

func _flash(b: Control) -> void:
	var tw := b.create_tween()
	tw.tween_property(b, "modulate", Color(1.8, 1.8, 1.2), 0.08)
	tw.tween_property(b, "modulate", Color.WHITE, 0.35)

# ---------------- events: golden bags, trophies, daily gift, celebrations ----------------
func _events(delta: float) -> void:
	# golden money bag
	if _bag == null or not is_instance_valid(_bag):
		_bag = null
		if e.total_earnings > 50.0: _bag_t -= delta
		if _bag_t <= 0.0:
			_bag_t = randf_range(45.0, 110.0)
			_spawn_bag()
	elif e.settings.auto and _bag.t > 1.3 and not _bag.done:
		_bag.catch()
	_check_t += delta
	if _check_t < 0.5: return
	_check_t = 0.0
	for t in earth.check_trophies():
		_new_trophies += 1
		sfx.play("upgrade", 1.25, 0.2)
		_toast("Trophy: %s!  (+3%% profit)" % t.name, rows[0])
		_say(["Look at that shiny trophy!", "Another one for the cabinet!", "Ooh, polished!", "Splendid, simply splendid!"].pick_random())
		_flash(menu_btns.trophies)
	var ps := earth.total_per_second()
	if ps > float(e.stats.best_income): e.stats.best_income = ps
	if moon == null and earth.total_earnings >= Econ.MOON_UNLOCK: _unlock_moon()
	# number milestone celebrations: first million, billion, trillion, ...
	if earth.total_earnings >= 1e6:
		var tier := int(floor(log(earth.total_earnings) / log(10.0) / 3.0 + 1e-9))
		if tier > int(e.stats.celebrated):
			e.stats.celebrated = tier
			_celebrate(tier)
	# daily gift (only once the player has been around for a minute)
	var now := Time.get_unix_time_from_system()
	if not modal_root.visible and earth.play_time > 60.0 and earth.daily_available(now):
		_open_daily()
	if modal_root.visible and e.settings.auto and modal_kind in ["daily", "welcome"]:
		_daily_auto_t += 0.5
		if _daily_auto_t > 3.0:
			_daily_auto_t = 0.0
			if modal_kind == "daily": _collect_daily()
			else:
				_close(); _burst(size * 0.5, 16)
	else:
		_daily_auto_t = 0.0

func _spawn_bag() -> void:
	var b := MoneyBag.new()
	add_child(b)
	move_child(b, fx.get_index())
	var sr := scroll.get_global_rect()
	var from_left := randf() < 0.5
	b.vx = (sr.size.x + 80) / 9.0 * (1.0 if from_left else -1.0)
	b.life = 9.5
	b.y0 = randf_range(sr.position.y + 30, sr.end.y - 110)
	b.position = Vector2(sr.position.x - 70 if from_left else sr.end.x, b.y0)
	b.caught.connect(func(): _on_bag(b))
	_bag = b
	sfx.play("ding", 1.6)

func _on_bag(b: Control) -> void:
	var c := b.get_global_rect().get_center()
	var frenzy := e.managed_per_second() > 0.0 and randf() < 0.4
	var amt := e.bag_reward("frenzy" if frenzy else "cash")
	sfx.play("jackpot")
	_burst(c, 14)
	if frenzy:
		_toast("FRENZY! x7 profits for 30 seconds!", rows[0])
		_say("Frenzy! Make it rain!")
		_confetti(30)
	else:
		_toast("Money bag: +%s!" % Fmt.money(amt), rows[0])
		_say(["Cha-ching!", "A lucky bag!", "Finders keepers!"].pick_random())

func _celebrate(tier: int) -> void:
	var name_: String = Fmt.NAMES[tier - 2] if tier - 2 < Fmt.NAMES.size() else "zillion"
	sfx.play("jackpot"); sfx.play("upgrade", 0.8)
	_confetti(70)
	_say("A %s dollars! I need a bigger hat!" % name_)
	var l := UI.label("YOU MADE A %s!" % name_.to_upper(), 46 if not _portrait else 34, Color("ffeb3b"), 12)
	l.size = Vector2(size.x, 80); fx.add_child(l)
	l.position = Vector2(0, size.y * 0.38); l.pivot_offset = l.size * 0.5; l.scale = Vector2(0.2, 0.2)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2(1.1, 1.1), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "rotation", 0.05, 0.25); tw.tween_property(l, "rotation", -0.05, 0.25); tw.tween_property(l, "rotation", 0.0, 0.2)
	tw.tween_interval(1.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)
	var m: BizIcon = mini_mascot if _portrait else mascot
	m.pivot_offset = m.size * 0.5
	var mt := m.create_tween()
	mt.tween_property(m, "rotation", TAU, 0.7).set_trans(Tween.TRANS_BACK)
	mt.tween_callback(func(): m.rotation = 0.0)

func _confetti(n: int) -> void:
	if fx.get_child_count() > 160: return
	var cols := [Color("ef5350"), Color("ffca28"), Color("66bb6a"), Color("42a5f5"), Color("ab47bc"), Color("ffffff")]
	for k in range(n):
		var c := Confetti.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.col = cols.pick_random(); c.spin = randf_range(-8, 8)
		fx.add_child(c)
		c.position = Vector2(randf() * size.x, -10.0 - randf() * 60.0)
		c.vel = Vector2(randf_range(-80, 80), randf_range(60, 260))

func _mascot_bounce() -> void:
	var m: BizIcon = mini_mascot if _portrait else mascot
	m.bounce = 1.0

var _say_tw: Tween
func _say(text: String) -> void:
	_mascot_bounce()
	var m: BizIcon = mini_mascot if _portrait else mascot
	bubble.text = text
	var bw := 200.0 if _portrait else 176.0
	bubble.custom_minimum_size = Vector2(bw, 0)
	bubble.size = Vector2(bw, 0)
	var r := m.get_global_rect()
	if _portrait: bubble.position = Vector2(r.position.x + 30, r.end.y + 40)
	else: bubble.position = Vector2(7, r.end.y - 4)   # under the mascot, clear of the money counter
	bubble.visible = true; bubble.modulate.a = 1.0
	if _say_tw: _say_tw.kill()
	_say_tw = bubble.create_tween()
	_say_tw.tween_interval(2.6)
	_say_tw.tween_property(bubble, "modulate:a", 0.0, 0.4)
	_say_tw.tween_callback(func(): bubble.visible = false)

func _update_music() -> void:
	var want: bool = e.settings.music and sfx.unlocked and not e.settings.muted
	music.volume_db = linear_to_db(maxf(0.0001, 0.45 * float(e.settings.volume)))
	if want and not music.playing: music.play()
	elif not want and music.playing: music.stop()

func _open_daily() -> void:
	modal_kind = "daily"
	for c in modal_body.get_children(): c.queue_free()
	modal_items.clear()
	modal_title.text = "Daily Gift!"
	var now := Time.get_unix_time_from_system()
	var streak := (int(e.stats.daily_streak) + 1) if e.stats.last_daily == Econ.day_key(now - 86400.0) else 1
	var ic := BizIcon.new(); ic.kind = -1; ic.custom_minimum_size = Vector2(90, 90); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	modal_body.add_child(ic)
	_note("Mr. Buckley has a present for you! Come back every day for a bigger gift.", 19, Color("4e342e"))
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 6)
	modal_body.add_child(h)
	for d in range(1, 8):
		var on := d <= mini(streak, 7)
		var l := UI.label("Day\n%d" % d, 15, Color.WHITE if on else Color("8d6e63"), 3 if on else 0)
		l.custom_minimum_size = Vector2(56 if not _portrait else 46, 56)
		l.add_theme_stylebox_override("normal", UI.sb(Color("43a047") if d == mini(streak, 7) else (Color("81c784") if on else Color("efebe9")), 10, 2, UI.INK, 0))
		h.add_child(l)
	_note("Day %d: %d minutes of Earth profits (paid in $)%s" % [streak, 5 * mini(streak, 7), " + a 60 s FRENZY!" if streak >= 7 else ""], 20, Color("2e7d32"))
	var ok := Button.new(); ok.text = "Collect!"; UI.style_button(ok, Color("43a047"), 24); ok.custom_minimum_size.y = 62
	ok.pressed.connect(_collect_daily)
	modal_body.add_child(ok)
	modal_root.visible = true
	_layout_modal()
	sfx.play("upgrade")

func _collect_daily() -> void:
	var g := earth.claim_daily(Time.get_unix_time_from_system())   # always Earth dollars, whatever world is on screen
	_close()
	if g.is_empty(): return
	sfx.play("jackpot")
	_confetti(40); _burst(size * 0.5, 16)
	_toast("Daily gift: +%s on Earth (day %d)" % [_earth_money(g.amount), g.streak], rows[0])
	_say("See you tomorrow, partner!")
	_save()

func _build_trophies() -> void:
	modal_title.text = "Trophies & Stats"
	_new_trophies = 0
	var got := e.trophies.size(); var all := e.trophy_list.size()
	_note("%d of %d trophies  ·  +%d%% profit to everything" % [got, all, int(round(got * Econ.TROPHY_BONUS * 100.0))], 21, Color("4e342e"))
	var st := e.stats
	_note("Lifetime earnings: %s\nBest income: %s/sec\nPlay time: %s   ·   Cash-outs: %d\nMoney bags caught: %d   ·   Frenzies: %d\nDaily gifts: %d   ·   Streak: %d day%s\nLucky Pennies: %s%s" % [
		_earth_money(earth.total_earnings), _earth_money(float(st.best_income)), Fmt.duration(earth.play_time), earth.resets,
		int(st.bags), int(st.frenzies), int(st.dailies), int(st.daily_streak), "" if int(st.daily_streak) == 1 else "s", Fmt.num(earth.pennies),
		"" if moon == null else "\nMoon lifetime: %s   ·   Moon Rocks: %s" % [_moon_money(moon.total_earnings), Fmt.num(moon.pennies)]], 17, Color("6d4c41"))
	var gr := GridContainer.new(); gr.columns = 2 if not _portrait else 1
	gr.add_theme_constant_override("h_separation", 8); gr.add_theme_constant_override("v_separation", 8)
	modal_body.add_child(gr)
	var lst := e.trophy_list.duplicate()
	lst.sort_custom(func(a, b):
		var da := e.trophies.has(a.id); var db := e.trophies.has(b.id)
		if da != db: return da
		return minf(1.0, e.trophy_value(a) / a.n) > minf(1.0, e.trophy_value(b) / b.n))
	var cw := (modal_body.custom_minimum_size.x - 10.0) / gr.columns
	for t in lst:
		var done := e.trophies.has(t.id)
		var p := PanelContainer.new(); p.custom_minimum_size = Vector2(cw, 0)
		p.add_theme_stylebox_override("panel", UI.sb(Color("fff3c4") if done else Color("eeeeee"), 12, 3, UI.INK if done else Color("bdbdbd"), 0))
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); p.add_child(v)
		var tl := UI.label(t.name, 17, Color("e65100") if done else Color("757575"), 0, HORIZONTAL_ALIGNMENT_LEFT)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var frac := minf(1.0, e.trophy_value(t) / t.n)
		var dl := UI.label(t.desc + ("  - DONE!" if done else "  (%d%%)" % int(frac * 100.0)), 14, Color("6d4c41"), 0, HORIZONTAL_ALIGNMENT_LEFT)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(tl); v.add_child(dl)
		gr.add_child(p)

# ---------------- worlds ----------------
func _pn() -> String:
	return Econ.WORLDS[world].penny

func _earth_money(v: float) -> String:
	var old := Fmt.sym; Fmt.sym = "$"; var t := Fmt.money(v); Fmt.sym = old; return t

func _moon_money(v: float) -> String:
	var old := Fmt.sym; Fmt.sym = "M$"; var t := Fmt.money(v); Fmt.sym = old; return t

## the Moon shares settings, stats and the trophy cabinet with Earth
func _attach_moon(m: Econ) -> void:
	moon = m
	m.settings = earth.settings; m.stats = earth.stats
	m.trophies = earth.trophies; m.trophy_list = earth.trophy_list
	earth.other = m
	worlds["moon"] = m
	autos["moon"] = AutoPlayer.new()
	menu_btns.travel.visible = true
	_layout()

func _unlock_moon() -> void:
	var m := Econ.new("moon"); m.money = Econ.MOON_START_GRANT
	_attach_moon(m)
	badges.travel.visible = true
	sfx.play("jackpot"); _confetti(80)
	_say("The Moon is open for business! Fly me there!")
	_toast("NEW WORLD: THE MOON! Tap 'Moon' to fly there", rows[0])
	_save()
	if e.settings.auto:
		_tour_t = 0.0
		get_tree().create_timer(3.0).timeout.connect(func(): if world == "earth": _travel("moon"))

func _travel(to: String, quiet := false) -> void:
	if not worlds.has(to): return
	if modal_root.visible: _close()
	world = to
	e = worlds[to]
	auto = autos[to]
	badges.travel.visible = false
	var wd: Dictionary = Econ.WORLDS[to]
	Fmt.sym = wd.sym
	for i in range(rows.size()):
		rows[i].icon.kind = i + int(wd.kind_offset)
		rows[i].icon.queue_redraw()
	_pending.clear()
	bg.moon = to == "moon"
	mascot.helmet = to == "moon"; mini_mascot.helmet = to == "moon"
	mascot.queue_redraw(); mini_mascot.queue_redraw()
	title_l.text = "BOOMTOWN\nTYCOON" if to == "earth" else "BOOMTOWN\nMOON BASE"
	menu_btns.travel.text = "Earth" if to == "moon" else "Moon"
	var ts := UI.sb(Color("2e7d32") if to == "earth" else Color("283593"), 0, 0, UI.INK, 0); ts.border_width_bottom = 5
	top.add_theme_stylebox_override("panel", ts)
	scroll.scroll_vertical = 0
	if not quiet:
		sfx.play("upgrade", 0.8)
		_say("Next stop: the Moon!" if to == "moon" else "Home sweet home!")
		_toast("Welcome to %s!" % ("the Moon" if to == "moon" else "Earth"), rows[0])
	_refresh_all()

func _reset_all() -> void:
	earth = Econ.new(); e = earth; moon = null
	worlds = {"earth": earth}
	auto = AutoPlayer.new(); autos = {"earth": auto}
	menu_btns.travel.visible = false
	_travel("earth", true)
	_layout()

## something worth flying over for: a manager, an upgrade, or a business you don't own yet that you can afford
func _has_affordable(w: Econ) -> bool:
	for i in range(w.biz.size()):
		if w.owned[i] > 0 and w.can_hire(i): return true
		if w.owned[i] == 0 and w.money >= w.cost_for(i, 1): return true
	for j in range(w.upgrades.size()):
		if not w.bought[j] and w.money >= w.upgrades[j].cost: return true
	return false
