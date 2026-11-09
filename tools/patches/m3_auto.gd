func _run_auto(delta: float) -> void:
	# AUTO runs every open world at once; only the world on screen shows the fireworks
	for wn in worlds:
		var taps: Array = autos[wn].tap_all(worlds[wn])
		if worlds[wn] == e:
			for i in taps:
				rows[i].icon.bounce = 1.0
				_hinted = true; rows[0].icon.glow = 0.0
	# sightseeing: with two worlds open, AUTO flies between them every minute so you can watch both
	if moon != null and not modal_root.visible:
		_tour_t += delta
		if _tour_t > 60.0:
			_tour_t = 0.0
			_travel("earth" if world == "moon" else "moon")
	_auto_t += delta
	if _auto_t < 0.3: return
	_auto_t = 0.0
	for wn in worlds:
		var w: Econ = worlds[wn]
		if w != e:
			for d in autos[wn].decide(w):
				if d.kind == "prestige":
					_toast("AUTO cashed out on %s: +%s %s" % [Econ.WORLDS[wn].title, Fmt.num(d.n), Econ.WORLDS[wn].penny], rows[0])
					_save()
			continue
		var before: Array = e.owned.duplicate()
		var done: Array = auto.decide(e)
		var rebuild := false
		for d in done:
			match d.kind:
				"biz":
					var i: int = d.i
					rows[i].pulse()
					UI._tw(rows[i].buy, 0.9, 0.05); rows[i].buy.create_tween().tween_property(rows[i].buy, "scale", Vector2.ONE, 0.25).set_delay(0.06).set_trans(Tween.TRANS_BACK)
					sfx.play("buy", 1.0 + randf() * 0.15, 0.12)
					_burst(rows[i].buy.get_global_rect().get_center(), 2, fx_rows)
				"mgr":
					_toast("AUTO hired %s!" % e.biz[d.i].mname, rows[d.i]); sfx.play("upgrade", 1.0, 0.3)
					_flash(menu_btns.managers); rebuild = rebuild or modal_kind == "managers"
				"up":
					_toast("AUTO bought %s" % e.upgrades[d.i].name, rows[0]); sfx.play("upgrade", 1.1, 0.3)
					_flash(menu_btns.upgrades); rebuild = rebuild or modal_kind == "upgrades"
				"prestige":
					sfx.play("jackpot"); _burst(size * 0.5, 24)
					_toast("AUTO cashed out: +%s %s!" % [Fmt.num(d.n), _pn()], rows[0])
					_say("Fresh start, richer than ever!")
					_flash(menu_btns.pennies)
					_save()
					return
		for i in range(e.biz.size()):
			if before[i] == 0 and e.owned[i] > 0:
				_toast("%s is open for business!" % e.biz[i].name, rows[i]); sfx.play("upgrade", 1.0, 0.3)
			for m in Econ.SPEED_MILESTONES + Econ.PROFIT_MILESTONES:
				if before[i] < m and e.owned[i] >= m:
					_toast("%d %s: %s!" % [m, e.biz[i].name, "speed x2" if m in Econ.SPEED_MILESTONES else "profit x2"], rows[i])
		if rebuild and modal_root.visible: _open(modal_kind)
