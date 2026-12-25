extends RefCounted

# A pull can add momentum once per swing. The charge persists until
# the player leaves the belfry, even if Lumen has already faded.
const PERIODS := [2.8, 2.45, 2.1]
var active := false
var pulls := 0
var phase := 0.0
var used := false
var misses := 0

func start():
	active = true
	pulls = 0
	phase = 0
	used = false
	misses = 0

func tick(dt):
	phase += dt / PERIODS[pulls]
	if phase>=1:
		phase = fmod(phase,1.0)
		used = false

func window():
	return .105 + minf(.10,misses*.025)

func ready():
	return not used and absf(phase-.5) <= window()

func pull():
	if used:
		return "wait"
	if not ready():
		misses += 1
		return "miss"
	used = true
	pulls += 1
	if pulls==PERIODS.size():
		active = false
		return "ring"
	return "hit"
