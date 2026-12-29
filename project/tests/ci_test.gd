extends SceneTree
## Regression tests. Run: npm run test:godot
var fails := 0
var checks := 0

func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)

func frames(n := 5) -> void:
	for i in n:
		await process_frame

func _initialize() -> void:
	_go.call_deferred()

func _go() -> void:
	create_timer(240.0, true, false, true).timeout.connect(func(): print("FAIL timeout"); quit(1))
	await run()
	print("CI TESTS: %d checks, %d failures" % [checks, fails])
	quit(1 if fails or checks == 0 else 0)

func find_button(n: Node, text: String) -> Button:
	for c in n.find_children("*", "Button", true, false):
		if c.text == text and not c.is_queued_for_deletion(): return c
	return null

func run() -> void:
	# --- economy rules ---
	for w in ["earth", "moon"]:
		var e := Econ.new(w)
		check(e.biz.size() == 10, w + " has 10 businesses")
		var names := {}
		for u in e.upgrades: names[u.name] = true
		check(names.size() == e.upgrades.size(), w + " upgrade names unique (saves key on them)")
		check(e.buy(0) == 0 and not e.hire(0) and not e.buy_upgrade(0) and not e.start(5), w + " broke player cannot act")
		e.money = 1e30
		for pair in [[0, 1], [1, 10], [2, 100]]:
			e.settings.buy_mode = pair[0]
			check(e.buy(1) == pair[1], "buy mode %d" % pair[0])
		var before := e.total_per_second()
		check(e.buy_upgrade(0) and not e.buy_upgrade(0), "upgrade bought once")
		check(e.total_per_second() > before, "upgrade raises income")
		check(e.hire(1) and not e.hire(1), "manager hired once")
		check(is_equal_approx(e.apply_offline(1e9), e.managed_per_second() * Econ.OFFLINE_CAP), "offline cap")
		e.money = 0.0
		var m0 := e.money
		var cash := e.bag_reward("cash")
		check(cash >= 25.0 and e.money > m0, "cash bag pays")
		e.trophies["x"] = true
		e.prestige()
		check(e.trophies.has("x") and e.resets == 1 and not e.managers[1], "prestige keeps trophies")
	check(Econ.speed_level_for(50) == 2 and Econ.profit_level_for(600) == 2, "milestone levels")
	check(Fmt.clock(65).contains("01") or Fmt.clock(65).contains("1:05"), "clock format")
	check(Fmt.duration(3700) != "" and Fmt.num(1234) != "", "formatters")

	# --- auto player ---
	for w in ["earth", "moon"]:
		var e := Econ.new(w)
		var a := AutoPlayer.new()
		var t := 0.0
		while t < 300.0:
			a.tap_all(e); e.tick(0.25); a.decide(e); t += 0.25
		check(e.owned[2] > 0 and e.managers[0], w + " auto player progresses: " + str(e.owned))
		e.total_earnings = 1e15; e.run_time = 400.0
		check(a.should_prestige(e), w + " auto wants to cash out")

	# --- live scene ---
	var main = load("res://main.tscn").instantiate()
	root.add_child(main)
	await frames()
	check(main.rows.size() == 10 and main.music.stream != null, "scene built")
	main._close()
	main._on_run(0)
	check(main.e.running[0], "tap starts business")
	main.e.money = 1e9
	main._on_buy(1)
	check(main.e.owned[1] == 1, "buy button works")
	for k in 4: main._cycle_mode()
	check(int(main.e.settings.buy_mode) == 0, "buy mode cycles")
	for kind in ["managers", "upgrades", "pennies", "settings", "trophies"]:
		main.menu_btns[kind].pressed.emit()
		await frames(2)
		check(main.modal_kind == kind and main.modal_root.visible and main.modal_body.get_child_count() > 0, kind + " panel opens")
		if kind in ["managers", "upgrades"]:
			main.modal_items[0][0].pressed.emit()
			await frames(2)
		main._close()
	check(main.e.managers[0], "hired through panel")
	check(main.e.bought.count(true) == 1, "upgrade through panel")
	main._spawn_bag(); await frames(2)
	main._on_bag(main._bag)
	check(main.e.stats.bags == 1, "bag collected")
	main._open_daily(); main._collect_daily()
	check(int(main.e.stats.daily_streak) == 1, "daily gift collected")
	main._toggle_auto()
	check(main.e.settings.auto, "auto on")
	main._run_auto(1.0); await frames(3)
	main._toggle_auto()
	main._celebrate(0); await frames(2)
	main.e.total_earnings = 1e11
	main._confirm_prestige(); await frames(2)
	find_button(main.modal_body, "Cash Out!").pressed.emit()
	check(main.e.pennies > 0, "cash out through confirm dialog")
	main.e.owned[0] = 5; main.e.managers[0] = true
	main._welcome_back(600.0)
	check(main.modal_kind == "welcome", "welcome back shown")
	main._close()
	main._unlock_moon()
	main._open("travel")
	check(main.world == "moon" and main.e == main.moon, "travel to moon")
	main._open("pennies"); await frames(2); main._close()
	main._save()
	main.queue_free(); await frames(3)
	var again = load("res://main.tscn").instantiate()
	root.add_child(again)
	await frames()
	check(again.moon != null and again.world == "moon" and again.earth.owned[0] == 5, "save restored")
	again._reset_all()
	check(again.moon == null and again.world == "earth" and again.e.owned[0] == 1, "reset")
	again.queue_free(); await frames(3)
