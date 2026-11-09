p='game/main.gd'; s=open(p).read()
def rep(a,b):
    global s
    assert a in s, a[:60]; s=s.replace(a,b,1)
rep("	if not modal_root.visible and e.play_time > 60.0 and e.daily_available(now):","	if not modal_root.visible and earth.play_time > 60.0 and earth.daily_available(now):")
rep('_note("Day %d: %d minutes of profits%s"','_note("Day %d: %d minutes of Earth profits (paid in $)%s"')
rep("	var g := e.claim_daily(Time.get_unix_time_from_system())","	var g := earth.claim_daily(Time.get_unix_time_from_system())   # always Earth dollars, whatever world is on screen")
rep('	_toast("Daily gift: +%s (day %d)" % [Fmt.money(g.amount), g.streak], rows[0])','	_toast("Daily gift: +%s on Earth (day %d)" % [_earth_money(g.amount), g.streak], rows[0])')
rep("	_attach_moon(Econ.new(\"moon\"))\n","	var m := Econ.new(\"moon\"); m.money = Econ.MOON_START_GRANT\n	_attach_moon(m)\n")
rep("""		badges.pennies.visible = e.claimable_pennies() >= maxf(1.0, e.pennies)  # worth at least doubling""","""		badges.pennies.visible = e.claimable_pennies() >= maxf(1.0, e.pennies)  # worth at least doubling
		if moon != null:
			var o: Econ = earth if world == "moon" else moon
			badges.travel.visible = _has_affordable(o)""")
rep("""	if e.pennies > 0: t += "   ·   %s %s (+%s%%)\"""","""	if world == "moon" and e.link_mult > 1.0: t += "   ·   Earth Link x%.1f" % e.link_mult
	if e.pennies > 0: t += "   ·   %s %s (+%s%%)\"""")
rep("""		for wn in worlds:
			var w: Econ = worlds[wn]""","""		if moon != null: moon.link_mult = Econ.moon_link(earth.pennies)
		for wn in worlds:
			var w: Econ = worlds[wn]""")
s+='''
## something worth flying over for: a manager, an upgrade, or a business you don't own yet that you can afford
func _has_affordable(w: Econ) -> bool:
	for i in range(w.biz.size()):
		if w.owned[i] > 0 and w.can_hire(i): return true
		if w.owned[i] == 0 and w.money >= w.cost_for(i, 1): return true
	for j in range(w.upgrades.size()):
		if not w.bought[j] and w.money >= w.upgrades[j].cost: return true
	return false
'''
open(p,'w').write(s)
print("applied")
