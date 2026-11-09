class_name Sfx
extends Node
## Procedurally synthesized sound effects (no audio files). Playback only starts after the
## first user gesture, which is what browsers require for Web Audio.

const RATE := 22050
var streams := {}
var players: Array[AudioStreamPlayer] = []
var unlocked := false
var _last := {}

func _ready() -> void:
	streams.ding = _make(_ding, 0.55)
	streams.buy = _make(_pop, 0.16)
	streams.click = _make(_tick, 0.05)
	streams.upgrade = _make(_arp, 0.65)
	streams.jackpot = _make(_jackpot, 1.3)
	streams.error = _make(_buzz, 0.14)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)

func set_volume(v: float, muted: bool) -> void:
	AudioServer.set_bus_mute(0, muted or v <= 0.001)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.001)))

func play(name: String, pitch := 1.0, min_gap := 0.0) -> void:
	if not unlocked or not streams.has(name): return
	var now := Time.get_ticks_msec() / 1000.0
	if min_gap > 0.0 and now - float(_last.get(name, -10.0)) < min_gap: return
	_last[name] = now
	for p in players:
		if not p.playing:
			p.stream = streams[name]; p.pitch_scale = pitch; p.play()
			return
	players[0].stream = streams[name]; players[0].pitch_scale = pitch; players[0].play()

func _make(fn: Callable, dur: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / RATE
		var s: float = clampf(fn.call(t, dur), -1.0, 1.0)
		data.encode_s16(i * 2, int(s * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w

static func _sin(f: float, t: float) -> float:
	return sin(TAU * f * t)

func _ding(t: float, _d: float) -> float:  # cash-register "ka-ching": click + two bells
	var click := (randf() * 2.0 - 1.0) * exp(-t * 90.0) * 0.5
	var b1 := (_sin(1568.0, t) + 0.4 * _sin(3136.0, t)) * exp(-t * 7.0) * 0.35
	var t2 := t - 0.07
	var b2 := 0.0
	if t2 > 0.0:
		b2 = (_sin(2093.0, t2) + 0.3 * _sin(4186.0, t2) + 0.2 * _sin(2637.0, t2)) * exp(-t2 * 6.0) * 0.38
	return click + b1 + b2

func _pop(t: float, d: float) -> float:  # bubbly purchase pop: rising sweep
	var f := 420.0 + 1300.0 * (t / d)
	return sin(TAU * f * t) * exp(-t * 22.0) * 0.6 + _sin(f * 2.0, t) * exp(-t * 30.0) * 0.15

func _tick(t: float, _d: float) -> float:
	return _sin(1800.0, t) * exp(-t * 120.0) * 0.4

func _arp(t: float, _d: float) -> float:  # C-E-G-C fanfare
	var notes := [523.25, 659.25, 783.99, 1046.5]
	var s := 0.0
	for k in range(4):
		var tk := t - k * 0.09
		if tk > 0.0:
			s += (_sin(notes[k], tk) * 0.6 + _sign_wave(notes[k], tk) * 0.12) * exp(-tk * 6.0)
	return s * 0.4

func _jackpot(t: float, _d: float) -> float:  # coin shower
	var s := 0.0
	for k in range(9):
		var tk := t - k * 0.11
		if tk > 0.0:
			var f := 1318.5 * pow(1.0595, (k * 5) % 12)
			s += _sin(f, tk) * exp(-tk * 9.0) * 0.3
	return s

func _buzz(t: float, _d: float) -> float:
	return _sign_wave(140.0, t) * exp(-t * 18.0) * 0.25

static func _sign_wave(f: float, t: float) -> float:
	return 1.0 if fmod(f * t, 1.0) < 0.5 else -1.0
