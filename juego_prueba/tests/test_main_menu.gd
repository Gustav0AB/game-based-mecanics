extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var menu = load("res://scenes/ui/main_menu.tscn").instantiate()
	root.add_child(menu)
	var options: VBoxContainer = menu.get_node("Menu/Margin/Options")
	assert(options.get_child_count() == 3)
	assert(options.get_node("Play").text == "Jugar")
	assert(menu.WORLD == "res://scenes/world/small_meadow.tscn")
	assert(not menu.has_node("ScenarioTitle"))
	menu.call("_show_controls")
	assert(menu.get_node("Controls").visible and not menu.get_node("Menu").visible)
	menu.call("_show_menu")
	assert(menu.get_node("Menu").visible)

	print("Main menu checks passed: clean options, controls and new meadow target.")
	quit()
