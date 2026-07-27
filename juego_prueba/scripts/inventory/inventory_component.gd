class_name InventoryComponent
extends Node

signal inventory_changed
signal item_added(item: ItemData, quantity: int)
signal item_removed(item: ItemData, quantity: int)

var entries: Dictionary = {}
var item_instances: Array[ItemInstance] = []
var last_message := ""


func add_item(item: ItemData, quantity: int = 1) -> int:
	if not item or item.id.is_empty() or quantity <= 0:
		return 0
	var entry: Dictionary = entries.get(item.id, {"item": item, "quantity": 0})
	var added: int = quantity if item.max_stack == 1 else min(quantity, item.max_stack - int(entry.quantity))
	if added <= 0:
		return 0
	entry.quantity += added
	entries[item.id] = entry
	if item.max_stack == 1:
		for _index in added:
			var instance := ItemInstance.new()
			instance.definition = item
			item_instances.append(instance)
	item_added.emit(item, added)
	inventory_changed.emit()
	return added


func add_instance(instance: ItemInstance) -> bool:
	if not instance or not instance.definition:
		return false
	var entry: Dictionary = entries.get(instance.definition.id, {"item": instance.definition, "quantity": 0})
	entry.quantity += 1
	entries[instance.definition.id] = entry
	item_instances.append(instance)
	item_added.emit(instance.definition, 1)
	inventory_changed.emit()
	return true


func get_instance(item: ItemData) -> ItemInstance:
	for instance in item_instances:
		if instance.definition == item:
			return instance
	return null


func remove_item(item: ItemData, quantity: int = 1) -> bool:
	if not item or quantity <= 0 or get_quantity(item.id) < quantity:
		return false
	var entry: Dictionary = entries[item.id]
	entry.quantity -= quantity
	if entry.quantity == 0:
		entries.erase(item.id)
	else:
		entries[item.id] = entry
	item_removed.emit(item, quantity)
	for index in range(item_instances.size() - 1, -1, -1):
		if quantity == 0:
			break
		if item_instances[index].definition == item:
			item_instances.remove_at(index)
			quantity -= 1
	inventory_changed.emit()
	return true


func has_item(item_id: StringName, quantity: int = 1) -> bool:
	return get_quantity(item_id) >= quantity


func get_quantity(item_id: StringName) -> int:
	return int(entries.get(item_id, {}).get("quantity", 0))


func get_items() -> Array[ItemData]:
	var items: Array[ItemData] = []
	for entry: Dictionary in entries.values():
		items.append(entry.item)
	items.sort_custom(func(a: ItemData, b: ItemData) -> bool: return a.display_name < b.display_name)
	return items


func use_item(item: ItemData, health: Node, stats: PlayerStats = null) -> bool:
	last_message = ""
	if not item or item.item_type != ItemData.ItemType.CONSUMABLE or not has_item(item.id):
		return false
	if item.heal_amount > 0 and health.current_health >= health.max_health:
		last_message = "Tu salud ya está al máximo."
		return false
	if item.mana_restore_amount > 0 and (not stats or stats.current_mana >= stats.get_max_mana()):
		last_message = "Tu maná ya está al máximo."
		return false
	if item.heal_amount:
		health.heal(item.heal_amount)
	if item.mana_restore_amount:
		stats.restore_mana(item.mana_restore_amount)
	remove_item(item)
	last_message = "Usaste %s." % item.display_name
	return true
