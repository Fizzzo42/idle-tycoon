extends SceneTree
# godot --headless --path . -s tests/econ_test.gd
func _init() -> void:
	var fails := 0
	var e := Econ.new()
	# formatting
	for pair in [[0.0, "$0"], [1.5, "$1.50"], [1234.0, "$1,234"], [999999.0, "$999,999"], [1.5e6, "$1.500 million"], [2.25e15, "$2.250 quadrillion"], [1e18, "$1.000 quintillion"]]:
		var got := Fmt.money(pair[0])
		if got != pair[1]: print("FMT FAIL ", pair, " got ", got); fails += 1
	# lemonade click
	assert(e.start(0))
	var c := e.tick(0.6)
	if c.size() != 1 or absf(e.money - 1.5) > 1e-9: print("click fail ", c, e.money); fails += 1
	# buy & cost growth
	e.money = 1000.0
	var n := e.buy(0)
	if n != 1 or e.owned[0] != 2: print("buy fail"); fails += 1
	e.settings.buy_mode = 3
	var m := e.max_affordable(0)
	if e.cost_for(0, m) > e.money or e.cost_for(0, m + 1) <= e.money: print("max fail"); fails += 1
	e.buy(0)
	# milestone speed
	e.owned[0] = 25
	if absf(e.cycle_time(0) - 0.25) > 1e-9: print("milestone fail"); fails += 1
	# managers + many cycles in one tick
	e.money = 1e9; e.hire(0); var before := e.money
	e.tick(1.0)
	var expect := e.revenue(0) * 4.0
	if absf(e.money - before - expect) > 1e-6: print("manager fail ", e.money - before, " ", expect); fails += 1
	# offline
	var off := e.apply_offline(100.0)
	if absf(off - e.per_second(0) * 100.0) > 1e-3: print("offline fail"); fails += 1
	# save round trip through JSON
	e.buy_upgrade(0); e.pennies = 3
	var txt := JSON.stringify(e.to_dict())
	var e2 := Econ.new()
	e2.from_dict(JSON.parse_string(txt))
	if e2.owned != e.owned or e2.bought != e.bought or e2.pennies != 3 or absf(e2.money - e.money) > 1e-3 or e2.managers != e.managers:
		print("save fail"); fails += 1
	# prestige
	e.total_earnings = 1e12
	var cl := e.claimable_pennies()
	var got_p := e.prestige()
	if got_p != cl or cl != 928 or e.owned[0] != 1 or e.money != 0.0 or e.pennies != 931: print("prestige fail ", cl, " ", e.pennies); fails += 1
	if e.claimable_pennies() != 0: print("claim after fail"); fails += 1
	# garbage save
	var e3 := Econ.new()
	if e3.from_dict({"bogus": 1}): print("garbage accepted"); fails += 1
	# v1 save migration: trophies awarded from existing progress, defaults for new fields
	var v1 := {"v": 1, "money": 5.0, "total": 2.0e9, "owned": [60, 30, 0, 0, 0, 0, 0, 0, 0, 0], "managers": [true, false, false, false, false, false, false, false, false, false], "settings": {"volume": 0.5}}
	var mg := Econ.new()
	if not mg.from_dict(v1): fails += 1; print("FAIL v1 load")
	if not (mg.trophies.has("own0_50") and mg.trophies.has("earn_9") and not mg.trophies.has("own0_100")): fails += 1; print("FAIL v1 trophies ", mg.trophies.keys())
	if mg.stats.bags != 0 or mg.frenzy != 0.0 or mg.settings.auto: fails += 1; print("FAIL v1 defaults")
	var rt := Econ.new(); rt.from_dict(JSON.parse_string(JSON.stringify(mg.to_dict())))
	if rt.trophies.size() != mg.trophies.size() or rt.owned != mg.owned: fails += 1; print("FAIL v2 roundtrip")
	# frenzy x7 and offline ignores it
	var ff := Econ.new(); ff.owned[0] = 10; ff.managers[0] = true
	var base := ff.per_second(0); ff.bag_reward("frenzy")
	if absf(ff.per_second(0) / base - Econ.FRENZY_MULT) > 1e-6: fails += 1; print("FAIL frenzy")
	if absf(ff.apply_offline(100.0) - base * 100.0) > 1e-6 or ff.frenzy != 0.0: fails += 1; print("FAIL offline frenzy")
	# daily gift streak
	var dd := Econ.new(); var t0 := 1.8e9
	var g1 := dd.claim_daily(t0); var g2 := dd.claim_daily(t0 + 60.0); var g3 := dd.claim_daily(t0 + 86400.0)
	if g1.streak != 1 or not g2.is_empty() or g3.streak != 2: fails += 1; print("FAIL daily ", g1, g2, g3)
	var g4 := dd.claim_daily(t0 + 86400.0 * 4)
	if g4.streak != 1: fails += 1; print("FAIL daily reset")
	# v1 index-based upgrade save maps to the same upgrade names
	var oldn := Econ._v1_upgrade_names()
	var v1u := {"v": 1, "owned": [1, 0, 0, 0, 0, 0, 0, 0, 0, 0], "bought": []}
	for j in range(oldn.size()): v1u.bought.append(j in [0, 3, 40, 109])
	var mu := Econ.new(); mu.from_dict(v1u)
	var want := [oldn[0], oldn[3], oldn[40], oldn[109]]; want.sort()
	var gotn := mu.bought_names(); gotn.sort()
	if gotn != want: fails += 1; print("FAIL upgrade migration ", gotn, want)
	# moon world
	var ea := Econ.new(); var mo := Econ.new("moon")
	if mo.biz[0].name != "Moon Cheese Mine" or not mo.upgrades[0].name.ends_with("Cheese Drills"): print("moon data fail"); fails += 1
	if mo.trophy_list.size() != 0: print("moon should not own trophies"); fails += 1
	mo.settings = ea.settings; mo.stats = ea.stats; mo.trophies = ea.trophies; mo.trophy_list = ea.trophy_list; ea.other = mo
	var nt := ea.check_trophies().size()
	mo.money = 1e7; for k in range(30): mo.buy(0)
	mo.total_earnings = 2e6
	var got_m := ea.check_trophies()
	var ids := []; for t in got_m: ids.append(t.id)
	if not ("moon0_25" in ids and "moon_earn_6" in ids): print("moon trophy fail ", ids); fails += 1
	if mo.global_mult() != ea.global_mult(): print("shared trophy bonus fail"); fails += 1
	var md := Econ.new("moon"); md.from_dict(JSON.parse_string(JSON.stringify(mo.to_dict())))
	if md.owned[0] != mo.owned[0] or md.world != "moon": print("moon roundtrip fail"); fails += 1
	if Econ.moon_link(0) != 1.0 or Econ.moon_link(999) < 1.7 or Econ.moon_link(999) > 1.8: print("moon link fail"); fails += 1
	var lk := Econ.new("moon"); var lg1 := lk.global_mult(); lk.link_mult = 2.0
	if absf(lk.global_mult() - 2.0 * lg1) > 1e-9: print("link mult fail"); fails += 1
	print("ECON TESTS FAILS: ", fails)
	quit(fails)
