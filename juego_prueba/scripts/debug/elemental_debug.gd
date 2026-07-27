extends Node

const DEBUG_ITEMS := {
	KEY_F2: &"health_potion",
	KEY_F3: &"fire_soul",
	KEY_F4: &"water_soul",
	KEY_F5: &"light_soul",
	KEY_F6: &"dark_soul",
}


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event.pressed or event.echo:
		return
	var player := get_parent()
	if event.physical_keycode == KEY_F1:
		player.get_node("ProgressionComponent").add_xp(100)
	elif DEBUG_ITEMS.has(event.physical_keycode):
		var session = get_node("/root/CharacterSession")
		player.get_node("InventoryComponent").add_item(session.get_item(DEBUG_ITEMS[event.physical_keycode]))
