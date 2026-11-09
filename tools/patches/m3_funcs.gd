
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
	_attach_moon(Econ.new("moon"))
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
