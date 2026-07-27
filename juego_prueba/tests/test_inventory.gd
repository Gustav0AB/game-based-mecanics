extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.get_node("CharacterSession").create_default_character()
	var player = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(player)
	var inventory: InventoryComponent = player.get_node("InventoryComponent")
	var equipment: EquipmentComponent = player.get_node("EquipmentComponent")
	var health = player.get_node("HealthComponent")
	var stats: PlayerStats = player.get_node("PlayerStats")
	var inventory_ui = player.get_node("HUD/InventoryUI")

	assert(inventory.get_quantity(&"potion") == 2)
	assert(inventory.get_quantity(&"basic_sword") == 1)
	var potion: ItemData = load("res://resources/items/potion.tres")
	health.current_health = 50
	assert(inventory.use_item(potion, health))
	assert(health.current_health == 80 and inventory.get_quantity(&"potion") == 1)

	var sword: ItemData = load("res://resources/items/classes/basic_sword.tres")
	inventory_ui.open()
	assert(player.state == player.PlayerState.INVENTORY)
	assert(equipment.toggle_item(sword))
	assert(stats.get_attack() == 15)
	assert(player.get_node("AnimatedSprite3D").animation == &"armed_idle_down")
	inventory_ui.close()
	assert(player.state == player.PlayerState.IDLE)

	print("Inventory checks passed: default items, healing, equipment and menu state.")
	quit()
