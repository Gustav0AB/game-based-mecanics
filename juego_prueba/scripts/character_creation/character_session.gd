extends Node

const SAVE_PATH := "user://character_data.tres"
const ITEM_PATHS := {
	&"potion": "res://resources/items/potion.tres",
	&"ancient_potion": "res://resources/items/ancient_potion.tres",
	&"strange_gem": "res://resources/items/strange_gem.tres",
	&"iron_sword": "res://resources/items/iron_sword.tres",
	&"explorer_charm": "res://resources/items/explorer_charm.tres",
	&"ruins_key": "res://resources/items/ruins_key.tres",
	&"basic_sword": "res://resources/items/classes/basic_sword.tres",
	&"swordsman_chest": "res://resources/items/classes/swordsman_chest.tres",
	&"swordsman_legs": "res://resources/items/classes/swordsman_legs.tres",
	&"basic_bow": "res://resources/items/classes/basic_bow.tres",
	&"archer_chest": "res://resources/items/classes/archer_chest.tres",
	&"archer_legs": "res://resources/items/classes/archer_legs.tres",
	&"basic_staff": "res://resources/items/classes/basic_staff.tres",
	&"mage_robe": "res://resources/items/classes/mage_robe.tres",
	&"mage_legs": "res://resources/items/classes/mage_legs.tres",
	&"health_potion": "res://resources/items/health_potion.tres",
	&"mana_potion": "res://resources/items/mana_potion.tres",
	&"fire_soul": "res://resources/items/elements/fire_soul.tres",
	&"water_soul": "res://resources/items/elements/water_soul.tres",
	&"light_soul": "res://resources/items/elements/light_soul.tres",
	&"dark_soul": "res://resources/items/elements/dark_soul.tres",
	&"fire_gloves": "res://resources/items/elements/fire_gloves.tres",
	&"fire_boots": "res://resources/items/elements/fire_boots.tres",
	&"water_gloves": "res://resources/items/elements/water_gloves.tres",
	&"water_boots": "res://resources/items/elements/water_boots.tres",
	&"light_gloves": "res://resources/items/elements/light_gloves.tres",
	&"light_boots": "res://resources/items/elements/light_boots.tres",
	&"dark_gloves": "res://resources/items/elements/dark_gloves.tres",
	&"dark_boots": "res://resources/items/elements/dark_boots.tres",
	&"fire_essence": "res://resources/items/elements/fire_essence.tres",
	&"water_essence": "res://resources/items/elements/water_essence.tres",
	&"light_essence": "res://resources/items/elements/light_essence.tres",
	&"dark_essence": "res://resources/items/elements/dark_essence.tres",
}

var character_data: CharacterData
var scenario_path := "res://scenes/world/small_meadow.tscn"


func create_default_character() -> CharacterData:
	var class_data := ClassData.new()
	class_data.id = &"swordsman"
	var data := create_character({
		"character_name": "Aventurero",
		"gender": 0,
		"hair_style": 0,
		"hair_color": Color.WHITE,
		"eye_style": 0,
		"eye_color": Color.BROWN,
		"skin_tone": Color(0.8, 0.58, 0.45),
	}, class_data, false)
	data.inventory = {&"potion": 2, &"basic_sword": 1}
	data.current_scene = scenario_path
	return data


func create_character(appearance: Dictionary, class_data: ClassData, save_to_disk := true) -> CharacterData:
	var data := CharacterData.new()
	data.character_name = appearance.character_name
	data.gender = int(appearance.gender)
	data.hair_style = int(appearance.hair_style)
	data.hair_color = appearance.hair_color
	data.eye_style = int(appearance.eye_style)
	data.eye_color = appearance.eye_color
	data.skin_tone = appearance.skin_tone
	data.class_id = class_data.id
	data.base_stats = {
		"max_health": 100,
		"max_mana": 50,
		"strength": 10,
		"defense": 10,
		"dexterity": 10,
		"intelligence": 10,
		"speed": 10,
		"physical_attack": 10,
		"magical_attack": 0,
		"elemental_damage": 0,
		"fire_damage": 0,
		"water_damage": 0,
		"light_damage": 0,
		"dark_damage": 0,
		"fire_resistance": 0,
		"water_resistance": 0,
		"light_resistance": 0,
		"dark_resistance": 0,
	}
	for stat: String in class_data.stat_bonuses:
		data.base_stats[stat] = int(data.base_stats.get(stat, 0)) + int(class_data.stat_bonuses[stat])
	for item in class_data.starting_equipment:
		data.inventory[item.id] = 1
	data.current_health = int(data.base_stats.max_health) + data.current_health - 100
	data.current_mana = int(data.base_stats.max_mana) + data.current_mana - 50
	character_data = data
	if save_to_disk:
		ResourceSaver.save(data, SAVE_PATH)
	return data


func apply_to_player(player: CharacterBody3D) -> void:
	if not character_data:
		return
	var inventory: InventoryComponent = player.get_node("InventoryComponent")
	var equipment: EquipmentComponent = player.get_node("EquipmentComponent")
	inventory.entries.clear()
	for item_id: StringName in character_data.inventory:
		var item := get_item(item_id)
		if item:
			inventory.add_item(item, int(character_data.inventory[item_id]))
	for saved_instance in character_data.item_enchantments:
		var definition := get_item(saved_instance.id)
		if not definition:
			continue
		for instance in inventory.item_instances:
			if instance.definition == definition and instance.enchantment_level == 0:
				instance.enchantment_level = clampi(int(saved_instance.level), 0, ItemInstance.MAX_ENCHANTMENT_LEVEL)
				break
	for item_id: StringName in character_data.equipped.values():
		var item := get_item(item_id)
		if item:
			equipment.equip_item(item)
	player.get_node("PlayerStats").configure(character_data.base_stats, true)
	player.get_node("HealthComponent").current_health = min(character_data.current_health, player.get_node("HealthComponent").max_health)
	player.get_node("PlayerStats").current_mana = min(character_data.current_mana, player.get_node("PlayerStats").get_max_mana())
	player.get_node("ProgressionComponent").configure(character_data)
	var current_scene_path := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
	if character_data.current_scene == current_scene_path and character_data.player_position != Vector3.ZERO:
		player.global_position = character_data.player_position


func get_item(item_id: StringName) -> ItemData:
	var resource_path: String = ITEM_PATHS.get(item_id, "")
	return load(resource_path) if not resource_path.is_empty() else null


func save_character() -> void:
	if character_data:
		ResourceSaver.save(character_data, SAVE_PATH)


func snapshot_player(player: Node, scene_path := "") -> void:
	if not character_data or not player:
		return
	var inventory: InventoryComponent = player.get_node("InventoryComponent")
	var equipment: EquipmentComponent = player.get_node("EquipmentComponent")
	character_data.inventory.clear()
	for item_id in inventory.entries:
		character_data.inventory[item_id] = int(inventory.entries[item_id].quantity)
	character_data.item_enchantments.clear()
	for instance in inventory.item_instances:
		if instance.enchantment_level:
			character_data.item_enchantments.append({"id": instance.definition.id, "level": instance.enchantment_level})
	character_data.equipped.clear()
	for slot_name in ["weapon", "accessory", "chest", "legs", "gloves", "boots", "elemental_soul"]:
		var item: ItemData = equipment.get(slot_name)
		if item:
			character_data.equipped[StringName(slot_name)] = item.id
	character_data.current_health = player.get_node("HealthComponent").current_health
	character_data.current_mana = player.get_node("PlayerStats").current_mana
	character_data.current_level = player.get_node("ProgressionComponent").current_level
	character_data.current_xp = player.get_node("ProgressionComponent").current_xp
	character_data.xp_required = player.get_node("ProgressionComponent").xp_required
	character_data.current_scene = scene_path if not scene_path.is_empty() else get_tree().current_scene.scene_file_path
	character_data.player_position = player.global_position
	save_character()


func load_character() -> CharacterData:
	if ResourceLoader.exists(SAVE_PATH):
		character_data = load(SAVE_PATH)
	return character_data
