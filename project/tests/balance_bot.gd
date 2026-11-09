extends SceneTree
# Greedy "player" over the real Econ: taps unmanaged businesses (assumes ~60% uptime), buys best value.
# godot --headless --path . -s tests/balance_bot.gd
func _init() -> void:
	var e := Econ.new()
	var dt := 0.25
	var t := 0.0
	var marks := [60, 180, 300, 600, 900, 1200, 1800, 2700, 3600, 5400]
	var tap_cd := []
	for i in range(10): tap_cd.append(0.0)
	while t < 5400.0:
		for i in range(10):
			if e.owned[i] > 0 and not e.managers[i] and not e.running[i]:
				tap_cd[i] -= dt
				if tap_cd[i] <= 0.0:
					e.start(i); tap_cd[i] = e.cycle_time(i) * 0.6 + 0.3
		e.tick(dt)
		# buy loop
		for _k in range(50):
			var did := false
			for i in range(10):
				if e.owned[i] > 0 and e.can_hire(i): e.hire(i); did = true
			for j in range(e.upgrades.size()):
				if not e.bought[j] and e.money >= e.upgrades[j].cost: e.buy_upgrade(j); did = true
			var best := -1; var best_v := INF
			for i in range(10):
				var c := e.cost_for(i, 1)
				var gain: float = e.biz[i].rev * e.biz_mult(i) / e.cycle_time(i)
				var nxt := e.next_milestone(i)
				var v := c / maxf(gain, 1e-12)
				if nxt > 0 and nxt - e.owned[i] <= 2: v *= 0.4
				if e.owned[i] == 0: v *= 0.6
				if v < best_v: best_v = v; best = i
			if best >= 0 and e.cost_for(best, 1) <= e.money:
				e.settings.buy_mode = 0; e.buy(best); did = true
			if not did: break
		t += dt
		if marks.size() > 0 and t >= marks[0]:
			marks.pop_front()
			var nm := 0; for m in e.managers: nm += int(m)
			var nb := 0; for b in e.bought: nb += int(b)
			print("t=%5ds money/s(managed)=%s total=%s owned=%s mgrs=%d ups=%d pennies_if_cashout=%s" % [int(t), Fmt.money(e.managed_per_second()), Fmt.money(e.total_earnings), str(e.owned), nm, nb, e.claimable_pennies()])
	quit()
