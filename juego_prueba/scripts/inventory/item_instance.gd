class_name ItemInstance
extends Resource

const MAX_ENCHANTMENT_LEVEL := 5

@export var definition: ItemData
@export_range(0, MAX_ENCHANTMENT_LEVEL, 1) var enchantment_level := 0


func get_stat_bonus(stat: StringName) -> int:
	if not definition:
		return 0
	var raw_value = definition.get(String(stat) + "_bonus")
	var value := int(raw_value) if raw_value != null else 0
	if stat == &"physical_attack":
		value += definition.attack_bonus
	if stat == definition.enchantment_stat:
		value += definition.enchantment_bonus_per_level * enchantment_level
	return value


func display_label() -> String:
	return "%s%s" % [definition.display_name, " +%d" % enchantment_level if enchantment_level else ""]
