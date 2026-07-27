class_name EquipmentComponent
extends Node

signal equipment_changed

var weapon: ItemData
var accessory: ItemData
var chest: ItemData
var legs: ItemData
var gloves: ItemData
var boots: ItemData
var elemental_soul: ItemData
@onready var inventory: InventoryComponent = $"../InventoryComponent"


func toggle_item(item: ItemData) -> bool:
	if not item or not inventory.has_item(item.id):
		return false
	if is_equipped(item):
		_set_slot(item.equipment_slot, null)
	else:
		equip_item(item)
	equipment_changed.emit()
	return true


func equip_item(item: ItemData) -> bool:
	if not item or not inventory.has_item(item.id) or item.equipment_slot == ItemData.EquipmentSlot.NONE:
		return false
	_set_slot(item.equipment_slot, item)
	equipment_changed.emit()
	return true


func _set_slot(slot: int, item: ItemData) -> void:
	match slot:
		ItemData.EquipmentSlot.WEAPON:
			weapon = item
		ItemData.EquipmentSlot.ACCESSORY:
			accessory = item
		ItemData.EquipmentSlot.CHEST:
			chest = item
		ItemData.EquipmentSlot.LEGS:
			legs = item
		ItemData.EquipmentSlot.GLOVES:
			gloves = item
		ItemData.EquipmentSlot.BOOTS:
			boots = item
		ItemData.EquipmentSlot.ELEMENTAL_SOUL:
			elemental_soul = item


func is_equipped(item: ItemData) -> bool:
	return item in _equipped_items()


func get_attack_bonus() -> int:
	return get_stat_bonus(&"physical_attack")


func get_max_health_bonus() -> int:
	return get_stat_bonus(&"max_health")


func get_stat_bonus(stat: StringName) -> int:
	var total := 0
	for item in _equipped_items():
		if not item:
			continue
		var instance := inventory.get_instance(item)
		if instance:
			total += instance.get_stat_bonus(stat)
		else:
			var raw_value = item.get(String(stat) + "_bonus")
			total += int(raw_value) if raw_value != null else 0
			if stat == &"physical_attack":
				total += item.attack_bonus
	return total


func get_active_element() -> int:
	return elemental_soul.element if elemental_soul else ElementSystem.Element.NONE


func _equipped_items() -> Array[ItemData]:
	return [weapon, accessory, chest, legs, gloves, boots, elemental_soul]
