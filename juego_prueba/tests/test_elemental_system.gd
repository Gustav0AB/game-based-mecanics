extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	assert(is_equal_approx(ElementSystem.multiplier(ElementSystem.Element.WATER, ElementSystem.Element.FIRE), 1.5))
	assert(is_equal_approx(ElementSystem.multiplier(ElementSystem.Element.FIRE, ElementSystem.Element.WATER), 0.5))
	assert(is_equal_approx(ElementSystem.multiplier(ElementSystem.Element.LIGHT, ElementSystem.Element.DARK), 1.5))
	assert(is_equal_approx(ElementSystem.multiplier(ElementSystem.Element.DARK, ElementSystem.Element.LIGHT), 1.5))

	var damage := DamageData.new()
	damage.physical_damage = 10
	damage.element = ElementSystem.Element.WATER
	damage.elemental_damage = 8
	assert(damage.calculate(5, ElementSystem.Element.FIRE, 25) == 14)

	var player = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(player)
	var inventory: InventoryComponent = player.get_node("InventoryComponent")
	var equipment: EquipmentComponent = player.get_node("EquipmentComponent")
	var soul: ItemData = load("res://resources/items/elements/fire_soul.tres")
	var gloves: ItemData = load("res://resources/items/elements/fire_gloves.tres")
	inventory.add_item(soul)
	inventory.add_item(gloves)
	assert(equipment.equip_item(soul))
	assert(equipment.get_active_element() == ElementSystem.Element.FIRE)
	var glove_instance := inventory.get_instance(gloves)
	glove_instance.enchantment_level = 2
	assert(equipment.equip_item(gloves))
	assert(equipment.get_stat_bonus(&"physical_attack") == 6)

	for scene_path in [
		"res://scenes/world/fire_area.tscn",
		"res://scenes/world/water_area.tscn",
		"res://scenes/world/light_area.tscn",
		"res://scenes/world/dark_area.tscn",
	]:
		assert(ResourceLoader.exists(scene_path))

	print("Elemental checks passed: relations, resistances, soul slot, enchantment and four zones.")
	quit()
