class_name DamageData
extends Resource

@export var physical_damage := 0
@export var magic_damage := 0
@export var element := ElementSystem.Element.NONE
@export var elemental_damage := 0
var source: Node


func calculate(defense: int, target_element: int, elemental_resistance: int) -> int:
	var base: int = maxi(physical_damage + magic_damage - maxi(defense, 0), 1)
	var elemental: float = elemental_damage * ElementSystem.multiplier(element, target_element)
	elemental *= 1.0 - clampf(elemental_resistance / 100.0, -1.0, 1.0)
	return maxi(base + roundi(elemental), 1)
