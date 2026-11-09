class_name Fmt
extends RefCounted
## Number formatting: $1,234.56 below a million, then "1.234 million", "56.7 quadrillion", ...

const NAMES := ["million", "billion", "trillion", "quadrillion", "quintillion", "sextillion",
	"septillion", "octillion", "nonillion", "decillion", "undecillion", "duodecillion",
	"tredecillion", "quattuordecillion", "quindecillion", "sexdecillion", "septendecillion",
	"octodecillion", "novemdecillion", "vigintillion", "unvigintillion", "duovigintillion",
	"trevigintillion", "quattuorvigintillion", "quinvigintillion", "sexvigintillion",
	"septenvigintillion", "octovigintillion", "novemvigintillion", "trigintillion"]

static func group(n: float) -> String:
	var s := str(int(floor(n)))
	var out := ""
	var c := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = "," + out
	return out

## returns [mantissa_text, suffix_word]
static func parts(v: float) -> Array:
	if is_nan(v) or v < 0.0:
		v = 0.0
	if v < 1e6:
		if v < 100.0 and absf(v - floor(v)) > 0.004:
			return ["%.2f" % v, ""]
		return [group(v), ""]
	var e := int(floor(log(v) / log(10.0) / 3.0 + 1e-9))
	var idx := e - 2
	if idx >= NAMES.size():
		return ["%.3fe%d" % [v / pow(10.0, e * 3), e * 3], ""]
	var mant := v / pow(10.0, e * 3)
	if mant >= 999.9995:
		mant = 999.999
	return ["%.3f" % mant, NAMES[idx]]

static var sym := "$"   # currency of the world on screen ("$" Earth, "M$" Moon)

static func money(v: float) -> String:
	var p := parts(v)
	return sym + p[0] + ("" if p[1] == "" else " " + p[1])

static func num(v: float) -> String:
	var p := parts(v)
	if p[1] == "" and v >= 100.0:
		return group(v)
	return p[0] + ("" if p[1] == "" else " " + p[1])

static func clock(sec: float) -> String:
	sec = maxf(0.0, ceil(sec))
	var h := int(sec / 3600.0)
	var m := int(fmod(sec, 3600.0) / 60.0)
	var s := int(fmod(sec, 60.0))
	return "%02d:%02d:%02d" % [h, m, s]

static func duration(sec: float) -> String:
	sec = maxf(0.0, sec)
	if sec < 60.0:
		return "%d seconds" % int(sec)
	if sec < 3600.0:
		return "%d min" % int(sec / 60.0)
	if sec < 86400.0:
		return "%dh %02dm" % [int(sec / 3600.0), int(fmod(sec, 3600.0) / 60.0)]
	return "%dd %dh" % [int(sec / 86400.0), int(fmod(sec, 86400.0) / 3600.0)]
