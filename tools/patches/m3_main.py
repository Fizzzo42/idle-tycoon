import re
p='game/main.gd'; s=open(p).read()
def rep(a,b,cnt=1):
    global s
    assert a in s, a[:80]; s=s.replace(a,b,cnt)
rep("var e := Econ.new()\nvar auto := AutoPlayer.new()\n","""var e := Econ.new()
var auto := AutoPlayer.new()
var earth: Econ = e                 # Earth economy: owns settings, stats and the trophy cabinet
var moon: Econ = null               # created when the Moon opens
var worlds := {"earth": e}
var autos := {"earth": auto}
var world := "earth"
var _tour_t := 0.0
""")
# Bg moon theme
rep("""class Bg extends Control:
	var t := 0.0""","""class Bg extends Control:
	var t := 0.0
	var moon := false""")
rep("""		var top_c := Color("56c1e6"); var bot := Color("2a7bb0")""","""		var top_c := Color("56c1e6"); var bot := Color("2a7bb0")
		if moon: top_c = Color("1a1446"); bot = Color("3b2f73")""")
rep("""		# faint dollar-sign dots
		var f := get_theme_default_font()""","""		if moon:
			var rng := RandomNumberGenerator.new(); rng.seed = 7
			for k in range(90):
				var p := Vector2(rng.randf() * size.x, rng.randf() * size.y)
				var tw := 0.5 + 0.5 * sin(t * (1.0 + rng.randf() * 2.0) + k)
				draw_circle(p, 1.0 + rng.randf() * 1.6, Color(1, 1, 0.9, 0.25 + 0.6 * tw))
			draw_circle(Vector2(size.x - 120, size.y - 90), 70, Color(0.35, 0.6, 1.0, 0.25))
			draw_circle(Vector2(size.x - 120, size.y - 90), 56, Color(0.3, 0.55, 0.95, 0.35))
			return
		# faint dollar-sign dots
		var f := get_theme_default_font()""")
# tick all worlds
rep("""		for c in e.tick(minf(delta, 0.5)):
			_on_complete(c[0], c[1])""","""		for wn in worlds:
			var w: Econ = worlds[wn]
			var comp := w.tick(minf(delta, 0.5))
			if w == e:
				for c in comp: _on_complete(c[0], c[1])""")
# penny names
rep("""	if e.pennies > 0: t += "   ·   %s Lucky Pennies (+%s%%)" % [""","""	if e.pennies > 0: t += "   ·   %s %s (+%s%%)" % [Fmt.num(e.pennies), _pn(), """)
rep("""Fmt.num(e.pennies), Fmt.num(e.pennies * Econ.PENNY_BONUS * 100.0)]""","""Fmt.num(e.pennies * Econ.PENNY_BONUS * 100.0)]""")
rep("""	modal_title.text = "Lucky Pennies\"""","""	modal_title.text = _pn()""")
rep("""	_note("Wealthy investors love a winner. Cash out your empire to collect Lucky Pennies: every penny you hold adds +2% to ALL profits, forever.", 17)""","""	_note("Wealthy investors love a winner. Cash out your %s empire to collect %s: each one you hold adds +2%% to ALL %s profits, forever." % [Econ.WORLDS[world].title, _pn(), Econ.WORLDS[world].title], 17)""")
rep("""	_note("You keep your Lucky Pennies. Money,""","""	_note("You keep your " + _pn() + ". Money,""")
rep("""	l.text = "You hold %s pennies (+%s%% profit)\\nCash out now for +%s new pennies\\nNext penny at %s lifetime earnings" % [
		Fmt.num(e.pennies),""","""	l.text = "You hold %s %s (+%s%% profit)\\nCash out now for +%s more\\nNext one at %s lifetime earnings" % [
		Fmt.num(e.pennies), _pn(),""")
rep("""	_confirm("Cash out?", "Restart with %s more Lucky Pennies?\\nTotal bonus will be +%s%% profit." % [Fmt.num(c), Fmt.num""","""	_confirm("Cash out?", "Restart %s with %s more %s?\\nTotal bonus will be +%s%% profit." % [Econ.WORLDS[world].title, Fmt.num(c), _pn(), Fmt.num""")
rep("""		_toast("+%s Lucky Pennies!" % Fmt.num(got), rows[0])""","""		_toast("+%s %s!" % [Fmt.num(got), _pn()], rows[0])""")
rep("""		e = Econ.new(); _hinted = false; _save(); _close(); sfx.set_volume(e.settings.volume, e.settings.muted)))""","""		_reset_all(); _hinted = false; _save(); _close(); sfx.set_volume(e.settings.volume, e.settings.muted)))""")
rep("""	for t in e.check_trophies():""","""	for t in earth.check_trophies():""")
rep("""	var ps := e.total_per_second()
	if ps > float(e.stats.best_income): e.stats.best_income = ps""","""	var ps := earth.total_per_second()
	if ps > float(e.stats.best_income): e.stats.best_income = ps
	if moon == null and earth.total_earnings >= Econ.MOON_UNLOCK: _unlock_moon()""")
rep("""	if e.total_earnings >= 1e6:
		var tier := int(floor(log(e.total_earnings)""","""	if earth.total_earnings >= 1e6:
		var tier := int(floor(log(earth.total_earnings)""")
rep("""		Fmt.money(e.total_earnings), Fmt.money(float(st.best_income)), Fmt.duration(e.play_time), e.resets,""","""		_earth_money(earth.total_earnings), _earth_money(float(st.best_income)), Fmt.duration(earth.play_time), earth.resets,""")
rep("""Daily gifts: %d   ·   Streak: %d day%s\\nLucky Pennies: %s" % [""","""Daily gifts: %d   ·   Streak: %d day%s\\nLucky Pennies: %s%s" % [""")
rep("""int(st.daily_streak) == 1 else "s", Fmt.num(e.pennies)], 17""","""int(st.daily_streak) == 1 else "s", Fmt.num(earth.pennies),
		"" if moon == null else "\\nMoon lifetime: %s   ·   Moon Rocks: %s" % [_moon_money(moon.total_earnings), Fmt.num(moon.pennies)]], 17""")
# menu travel button
rep("""["trophies", "Trophies", Color("f9a825")], ["settings", "Settings", Color("757575")]]:""","""["trophies", "Trophies", Color("f9a825")], ["travel", "Moon", Color("3949ab")], ["settings", "Settings", Color("757575")]]:""")
rep("""		menu.position = Vector2(14, 214); menu.size = Vector2(sw - 28, 5 * 62)""","""		menu.position = Vector2(14, 208); menu.size = Vector2(sw - 28, (6 if moon != null else 5) * 62)""")
rep("""		"trophies": _build_trophies()""","""		"trophies": _build_trophies()
		"travel":
			_travel("earth" if world == "moon" else "moon"); return""")
# welcome back: all worlds
rep("""	var amt := e.apply_offline(seconds)
	if amt <= 0.0 or seconds < 20.0: return""","""	var amt := earth.apply_offline(seconds)
	var mamt := moon.apply_offline(seconds) if moon != null else 0.0
	if (amt <= 0.0 and mamt <= 0.0) or seconds < 20.0: return""")
rep("""	_note(Fmt.money(amt), 34, Color("2e7d32"))""","""	_note(_earth_money(amt), 34, Color("2e7d32"))
	if mamt > 0.0: _note("+ %s on the Moon" % _moon_money(mamt), 24, Color("3949ab"))""")
# save/load
rep("""	f.store_string(JSON.stringify(e.to_dict()))""","""	var d := {"v": 4, "world": world, "earth": earth.to_dict()}
	if moon != null: d["moon"] = moon.to_dict()
	f.store_string(JSON.stringify(d))""")
rep("""	if d is Dictionary and e.from_dict(d):
		_hinted = e.total_earnings > 0.0
		var away := Time.get_unix_time_from_system() - e.last_saved""","""	var ok := false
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
		var away := Time.get_unix_time_from_system() - earth.last_saved""")
rep('''"music": music.playing}''','''"music": music.playing, "world": world, "moon": moon != null, "moon_owned": moon.owned if moon != null else []}''')
# replace _run_auto
i=s.index("func _run_auto(delta: float) -> void:"); j=s.index("func _flash(b: Control) -> void:")
s=s[:i]+open('/workspace/idle-tycoon/tools/patches/m3_auto.gd').read()+"\n"+s[j:]
s+=open('/workspace/idle-tycoon/tools/patches/m3_funcs.gd').read()
open(p,'w').write(s)
print("ok")
