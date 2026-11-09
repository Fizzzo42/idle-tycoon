extends SceneTree
# Compares the AUTO player with the earlier greedy test player over 2 simulated hours.
# godot --headless --path . -s tests/auto_sim.gd
const DT := 0.25
const T_END := 7200.0
const MARKS := [300, 600, 1200, 1800, 3600, 5400, 7200]

func baseline() -> void:
	var e := Econ.new(); var t := 0.0; var marks := MARKS.duplicate()
	var tap_cd := []; for i in range(10): tap_cd.append(0.0)
	while t < T_END:
		for i in range(10):
			if e.owned[i] > 0 and not e.managers[i] and not e.running[i]:
				tap_cd[i] -= DT
				if tap_cd[i] <= 0.0: e.start(i); tap_cd[i] = e.cycle_time(i) * 0.6 + 0.3
		e.tick(DT)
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
				var nxt := e.next_milestone(i); var v := c / maxf(gain, 1e-12)
				if nxt > 0 and nxt - e.owned[i] <= 2: v *= 0.4
				if e.owned[i] == 0: v *= 0.6
				if v < best_v: best_v = v; best = i
			if best >= 0 and e.cost_for(best, 1) <= e.money:
				e.settings.buy_mode = 0; e.buy(best); did = true
			if not did: break
		t += DT
		if marks.size() > 0 and t >= marks[0]: marks.pop_front(); report("BASE", t, e, 0)

func auto(prestige: bool) -> void:
	var e := Econ.new(); e.settings.auto_prestige = prestige
	var a := AutoPlayer.new(); var t := 0.0; var marks := MARKS.duplicate()
	var actions := 0; var prestiges := 0; var dec_t := 0.0; var max_ms := 0
	var last_buy := 0.0
	while t < T_END:
		a.tap_all(e)
		e.tick(DT)
		# golden bags every ~77 s, AUTO catches them; trophies + daily gift like the game does
		if fmod(t, 77.0) < DT and e.total_earnings > 50.0: e.bag_reward("frenzy" if (e.managed_per_second() > 0.0 and int(t) % 5 < 2) else "cash")
		if fmod(t, 0.5) < DT: e.check_trophies()
		dec_t += DT
		if dec_t >= 0.25:
			dec_t = 0.0
			var t0 := Time.get_ticks_usec()
			var done := a.decide(e)
			max_ms = maxi(max_ms, int((Time.get_ticks_usec() - t0) / 1000))
			actions += done.size()
			if done.size() > 0: last_buy = t
			for d in done:
				if d.kind == "prestige":
					prestiges += 1
					print("   [AUTO] t=%ds cash-out +%s pennies (now %s)" % [int(t), Fmt.num(d.n), Fmt.num(e.pennies)])
		if t - last_buy > 900.0:
			print("STALL? no action for 15 min at t=%d: %s" % [int(t), a.status]); last_buy = t
		t += DT
		if marks.size() > 0 and t >= marks[0]: marks.pop_front(); report("AUTO" + ("+P" if prestige else ""), t, e, actions)
	print("trophies %d/%d, bags %d" % [e.trophies.size(), e.trophy_list.size(), e.stats.bags])
	print("AUTO%s: %d actions, %d cash-outs, slowest decision %d ms, status: %s" % ["+P" if prestige else "", actions, prestiges, max_ms, a.status])

func report(tag: String, t: float, e: Econ, actions: int) -> void:
	var nm := 0; for m in e.managers: nm += int(m)
	var nb := 0; for b in e.bought: nb += int(b)
	var ps := 0.0; for i in range(10): ps += e.per_second(i)
	print("%-7s t=%5ds lifetime=%-22s income=%-20s/s pennies=%s(+%s claimable) owned=%s mgr=%d ups=%d" % [tag, int(t), Fmt.money(e.total_earnings), Fmt.money(ps), Fmt.num(e.pennies), Fmt.num(e.claimable_pennies()), str(e.owned), nm, nb])

func _init() -> void:
	baseline()
	auto(false)
	auto(true)
	quit()
