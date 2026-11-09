class_name Econ
extends RefCounted
## Pure game economy + save data (no nodes), so it can be tested headless.

const SAVE_VERSION := 3   # v2: trophies, stats, frenzy, daily gift; v3: upgrades saved by name, pennies as float
# name, base cost, cost growth, cycle seconds, revenue per unit per cycle, manager cost, manager name, colour
const EARTH := [
	{"name": "Lemon Squeeze Stand", "cost": 3.5, "k": 1.07, "time": 0.5, "rev": 1.5, "mgr": 250.0, "mname": "Sunny Sue", "col": Color("ffd23f")},
	{"name": "Paper Route", "cost": 45.0, "k": 1.15, "time": 2.5, "rev": 45.0, "mgr": 4000.0, "mname": "Inky Ike", "col": Color("e8e4d8")},
	{"name": "Bubble Car Wash", "cost": 650.0, "k": 1.14, "time": 5.0, "rev": 450.0, "mgr": 30000.0, "mname": "Suds McGee", "col": Color("4fc3f7")},
	{"name": "Rocket Pizza", "cost": 8000.0, "k": 1.13, "time": 10.0, "rev": 3800.0, "mgr": 2.0e5, "mname": "Pepperoni Pete", "col": Color("ff7043")},
	{"name": "Donut Diner", "cost": 95000.0, "k": 1.12, "time": 20.0, "rev": 45000.0, "mgr": 1.0e6, "mname": "Glazed Gladys", "col": Color("f48fb1")},
	{"name": "Tuna Trawler", "cost": 1.15e6, "k": 1.11, "time": 60.0, "rev": 4.2e5, "mgr": 8.0e6, "mname": "Captain Gill", "col": Color("26a69a")},
	{"name": "Strike Lanes", "cost": 1.4e7, "k": 1.10, "time": 240.0, "rev": 5.2e6, "mgr": 8.0e7, "mname": "Ten-Pin Tina", "col": Color("ab47bc")},
	{"name": "Starlite Drive-In", "cost": 1.7e8, "k": 1.09, "time": 900.0, "rev": 5.5e7, "mgr": 5.0e8, "mname": "Reel Ray", "col": Color("5c6bc0")},
	{"name": "Piggy Bank & Trust", "cost": 2.0e9, "k": 1.08, "time": 3600.0, "rev": 7.2e8, "mgr": 8.0e9, "mname": "Penny Pincher Paul", "col": Color("66bb6a")},
	{"name": "Gusher Oil Co.", "cost": 2.5e10, "k": 1.07, "time": 14400.0, "rev": 1.9e10, "mgr": 1.0e11, "mname": "Big Tex Barrel", "col": Color("424242")},
]
const MOON := [
	{"name": "Moon Cheese Mine", "cost": 5.0, "k": 1.07, "time": 1.0, "rev": 2.5, "mgr": 600.0, "mname": "Gouda Gary", "col": Color("ffe082")},
	{"name": "Crater Golf", "cost": 80.0, "k": 1.15, "time": 3.0, "rev": 60.0, "mgr": 9000.0, "mname": "Hole-in-One Hana", "col": Color("aed581")},
	{"name": "Low-G Bounce House", "cost": 1200.0, "k": 1.14, "time": 6.0, "rev": 600.0, "mgr": 7.0e4, "mname": "Boing Bella", "col": Color("f06292")},
	{"name": "Astro Ice Cream", "cost": 15000.0, "k": 1.13, "time": 12.0, "rev": 5000.0, "mgr": 5.0e5, "mname": "Freeze-Dried Fred", "col": Color("80deea")},
	{"name": "Helium Balloon Co.", "cost": 2.0e5, "k": 1.12, "time": 24.0, "rev": 6.0e4, "mgr": 3.0e6, "mname": "Floaty Flo", "col": Color("ce93d8")},
	{"name": "Rover Rentals", "cost": 2.5e6, "k": 1.11, "time": 70.0, "rev": 5.5e5, "mgr": 2.5e7, "mname": "Rusty Rover", "col": Color("ffab40")},
	{"name": "Lunar Lodge", "cost": 3.0e7, "k": 1.10, "time": 280.0, "rev": 6.5e6, "mgr": 2.5e8, "mname": "Moonbeam Mabel", "col": Color("9fa8da")},
	{"name": "Satellite TV", "cost": 4.0e8, "k": 1.09, "time": 1000.0, "rev": 7.0e7, "mgr": 1.5e9, "mname": "Static Stan", "col": Color("4db6ac")},
	{"name": "Crater Bank", "cost": 5.0e9, "k": 1.08, "time": 4000.0, "rev": 9.0e8, "mgr": 2.5e10, "mname": "Crater Cash Carl", "col": Color("fff176")},
	{"name": "Rocket Shipyard", "cost": 6.0e10, "k": 1.07, "time": 16000.0, "rev": 2.2e10, "mgr": 3.0e11, "mname": "Launchpad Lou", "col": Color("ef5350")},
]
## per-world flavour; kind_offset picks the icon drawings
const WORLDS := {
	"earth": {"title": "Earth", "sym": "$", "cash": "dollars", "penny": "Lucky Pennies", "penny1": "Lucky Penny", "kind_offset": 0,
		"nouns": ["Lemons", "Bicycles", "Sponges", "Ovens", "Sprinkles", "Nets", "Bowling Balls", "Projectors", "Vaults", "Drills"],
		"all": ["Booming Economy", "Ticker-Tape Parade", "Golden Age", "Moon Boom", "Bull Market", "Galactic Market", "Rocket Stocks", "Infinite Dividends", "Cosmic Capital", "Big Bang Bonus"]},
	"moon": {"title": "Moon", "sym": "M$", "cash": "Moon Bucks", "penny": "Moon Rocks", "penny1": "Moon Rock", "kind_offset": 10,
		"nouns": ["Cheese Drills", "Golf Clubs", "Springs", "Cones", "Balloons", "Moon Tires", "Pillows", "Dishes", "Vaults", "Boosters"],
		"all": ["Low-Gravity Boom", "Crater Parade", "Silver Age", "Earthrise Rally", "Lunar Bull Market", "Tidal Profits", "Orbit Stocks", "Dark Side Dividends", "Lunar Capital", "Full Moon Bonus"]},
}
const MOON_UNLOCK := 1.0e12   # Earth lifetime earnings that open the Moon
const MOON_START_GRANT := 1000.0  # M$ handed over when the Moon opens
var link_mult := 1.0          # Moon only: "Earth Link" profit bonus from Earth's Lucky Pennies (set every frame by main)

## Earth's Lucky Pennies give the Moon a gentle head start: x1 with none, ~x1.75 at 1,000, ~x2.25 at 100,000
static func moon_link(earth_pennies: float) -> float:
	return 1.0 + 0.25 * log(1.0 + maxf(0.0, earth_pennies)) / log(10.0)
const SPEED_MILESTONES := [25, 50, 100, 200, 300, 400]      # each halves the cycle time
const PROFIT_MILESTONES := [500, 600, 700, 800, 900, 1000]  # each doubles profit
const PENNY_BONUS := 0.02                                    # +2% profit per Lucky Penny
const PENNY_SCALE := 1.0e10                                  # pennies = K*(lifetime/scale)^EXP
const PENNY_K := 200.0
const PENNY_EXP := 1.0 / 3.0   # cube root (was sqrt in v1/v2): keeps cash-out growth from running away
const OFFLINE_CAP := 30.0 * 86400.0
const TIER_ADJ := ["Shiny", "Deluxe", "Atomic", "Jet-Powered", "Golden", "Space-Age", "Turbo", "Diamond", "Galactic", "Cosmic"]
const TIER_NOUN := ["Lemons", "Bicycles", "Sponges", "Ovens", "Sprinkles", "Nets", "Bowling Balls", "Projectors", "Vaults", "Drills"]
const ALL_NAMES := ["Booming Economy", "Ticker-Tape Parade", "Golden Age", "Moon Boom", "Bull Market", "Galactic Market", "Rocket Stocks", "Infinite Dividends", "Cosmic Capital", "Big Bang Bonus"]

const TROPHY_BONUS := 0.03     # each trophy: +3% ALL profits, forever (kept on cash-out)
const FRENZY_MULT := 7.0
const OWN_LEVELS := [25, 50, 100, 200, 300, 400, 500, 1000]
const OWN_TITLES := ["Regular", "Fan", "Big Shot", "Tycoon", "Mogul", "Baron", "Legend", "Myth"]
var trophy_list: Array = []    # {id, name, desc, kind, i, n}
var trophies := {}             # id -> true
var stats := {"taps": 0, "bags": 0, "frenzies": 0, "best_income": 0.0, "daily_streak": 0, "last_daily": "", "celebrated": 1, "dailies": 0}
var frenzy := 0.0              # seconds of x7 profit left
var world := "earth"
var biz: Array = EARTH
var other: Econ = null        # the Earth economy keeps a link to the Moon (for Moon trophies)
var upgrades: Array = []   # {name, desc, cost, biz (-1 = all), mult}

# state
var money := 0.0
var run_earnings := 0.0       # earned since last reset
var total_earnings := 0.0     # all-time (drives Lucky Pennies)
var pennies := 0.0            # active pennies (float: can get astronomically large)
var pennies_claimed := 0.0    # pennies ever claimed (pennies = claimed)
var owned: Array = []
var progress: Array = []
var running: Array = []
var managers: Array = []
var bought: Array = []
var resets := 0
var play_time := 0.0
var settings := {"volume": 0.8, "muted": false, "buy_mode": 0, "auto": false, "auto_prestige": true, "music": true}
var run_time := 0.0          # seconds since last cash-out
var last_saved := 0.0

func _init(w := "earth") -> void:
	world = w
	biz = MOON if w == "moon" else EARTH
	var wd: Dictionary = WORLDS[w]
	for tier in range(10):
		var base := upgrade_tier_base(tier)
		for i in range(biz.size()):
			upgrades.append({"name": "%s %s" % [TIER_ADJ[tier], wd.nouns[i]], "desc": "%s profit x3" % biz[i].name,
				"cost": base * pow(2.4, i), "biz": i, "mult": 3.0})
		upgrades.append({"name": wd.all[tier], "desc": "ALL profits x3", "cost": base * pow(2.4, 10) * 2.0, "biz": -1, "mult": 3.0})
	upgrades.sort_custom(func(a, b): return a.cost < b.cost)
	_build_trophies()
	new_game()

func new_game() -> void:
	money = 0.0
	run_earnings = 0.0
	run_time = 0.0
	owned = []; progress = []; running = []; managers = []
	for i in range(biz.size()):
		owned.append(1 if i == 0 else 0)
		progress.append(0.0); running.append(false); managers.append(false)
	bought = []
	for u in upgrades:
		bought.append(false)

# ---------- derived values ----------
func speed_level(i: int) -> int:
	return speed_level_for(owned[i])

static func speed_level_for(count: int) -> int:
	var n := 0
	for m in SPEED_MILESTONES:
		if count >= m: n += 1
	return n

static func profit_level_for(count: int) -> int:
	var n := 0
	for m in PROFIT_MILESTONES:
		if count >= m: n += 1
	return n

func next_milestone(i: int) -> int:
	for m in SPEED_MILESTONES + PROFIT_MILESTONES:
		if owned[i] < m: return m
	return -1

func prev_milestone(i: int) -> int:
	var p := 0
	for m in SPEED_MILESTONES + PROFIT_MILESTONES:
		if owned[i] >= m: p = m
	return p

func cycle_time(i: int) -> float:
	return biz[i].time / pow(2.0, speed_level(i))

func global_mult() -> float:
	var g := (1.0 + PENNY_BONUS * pennies) * (1.0 + TROPHY_BONUS * trophies.size()) * link_mult
	if frenzy > 0.0: g *= FRENZY_MULT
	for j in range(upgrades.size()):
		if bought[j] and upgrades[j].biz == -1: g *= upgrades[j].mult
	return g

func biz_mult(i: int) -> float:
	var m := 1.0
	for j in range(upgrades.size()):
		if bought[j] and upgrades[j].biz == i: m *= upgrades[j].mult
	for pm in PROFIT_MILESTONES:
		if owned[i] >= pm: m *= 2.0
	return m

func revenue(i: int) -> float:  # per cycle
	return biz[i].rev * owned[i] * biz_mult(i) * global_mult()

func per_second(i: int) -> float:
	if owned[i] <= 0: return 0.0
	return revenue(i) / cycle_time(i)

func managed_per_second() -> float:
	var s := 0.0
	for i in range(biz.size()):
		if managers[i]: s += per_second(i)
	return s

func cost_for(i: int, n: int) -> float:
	var b: Dictionary = biz[i]
	var first: float = b.cost * pow(b.k, owned[i])
	return first * (pow(b.k, n) - 1.0) / (b.k - 1.0)

func max_affordable(i: int) -> int:
	var b: Dictionary = biz[i]
	var first: float = b.cost * pow(b.k, owned[i])
	if money < first: return 0
	var n := int(floor(log(money * (b.k - 1.0) / first + 1.0) / log(b.k)))
	while n > 0 and cost_for(i, n) > money * 1.0000001: n -= 1
	return n

## amount the buy button will purchase for the current buy mode (always >= 1 for display)
func buy_amount(i: int) -> int:
	match int(settings.buy_mode):
		0: return 1
		1: return 10
		2: return 100
		_:
			return maxi(1, max_affordable(i))

func buy(i: int) -> int:
	var n := buy_amount(i)
	var c := cost_for(i, n)
	if c > money * 1.0000001: return 0
	money = maxf(0.0, money - c)
	owned[i] += n
	return n

func can_hire(i: int) -> bool:
	return not managers[i] and money >= biz[i].mgr

func hire(i: int) -> bool:
	if not can_hire(i): return false
	money -= biz[i].mgr
	managers[i] = true
	return true

func buy_upgrade(j: int) -> bool:
	if bought[j] or money < upgrades[j].cost: return false
	money -= upgrades[j].cost
	bought[j] = true
	return true

func start(i: int) -> bool:
	if owned[i] <= 0 or running[i] or managers[i]: return false
	running[i] = true
	return true

func earn(v: float) -> void:
	money += v; run_earnings += v; total_earnings += v

## advance time; returns Array of [biz, amount] completions
func tick(dt: float) -> Array:
	play_time += dt
	run_time += dt
	if frenzy > 0.0: frenzy = maxf(0.0, frenzy - dt)
	var out := []
	for i in range(biz.size()):
		if owned[i] <= 0: continue
		if not (running[i] or managers[i]): continue
		progress[i] += dt / cycle_time(i)
		if progress[i] >= 1.0:
			var n := 1.0
			if managers[i]:
				n = floor(progress[i])
				progress[i] -= n
			else:
				progress[i] = 0.0
				running[i] = false
			var amt := revenue(i) * n
			earn(amt)
			out.append([i, amt])
	return out

## earnings for time away (managed businesses only); applies them and returns the amount
func apply_offline(seconds: float) -> float:
	seconds = clampf(seconds, 0.0, OFFLINE_CAP)
	var fz := frenzy; frenzy = 0.0   # Frenzy only counts while you watch
	var amt := managed_per_second() * seconds
	frenzy = maxf(0.0, fz - seconds)
	if amt > 0.0: earn(amt)
	# unmanaged running jobs finish once
	for i in range(biz.size()):
		if running[i] and not managers[i]:
			progress[i] += seconds / cycle_time(i)
	return amt

# ---------- Lucky Pennies (prestige) ----------
func pennies_total_for(earnings: float) -> float:
	return floor(PENNY_K * pow(maxf(0.0, earnings) / PENNY_SCALE, PENNY_EXP))

func claimable_pennies() -> float:
	return maxf(0.0, pennies_total_for(total_earnings) - pennies_claimed)

func earnings_for_next_penny() -> float:
	var target := pennies_claimed + claimable_pennies() + 1
	return pow(target / PENNY_K, 1.0 / PENNY_EXP) * PENNY_SCALE

func prestige() -> float:
	var c := claimable_pennies()
	pennies += c
	pennies_claimed += c
	resets += 1
	new_game()
	return c

# ---------- save / load ----------
func to_dict() -> Dictionary:
	return {"v": SAVE_VERSION, "money": money, "run": run_earnings, "total": total_earnings, "pennies": pennies,
		"claimed": pennies_claimed, "owned": owned, "progress": progress, "running": running, "managers": managers,
		"bought_names": bought_names(), "resets": resets, "trophies": trophies.keys(), "stats": stats, "frenzy": frenzy, "play_time": play_time, "run_time": run_time, "settings": settings,
		"saved_at": Time.get_unix_time_from_system()}

func from_dict(d: Dictionary) -> bool:
	if not d.has("v") or not d.has("owned"): return false
	var n := biz.size()
	money = _num(d.get("money", 0.0)); run_earnings = _num(d.get("run", 0.0)); total_earnings = _num(d.get("total", 0.0))
	pennies = floor(maxf(0.0, _num(d.get("pennies", 0)))); pennies_claimed = maxf(pennies, floor(_num(d.get("claimed", pennies))))
	resets = int(_num(d.get("resets", 0))); play_time = _num(d.get("play_time", 0.0)); run_time = _num(d.get("run_time", 0.0))
	for i in range(n):
		owned[i] = maxi(0, int(_arr(d, "owned", i, owned[i])))
		progress[i] = clampf(float(_arr(d, "progress", i, 0.0)), 0.0, 1.0e9)
		running[i] = bool(_arr(d, "running", i, false))
		managers[i] = bool(_arr(d, "managers", i, false))
	for j in range(bought.size()): bought[j] = false
	var names = d.get("bought_names", null)
	if not (names is Array):
		# v1/v2 saves stored upgrades by index in the old cost order -> translate to names
		names = []
		var old := _v1_upgrade_names()
		for j in range(old.size()):
			if bool(_arr(d, "bought", j, false)): names.append(old[j])
	var idx := {}
	for j in range(upgrades.size()): idx[upgrades[j].name] = j
	for nm in names:
		if nm is String and idx.has(nm): bought[idx[nm]] = true
	var s = d.get("settings", {})
	if s is Dictionary:
		settings.volume = clampf(_num(s.get("volume", 0.8)), 0.0, 1.0)
		settings.muted = bool(s.get("muted", false))
		settings.buy_mode = clampi(int(_num(s.get("buy_mode", 0))), 0, 3)
		settings.auto = bool(s.get("auto", false))
		settings.auto_prestige = bool(s.get("auto_prestige", true))
		settings.music = bool(s.get("music", true))
	# v2 fields (absent in v1 saves -> defaults)
	trophies.clear()
	var tl = d.get("trophies", [])
	if tl is Array:
		var valid := {}
		for t in trophy_list: valid[t.id] = true
		for id in tl:
			if id is String and valid.has(id): trophies[id] = true
	var st = d.get("stats", {})
	if st is Dictionary:
		for k in ["taps", "bags", "frenzies", "daily_streak", "celebrated", "dailies"]:
			stats[k] = int(_num(st.get(k, stats[k])))
		stats.best_income = _num(st.get("best_income", 0.0))
		stats.last_daily = str(st.get("last_daily", "")) if st.get("last_daily", "") is String else ""
	frenzy = clampf(_num(d.get("frenzy", 0.0)), 0.0, 600.0)
	if int(_num(d.get("v", 1))) < 2:
		check_trophies()   # migrate: award trophies already earned in a v1 save
	last_saved = _num(d.get("saved_at", 0.0))
	return true

func _num(v) -> float:
	if v is float or v is int:
		var f := float(v)
		return 0.0 if (is_nan(f) or is_inf(f)) else f
	return 0.0

func _arr(d: Dictionary, key: String, i: int, def):
	var a = d.get(key, [])
	if a is Array and i < a.size(): return a[i]
	return def

# ---------- trophies ----------
func _build_trophies() -> void:
	trophy_list.clear()
	if world != "earth": return   # one shared trophy cabinet, owned by the Earth economy
	for i in range(biz.size()):
		for k in range(OWN_LEVELS.size()):
			trophy_list.append({"id": "own%d_%d" % [i, OWN_LEVELS[k]], "name": "%s %s" % [biz[i].name, OWN_TITLES[k]],
				"desc": "Own %d %s" % [OWN_LEVELS[k], biz[i].name], "kind": "own", "i": i, "n": OWN_LEVELS[k]})
	for n in [1, 10, 25, 50, 100, 200, 300, 400]:
		trophy_list.append({"id": "all_%d" % n, "name": "Boomtown x%d" % n, "desc": "Own %d of EVERY business" % n, "kind": "all", "i": -1, "n": n})
	var en := ["First Million", "Billionaire", "Trillionaire", "Quadrillionaire", "Quintillionaire", "Sextillionaire",
		"Septillionaire", "Octillionaire", "Nonillionaire", "Decillionaire", "Undecillionaire", "Duodecillionaire"]
	for k in range(en.size()):
		trophy_list.append({"id": "earn_%d" % (6 + 3 * k), "name": en[k], "desc": "Earn %s in total" % Fmt.money(pow(10.0, 6 + 3 * k)), "kind": "earn", "i": -1, "n": pow(10.0, 6 + 3 * k)})
	for n in [1, 10, 50, 250]:
		trophy_list.append({"id": "bags_%d" % n, "name": "Bag Grabber %d" % n, "desc": "Catch %d golden money bags" % n, "kind": "bags", "i": -1, "n": n})
	for n in [1, 5, 25, 100]:
		trophy_list.append({"id": "resets_%d" % n, "name": "Investor Darling %d" % n, "desc": "Cash out %d time%s" % [n, "" if n == 1 else "s"], "kind": "resets", "i": -1, "n": n})
	trophy_list.append({"id": "mgr_10", "name": "Full Payroll", "desc": "Hire all 10 managers in one run", "kind": "mgr", "i": -1, "n": 10})
	for n in [10, 50, 110]:
		trophy_list.append({"id": "ups_%d" % n, "name": "Upgrade Addict %d" % n, "desc": "Own %d upgrades in one run" % n, "kind": "ups", "i": -1, "n": n})
	trophy_list.append({"id": "moon_open", "name": "Moonwalker", "desc": "Open up the Moon", "kind": "moon_open", "i": -1, "n": 1})
	for i in range(MOON.size()):
		for n in [25, 100]:
			trophy_list.append({"id": "moon%d_%d" % [i, n], "name": "%s %s" % [MOON[i].name, "Pioneer" if n == 25 else "Tycoon"],
				"desc": "Own %d %s on the Moon" % [n, MOON[i].name], "kind": "moon_own", "i": i, "n": n})
	for k in range(5):
		var v := pow(10.0, 6 + 3 * k)
		trophy_list.append({"id": "moon_earn_%d" % (6 + 3 * k), "name": "Moon %s" % ["Millionaire", "Billionaire", "Trillionaire", "Quadrillionaire", "Quintillionaire"][k],
			"desc": "Earn %s Moon Bucks" % Fmt.num(v), "kind": "moon_earn", "i": -1, "n": v})
	for n in [3, 7, 30]:
		trophy_list.append({"id": "daily_%d" % n, "name": "Regular Customer %d" % n, "desc": "Collect %d daily gifts" % n, "kind": "daily", "i": -1, "n": n})

func trophy_value(t: Dictionary) -> float:
	match t.kind:
		"own": return float(owned[t.i])
		"all": return float(owned.min())
		"earn": return total_earnings
		"bags": return float(stats.bags)
		"resets": return float(resets)
		"mgr": return float(managers.count(true))
		"ups": return float(bought.count(true))
		"daily": return float(stats.dailies)
		"moon_open": return 1.0 if other != null else 0.0
		"moon_own": return float(other.owned[t.i]) if other != null else 0.0
		"moon_earn": return other.total_earnings if other != null else 0.0
	return 0.0

## awards newly reached trophies; returns them
func check_trophies() -> Array:
	var out := []
	for t in trophy_list:
		if trophies.has(t.id): continue
		if trophy_value(t) >= t.n:
			trophies[t.id] = true
			out.append(t)
	return out

func total_per_second() -> float:
	var s := 0.0
	for i in range(biz.size()): s += per_second(i)
	return s

# ---------- golden money bag ----------
## "cash" = 2 minutes of income (at least $25), "frenzy" = x7 profits for 30 s
func bag_reward(kind: String) -> float:
	stats.bags += 1
	if kind == "frenzy":
		frenzy = maxf(frenzy, 0.0) + 30.0
		stats.frenzies += 1
		return 0.0
	var amt := maxf(total_per_second() * 120.0, 25.0)
	earn(amt)
	return amt

# ---------- daily gift ----------
static func day_key(unix: float) -> String:
	var d := Time.get_date_dict_from_unix_time(int(unix))
	return "%04d-%02d-%02d" % [d.year, d.month, d.day]

func daily_available(now: float) -> bool:
	return stats.last_daily != day_key(now)

## streak continues if the last gift was yesterday. Gift = 5 min of income per streak day (max 7),
## at least $100 x streak; day 7+ also gives a 60 s Frenzy.
func claim_daily(now: float) -> Dictionary:
	if not daily_available(now): return {}
	var yesterday := day_key(now - 86400.0)
	stats.daily_streak = (int(stats.daily_streak) + 1) if stats.last_daily == yesterday else 1
	stats.last_daily = day_key(now)
	stats.dailies += 1
	var day := mini(int(stats.daily_streak), 7)
	var amt := maxf(total_per_second() * 300.0 * day, 100.0 * day)
	earn(amt)
	if day >= 7: frenzy += 60.0
	return {"amount": amt, "streak": int(stats.daily_streak), "frenzy": day >= 7}

# ---------- upgrade pricing ----------
## tier spacing widens (1e3, 1e4, 1e5, ...) so x3 upgrades can't outrun their cost late game
static func upgrade_tier_base(tier: int) -> float:
	return 5.0e4 * pow(1000.0, tier) * pow(10.0, tier * (tier - 1) / 2.0)

func bought_names() -> Array:
	var out := []
	for j in range(upgrades.size()):
		if bought[j]: out.append(upgrades[j].name)
	return out

## the upgrade order used by save versions 1-2 (tiers spaced 1000x)
static func _v1_upgrade_names() -> Array:
	var lst := []
	for tier in range(10):
		var base := 5.0e4 * pow(1000.0, tier)
		for i in range(EARTH.size()):
			lst.append({"name": "%s %s" % [TIER_ADJ[tier], TIER_NOUN[i]], "cost": base * pow(2.4, i)})
		lst.append({"name": ALL_NAMES[tier], "cost": base * pow(2.4, 10) * 2.0})
	lst.sort_custom(func(a, b): return a.cost < b.cost)
	var out := []
	for u in lst: out.append(u.name)
	return out
