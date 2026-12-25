extends RefCounted

const DEFAULTS = {
	"Vor": KEY_W, "Zurück": KEY_S, "Links": KEY_A, "Rechts": KEY_D,
	"Sprint": KEY_SHIFT, "Gehen": KEY_ALT, "Ducken": KEY_CTRL,
	"Springen": KEY_SPACE, "Benutzen": KEY_E,
	"Lumen": KEY_1, "Aegis": KEY_2, "Echo": KEY_3,
	"Karte": KEY_M, "Journal": KEY_J, "Reise": KEY_I, "Gaben": KEY_K
}

static func configure(keys: Dictionary):
	for action in DEFAULTS:
		var event := InputEventKey.new()
		event.physical_keycode = keys.get(action, DEFAULTS[action])
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, event)
