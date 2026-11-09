extends SceneTree
## AUTO playing a fresh Moon (shared trophy cabinet with an Earth econ) for 2 hours of game time.
func _init() -> void:
	var ea := Econ.new(); var mo := Econ.new("moon")
	mo.settings = ea.settings; mo.stats = ea.stats; mo.trophies = ea.trophies; mo.trophy_list = ea.trophy_list; ea.other = mo
	mo.settings.auto_prestige = true
	var ep := float(OS.get_environment("EARTH_PENNIES")) if OS.get_environment("EARTH_PENNIES") != "" else 0.0
	if OS.get_environment("BOOST") == "1":
		mo.money = Econ.MOON_START_GRANT; mo.link_mult = Econ.moon_link(ep)
	print("MOON boost=%s link=x%.2f grant=%s" % [OS.get_environment("BOOST"), mo.link_mult, mo.money])
	var ap := AutoPlayer.new()
	var t := 0.0; var slow := 0; var nact := 0; var cash := 0
	var marks := [600, 1800, 3600, 7200]
	while t < 7200.0:
		for k in range(3):
			ap.tap_all(mo); mo.tick(0.1); t += 0.1
		var t0 := Time.get_ticks_usec()
		var d := ap.decide(mo)
		slow = maxi(slow, Time.get_ticks_usec() - t0)
		nact += d.size()
		for x in d: if x.kind == "prestige": cash += 1
		if int(t * 10) % 50 == 0: ea.check_trophies()
		for m in marks:
			if absf(t - m) < 0.05:
				print("MOON t=%d money=%s owned=%s rocks=%s cashouts=%d status=%s" % [m, Fmt.money(mo.money), str(mo.owned), Fmt.num(mo.pennies), cash, ap.status])
	print("MOON actions=%d slowest=%dus trophies=%d" % [nact, slow, ea.trophies.size()])
	quit()
