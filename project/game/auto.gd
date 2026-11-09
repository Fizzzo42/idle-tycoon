class_name AutoPlayer
extends RefCounted
## The AUTO player. Pure logic on Econ (no nodes) so the headless sim uses the exact same code.
##
## Strategy (every decision tick):
##  1. Value every action by how much it raises income per second ("gain"):
##     - buying 1, 10, or exactly-enough-to-reach-the-next-milestone units of each business
##       (milestones double speed/profit, so a bundle up to 25/50/100/... is often the best deal),
##     - every upcoming x3 upgrade (business-specific or ALL profits),
##     - managers (turn tap-only income into passive income that also earns offline).
##     Unmanaged businesses only earn while someone taps them, so their income is counted at
##     UNMANAGED_VALUE (60%). That makes managers worth buying early.
##  2. Score = time to afford (at current income) + payback time (cost / gain). Lowest wins.
##     If the winner is affordable, buy it and repeat; otherwise SAVE UP for it. While saving,
##     it still grabs affordable buys that pay for themselves in under half the remaining wait
##     (they make the target arrive sooner, not later).
##  3. Tap every unmanaged business whenever it is idle.
##  4. Cash out for Lucky Pennies (if auto cash-out is on) when the run has lasted 3+ min and
##     either the new pennies would TRIPLE the profit bonus multiplier, or they would raise it
##     by 1.5x+ while the average penny gain per minute of this run has passed its peak
##     (dropped below 92% of the best seen), i.e. progress is slowing down.

const UNMANAGED_VALUE := 0.6
const MAX_ACTIONS_PER_TICK := 60
const MIN_RUN_FOR_PRESTIGE := 180.0

var status := ""            # human readable "Auto: ..." line
var target := {}            # current best action
var best_penny_rate := 0.0

var _g := 1.0
var _bm: Array = []
var _ps: Array = []

func _snapshot(e: Econ) -> void:
	_g = e.global_mult()
	_bm.resize(e.biz.size()); _ps.resize(e.biz.size())
	for i in range(e.biz.size()):
		_bm[i] = e.biz_mult(i)
		_ps[i] = 0.0 if e.owned[i] <= 0 else e.biz[i].rev * e.owned[i] * _bm[i] * _g / e.cycle_time(i)

func _eff(e: Econ, i: int) -> float:
	return 1.0 if e.managers[i] else UNMANAGED_VALUE

func value_income(e: Econ) -> float:
	var s := 0.0
	for i in range(e.biz.size()): s += _ps[i] * _eff(e, i)
	return s

func _biz_gain(e: Econ, i: int, n: int) -> float:
	var o: int = e.owned[i]; var o2 := o + n
	var b: Dictionary = e.biz[i]
	var bm2: float = _bm[i] * pow(2.0, Econ.profit_level_for(o2) - Econ.profit_level_for(o))
	var ct2: float = b.time / pow(2.0, Econ.speed_level_for(o2))
	var ps2: float = b.rev * o2 * bm2 * _g / ct2
	return (ps2 - _ps[i]) * _eff(e, i)

## all candidate actions: {kind, i, n, cost, gain, label}
func candidates(e: Econ) -> Array:
	var out := []
	var total := value_income(e)
	for i in range(e.biz.size()):
		var ns := [1, 10]
		var nxt := e.next_milestone(i)
		if nxt > 0 and nxt - e.owned[i] > 1: ns.append(nxt - e.owned[i])
		for n in ns:
			var g := _biz_gain(e, i, n)
			if g > 0.0:
				out.append({"kind": "biz", "i": i, "n": n, "cost": e.cost_for(i, n), "gain": g,
					"label": "%d %s" % [n, e.biz[i].name]})
		if e.owned[i] > 0 and not e.managers[i]:
			out.append({"kind": "mgr", "i": i, "n": 1, "cost": float(e.biz[i].mgr), "gain": maxf(_ps[i] * (1.0 - UNMANAGED_VALUE), 1e-9),
				"label": "manager %s" % e.biz[i].mname})
	var seen := 0
	for j in range(e.upgrades.size()):
		if e.bought[j]: continue
		seen += 1
		if seen > 14: break
		var u: Dictionary = e.upgrades[j]
		var g := 0.0
		if u.biz < 0: g = total * (u.mult - 1.0)
		else: g = _ps[u.biz] * _eff(e, u.biz) * (u.mult - 1.0)
		if g > 0.0:
			out.append({"kind": "up", "i": j, "n": 1, "cost": float(u.cost), "gain": g, "label": "upgrade %s" % u.name})
	return out

func best(e: Econ) -> Dictionary:
	_snapshot(e)
	var rate := maxf(value_income(e), 1e-9)
	var bestc := {}; var best_s := INF
	for c in candidates(e):
		var wait := maxf(0.0, c.cost - e.money) / rate
		var s: float = wait + c.cost / c.gain
		if s < best_s: best_s = s; bestc = c
	if not bestc.is_empty():
		bestc["wait"] = maxf(0.0, bestc.cost - e.money) / rate
	return bestc

func _best_filler(e: Econ, wait: float) -> Dictionary:
	var bestc := {}; var best_p := wait * 0.5
	for c in candidates(e):
		if c.cost > e.money: continue
		var pb: float = c.cost / c.gain
		if pb < best_p: best_p = pb; bestc = c
	return bestc

func execute(e: Econ, c: Dictionary) -> bool:
	match c.kind:
		"biz":
			var cost := e.cost_for(c.i, c.n)
			if cost > e.money * 1.0000001: return false
			e.money = maxf(0.0, e.money - cost); e.owned[c.i] += c.n
			return true
		"mgr": return e.hire(c.i)
		"up": return e.buy_upgrade(c.i)
	return false

## tap idle unmanaged businesses; returns indices tapped
func tap_all(e: Econ) -> Array:
	var out := []
	for i in range(e.biz.size()):
		if e.start(i): out.append(i)
	return out

## one decision tick: returns list of executed actions (+ {"kind":"prestige","n":pennies})
func decide(e: Econ) -> Array:
	var done := []
	for _k in range(MAX_ACTIONS_PER_TICK):
		var c := best(e)
		target = c
		if c.is_empty(): status = "thinking..."; break
		if c.wait > 0.0:
			# while saving: an affordable buy that pays for itself before the target is
			# affordable only speeds things up, so take it
			var filler := _best_filler(e, c.wait)
			if not filler.is_empty() and execute(e, filler):
				done.append(filler)
				status = "bought %s" % filler.label
				continue
			status = "saving for %s (%s)" % [c.label, Fmt.clock(c.wait)]
			break
		if not execute(e, c): break
		done.append(c)
		status = "bought %s" % c.label
	if e.settings.get("auto_prestige", true) and should_prestige(e):
		var got := e.prestige()
		best_penny_rate = 0.0
		done.append({"kind": "prestige", "n": got, "label": "cash-out"})
		status = "cashed out for %s Lucky Pennies" % Fmt.num(got)
	return done

func penny_multiplier_gain(e: Econ) -> float:
	var p := float(e.pennies); var c := float(e.claimable_pennies())
	return (1.0 + Econ.PENNY_BONUS * (p + c)) / (1.0 + Econ.PENNY_BONUS * p)

func should_prestige(e: Econ) -> bool:
	if e.run_time < MIN_RUN_FOR_PRESTIGE: return false
	var c := e.claimable_pennies()
	if c <= 0: return false
	var rate := c / e.run_time
	best_penny_rate = maxf(best_penny_rate, rate)
	var r := penny_multiplier_gain(e)
	if r >= 3.0: return true
	return r >= 1.5 and rate < best_penny_rate * 0.92
