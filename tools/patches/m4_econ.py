p='game/econ.gd'; s=open(p).read()
def rep(a,b):
    global s
    assert a in s, a[:60]; s=s.replace(a,b,1)
rep("const MOON_UNLOCK := 1.0e12   # Earth lifetime earnings that open the Moon\n","""const MOON_UNLOCK := 1.0e12   # Earth lifetime earnings that open the Moon
const MOON_START_GRANT := 1000.0  # M$ handed over when the Moon opens
var link_mult := 1.0          # Moon only: "Earth Link" profit bonus from Earth's Lucky Pennies (set every frame by main)

## Earth's Lucky Pennies give the Moon a gentle head start: x1 with none, ~x1.75 at 1,000, ~x2.25 at 100,000
static func moon_link(earth_pennies: float) -> float:
	return 1.0 + 0.25 * log(1.0 + maxf(0.0, earth_pennies)) / log(10.0)
""")
rep("	var g := (1.0 + PENNY_BONUS * pennies) * (1.0 + TROPHY_BONUS * trophies.size())\n","	var g := (1.0 + PENNY_BONUS * pennies) * (1.0 + TROPHY_BONUS * trophies.size()) * link_mult\n")
open(p,'w').write(s)
p='tests/econ_test.gd'; s=open(p).read()
i=s.rindex('print("ECON TESTS FAILS')
s=s[:i]+'''if Econ.moon_link(0) != 1.0 or Econ.moon_link(999) < 1.7 or Econ.moon_link(999) > 1.8: print("moon link fail"); fails += 1
	var lk := Econ.new("moon"); var g1 := lk.global_mult(); lk.link_mult = 2.0
	if absf(lk.global_mult() - 2.0 * g1) > 1e-9: print("link mult fail"); fails += 1
	'''+s[i:]
open(p,'w').write(s)
p='tests/moon_sim.gd'; s=open(p).read()
rep2a="""	mo.settings.auto_prestige = true
"""
assert rep2a in s
s=s.replace(rep2a,rep2a+"""	var ep := float(OS.get_environment("EARTH_PENNIES")) if OS.get_environment("EARTH_PENNIES") != "" else 0.0
	if OS.get_environment("BOOST") == "1":
		mo.money = Econ.MOON_START_GRANT; mo.link_mult = Econ.moon_link(ep)
	print("MOON boost=%s link=x%.2f grant=%s" % [OS.get_environment("BOOST"), mo.link_mult, mo.money])
""",1)
open(p,'w').write(s)
print("applied")
