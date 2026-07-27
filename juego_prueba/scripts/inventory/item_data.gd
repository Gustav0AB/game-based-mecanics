class_name ItemData
extends Resource

enum ItemType { CONSUMABLE, WEAPON, ACCESSORY, KEY_ITEM, ARMOR, ELEMENTAL_SOUL, MATERIAL }
enum EquipmentSlot { NONE, WEAPON, ACCESSORY, CHEST, LEGS, GLOVES, BOOTS, ELEMENTAL_SOUL }

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var item_type := ItemType.CONSUMABLE
@export var equipment_slot := EquipmentSlot.NONE
@export_range(1, 99, 1) var max_stack := 99
@export_range(0, 999, 1) var heal_amount := 0
@export_range(0, 999, 1) var mana_restore_amount := 0
@export_range(0, 999, 1) var attack_bonus := 0
@export_range(0, 999, 1) var max_health_bonus := 0
@export_range(0, 999, 1) var max_mana_bonus := 0
@export_range(0, 999, 1) var strength_bonus := 0
@export_range(0, 999, 1) var defense_bonus := 0
@export_range(0, 999, 1) var dexterity_bonus := 0
@export_range(0, 999, 1) var intelligence_bonus := 0
@export_range(0, 999, 1) var speed_bonus := 0
@export_range(0, 999, 1) var physical_attack_bonus := 0
@export_range(0, 999, 1) var magical_attack_bonus := 0
@export var element := ElementSystem.Element.NONE
@export_range(0, 999, 1) var elemental_damage_bonus := 0
@export_range(-100, 100, 1) var fire_resistance_bonus := 0
@export_range(-100, 100, 1) var water_resistance_bonus := 0
@export_range(-100, 100, 1) var light_resistance_bonus := 0
@export_range(-100, 100, 1) var dark_resistance_bonus := 0
@export var enchantment_stat: StringName = &""
@export_range(0, 99, 1) var enchantment_bonus_per_level := 0
