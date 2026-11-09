p='game/econ.gd'; s=open(p).read()
s=s.replace('"auto": false, "auto_prestige": true}','"auto": false, "auto_prestige": true, "music": true}',1)
a='		settings.auto_prestige = bool(s.get("auto_prestige", true))'
assert a in s
s=s.replace(a,a+'\n		settings.music = bool(s.get("music", true))',1)
open(p,'w').write(s)

p='game/main.gd'; s=open(p).read()
def rep(a,b):
    global s
    assert a in s, a[:70]; s=s.replace(a,b,1)
rep("var sfx: Sfx\n","""var sfx: Sfx
var music: AudioStreamPlayer
var bubble: Label
var _bag: Control = null
var _bag_t := 40.0
var _check_t := 0.0
var _new_trophies := 0
var _daily_auto_t := 0.0
""")
rep("func _ready() -> void:", open('/workspace/idle-tycoon/tools/patches/m2_classes.gd').read() + "\nfunc _ready() -> void:")
rep("""	sfx = Sfx.new(); add_child(sfx)
""","""	sfx = Sfx.new(); add_child(sfx)
	music = AudioStreamPlayer.new(); add_child(music)
	var ms: AudioStreamWAV = load("res://audio/music.wav")
	ms.loop_mode = AudioStreamWAV.LOOP_FORWARD; ms.loop_begin = 0
	ms.loop_end = int(ms.get_length() * ms.mix_rate) - 1
	music.stream = ms
""")
rep("""["pennies", "Investors", Color("8e24aa")], ["settings",""","""["pennies", "Investors", Color("8e24aa")], ["trophies", "Trophies", Color("f9a825")], ["settings",""")
rep("""		menu.position = Vector2(14, 220); menu.size = Vector2(sw - 28, 4 * 64)""","""		menu.position = Vector2(14, 214); menu.size = Vector2(sw - 28, 5 * 62)""")
rep("""		b.add_theme_font_size_override("font_size", 16 if _portrait else 20)""","""		b.add_theme_font_size_override("font_size", 15 if _portrait else 20)""")
rep("""	fx_rows = Control.new();""","""	bubble = UI.label("", 17, Color("4e342e"), 0); add_child(bubble)
	bubble.add_theme_stylebox_override("normal", UI.sb(Color.WHITE, 14, 3, UI.INK, 3))
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bubble.visible = false; bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_rows = Control.new();""")
rep("""	if e.settings.auto:
		_run_auto(delta)""","""	if e.settings.auto:
		_run_auto(delta)
	_events(delta)""")
rep("""	if e.pennies > 0: t += ""","""	if e.frenzy > 0.0: t = "FRENZY x7 (%ds)   ·   %s" % [int(ceil(e.frenzy)), t]
	if e.pennies > 0: t += """)
rep("""	rate_l.text = t
""","""	rate_l.text = t
	rate_l.add_theme_color_override("font_color", Color("ffb74d").lerp(Color("fff176"), 0.5 + 0.5 * sin(_t * 10.0)) if e.frenzy > 0.0 else Color("c8e6c9"))
""")
rep("""		badges.pennies.visible =""","""		badges.trophies.visible = _new_trophies > 0
		badges.pennies.visible =""")
rep("""		"settings": _build_settings()
	modal_root.visible = true""","""		"settings": _build_settings()
		"trophies": _build_trophies()
	modal_root.visible = true""")
rep("""	rows[i].pulse()
	if was == 0:""","""	rows[i].pulse()
	_mascot_bounce()
	if was == 0:""")
rep("""	var ap := Button.new();""","""	var mu := Button.new(); mu.toggle_mode = true; mu.button_pressed = e.settings.music
	mu.text = "Music: ON" if e.settings.music else "Music: OFF"
	UI.style_button(mu, Color("00897b"), 20); mu.custom_minimum_size.y = 56
	mu.toggled.connect(func(on):
		e.settings.music = on; mu.text = "Music: ON" if on else "Music: OFF"; _update_music(); sfx.play("click"); _save())
	modal_body.add_child(mu)
	var ap := Button.new();""")
rep("""Font: Lilita One (SIL Open Font License). Sounds and art are generated in-game.""","""Font: Lilita One (SIL Open Font License). Art, sounds and music are original and generated for this game.""")
rep("""		sfx.unlocked = true""","""		sfx.unlocked = true
		_update_music()""")
rep("""				e.settings.muted = not e.settings.muted; sfx.set_volume(e.settings.volume, e.settings.muted)""","""				e.settings.muted = not e.settings.muted; sfx.set_volume(e.settings.volume, e.settings.muted); _update_music()""")
rep("""				_toast("AUTO cashed out: +%s Lucky Pennies!" % Fmt.num(d.n), rows[0])""","""				_toast("AUTO cashed out: +%s Lucky Pennies!" % Fmt.num(d.n), rows[0])
				_say("Fresh start, richer than ever!")""")
s += open('/workspace/idle-tycoon/tools/patches/m2_funcs.gd').read()
open(p,'w').write(s)
print("patched")
