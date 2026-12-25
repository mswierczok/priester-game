extends RefCounted

const ORDER := ["star","fish","cross"]
const FINDS := {
	"ruin":["Pilgermedaille","Die verwitterte Kapelle trägt die Inschrift »Auch wer zweifelt, braucht ein Dach.«"],
	"reed":["Brief der Fährfrau","»Das andere Ufer ist näher, wenn du den Balken entlangblickst.«"],
	"oak":["Bernsteinperle","Eine Perle hängt im Harz. Im Inneren steckt ein winziger blauer Faden."]
}
var steps: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
var sites: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/sites.json"))
var index := 0
var seals := 0
var inventory := []
var notes := {}
var xp := 0
var talents := []
var cloak := false
var relic := ""
var gifts
var hazards

func _init(abilities, danger):
	gifts = abilities
	hazards = danger
	for id in sites:
		var s = sites[id]
		sites[id] = {"title":s[0],"point":Vector3(s[1],s[2],s[3]),"npc":s[4] if s.size()>4 else ""}

func found():
	var count := 0
	for entry in FINDS.values():
		if entry[0] in inventory:
			count += 1
	return count

func current():
	if index >= steps.size():
		var hint = "Alle drei verborgenen Orte entdeckt. Weidenau bleibt offen."
		if found()<3:
			hint = "Finde die drei verborgenen Orte. Hinweise im Journal.   %d / 3" % found()
		return {"quest":"Weidenau","goal":hint,"site":""}
	return steps[index]

func restored():
	return completed("bell")

func completed(id):
	for i in index:
		if steps[i].site == id:
			return true
	return false

func level():
	return 1 + floori(xp / 150.0)

func learn(id,branch):
	var paths = gifts.definitions[id].paths
	if not gifts.unlocked.has(id) or talents.has(paths[branch]) or talents.size() >= level()-1:
		return false
	talents.append(paths[branch])
	gifts.talents = talents
	return true

func grant(item, words):
	inventory.append(item)
	notes[item] = words

func advance():
	var step = steps[index]
	index += 1
	xp += 45
	if step.has("give"):
		gifts.unlocked.append(step.give)
	if step.has("item"):
		grant(step.item,step.text)
	if step.site == "jona":
		hazards.escort = true
		hazards.checkpoint = 0
	return step.text

func act(id):
	if not sites.has(id):
		return ""
	if FINDS.has(id):
		var find = FINDS[id]
		if not inventory.has(find[0]):
			grant(find[0],find[1])
			xp += 55
		return find[1]
	if id in ORDER and current().site == "seal":
		if seals == 3:
			return "Alle drei Siegel sind offen."
		if not gifts.active("Lumen"):
			return "Im Stein fehlt das goldene Licht."
		if id != ORDER[seals]:
			seals = 0
			return "Die Zeichen erlöschen. Erinnere dich an den Spruch der Hüter im Codex."
		seals += 1
		return "Das Siegel leuchtet.   %d  /  3" % seals
	if id == "exit":
		return "up"
	if id == "seal" and completed("seal"):
		return "down"
	if id != current().site or id == "home":
		if id == "mara":
			return "Mara  ·  Ich bleibe hier, falls er zurückkommt."
		if id == "farm":
			return "Tilo  ·  Der Weg nach Norden führt mitten durch den Schatten. Geh am Rand entlang."
		if id == "home":
			return "Jona  ·  Ich bleibe beim Hof. Sagst du Mama Bescheid?"
		if id == "bell":
			return "Der Klang trägt weit übers Tal." if restored() else "Das Seil fehlt."
		return "Hier ist noch etwas verborgen. " + current().goal
	if id=="seal" and seals<3:
		return "Drei Zeichen halten die Tür. " + notes["Spruch der Hüter"]
	for need in current().get("need",[]):
		if not gifts.active(need):
			return "Hier brauchst du " + " und ".join(current().need) + "."
	return advance()
