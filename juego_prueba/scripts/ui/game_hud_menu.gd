extends PanelContainer


func _ready() -> void:
	$Margin/Buttons/Inventory.pressed.connect(_open_inventory)
	$Margin/Buttons/Exit.pressed.connect(_exit_to_menu)


func _open_inventory() -> void:
	var inventory_ui := get_tree().get_first_node_in_group("inventory_ui")
	if inventory_ui:
		inventory_ui.open()


func _exit_to_menu() -> void:
	var player := get_tree().get_first_node_in_group("player")
	var session = get_node_or_null("/root/CharacterSession")
	if player and session and session.character_data:
		session.snapshot_player(player)
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
