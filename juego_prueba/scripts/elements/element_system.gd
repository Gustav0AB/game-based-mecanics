class_name ElementSystem
extends RefCounted

enum Element { NONE, FIRE, WATER, LIGHT, DARK }

const ADVANTAGE_MULTIPLIER := 1.5
const RESISTED_MULTIPLIER := 0.5


static func multiplier(attack_element: int, target_element: int) -> float:
	if attack_element == Element.NONE or target_element == Element.NONE:
		return 1.0
	if attack_element == Element.WATER and target_element == Element.FIRE:
		return ADVANTAGE_MULTIPLIER
	if attack_element == Element.FIRE and target_element == Element.WATER:
		return RESISTED_MULTIPLIER
	if attack_element == Element.LIGHT and target_element == Element.DARK:
		return ADVANTAGE_MULTIPLIER
	if attack_element == Element.DARK and target_element == Element.LIGHT:
		return ADVANTAGE_MULTIPLIER
	if attack_element == target_element:
		return RESISTED_MULTIPLIER
	return 1.0


static func name_of(element: int) -> String:
	return ["NONE", "FIRE", "WATER", "LIGHT", "DARK"][clampi(element, 0, 4)]


static func color_of(element: int) -> Color:
	return [Color.GRAY, Color("#ef493b"), Color("#3d8ff0"), Color("#fff0a3"), Color("#4a245f")][clampi(element, 0, 4)]
