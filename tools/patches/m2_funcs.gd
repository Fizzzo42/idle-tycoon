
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
	for t in e.check_trophies():
		_new_trophies += 1
		sfx.play("upgrade", 1.25, 0.2)
		_toast("Trophy: %s!  (+3%% profit)" % t.name, rows[0])
		_say(["Look at that shiny trophy!", "Another one for the cabinet!", "Ooh, polished!", "Splendid, simply splendid!"].pick_random())
		_flash(menu_btns.trophies)
	var ps := e.total_per_second()
	if ps > float(e.stats.best_income): e.stats.best_income = ps
	# number milestone celebrations: first million, billion, trillion, ...
	if e.total_earnings >= 1e6:
		var tier := int(floor(log(e.total_earnings) / log(10.0) / 3.0 + 1e-9))
		if tier > int(e.stats.celebrated):
			e.stats.celebrated = tier
			_celebrate(tier)
	# daily gift (only once the player has been around for a minute)
	var now := Time.get_unix_time_from_system()
	if not modal_root.visible and e.play_time > 60.0 and e.daily_available(now):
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
	bubble.custom_minimum_size = Vector2(200, 0)
	bubble.size = Vector2(200, 0)
	var r := m.get_global_rect()
	if _portrait: bubble.position = Vector2(r.position.x + 30, r.end.y + 40)
	else: bubble.position = Vector2(r.end.x - 40, r.position.y + 4)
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
	_note("Day %d: %d minutes of profits%s" % [streak, 5 * mini(streak, 7), " + a 60 s FRENZY!" if streak >= 7 else ""], 20, Color("2e7d32"))
	var ok := Button.new(); ok.text = "Collect!"; UI.style_button(ok, Color("43a047"), 24); ok.custom_minimum_size.y = 62
	ok.pressed.connect(_collect_daily)
	modal_body.add_child(ok)
	modal_root.visible = true
	_layout_modal()
	sfx.play("upgrade")

func _collect_daily() -> void:
	var g := e.claim_daily(Time.get_unix_time_from_system())
	_close()
	if g.is_empty(): return
	sfx.play("jackpot")
	_confetti(40); _burst(size * 0.5, 16)
	_toast("Daily gift: +%s (day %d)" % [Fmt.money(g.amount), g.streak], rows[0])
	_say("See you tomorrow, partner!")
	_save()

func _build_trophies() -> void:
	modal_title.text = "Trophies & Stats"
	_new_trophies = 0
	var got := e.trophies.size(); var all := e.trophy_list.size()
	_note("%d of %d trophies  ·  +%d%% profit to everything" % [got, all, int(round(got * Econ.TROPHY_BONUS * 100.0))], 21, Color("4e342e"))
	var st := e.stats
	_note("Lifetime earnings: %s\nBest income: %s/sec\nPlay time: %s   ·   Cash-outs: %d\nMoney bags caught: %d   ·   Frenzies: %d\nDaily gifts: %d   ·   Streak: %d day%s\nLucky Pennies: %s" % [
		Fmt.money(e.total_earnings), Fmt.money(float(st.best_income)), Fmt.duration(e.play_time), e.resets,
		int(st.bags), int(st.frenzies), int(st.dailies), int(st.daily_streak), "" if int(st.daily_streak) == 1 else "s", Fmt.num(e.pennies)], 17, Color("6d4c41"))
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
