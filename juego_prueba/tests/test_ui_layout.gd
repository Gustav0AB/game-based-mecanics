extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var menu = load("res://scenes/ui/main_menu.tscn").instantiate()
	root.add_child(menu)
	await process_frame
	assert(menu.get_node("Background") is TextureRect)
	assert(menu.get_node("Menu").visible)
	assert(not menu.has_node("ScenarioTitle"))
	assert(not ResourceLoader.exists("res://scenes/ui/character_creator.tscn"))

	var world = load("res://scenes/world/small_meadow.tscn").instantiate()
	root.add_child(world)
	await process_frame
	assert(world.get_node("Player/HUD/InventoryUI") is Control)
	assert(world.get_node("Tiles").get_child_count() == 169)
	assert(world.get_node("Enemies").get_child_count() == 6)

	print("UI layout checks passed: rebuilt menu, removed creator and compact meadow.")
	quit()
