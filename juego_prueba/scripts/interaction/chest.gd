extends "res://scripts/interaction/interactable.gd"

@export var reward_item: ItemData
@export_range(1, 99, 1) var reward_quantity := 1
@export var chest_id: StringName
var opened := false


func _ready() -> void:
	if chest_id.is_empty():
		var scene_path := get_tree().current_scene.scene_file_path if get_tree().current_scene else "runtime"
		chest_id = StringName("%s:%s" % [scene_path, get_path()])
	var session = get_node_or_null("/root/CharacterSession")
	opened = session and session.character_data and chest_id in session.character_data.opened_chests
	if opened:
		get_node("../Lid").rotation_degrees.x = -35.0


func interact(player: Node3D) -> void:
	var dialogue_ui = get_tree().get_first_node_in_group("dialogue_ui")
	if not dialogue_ui:
		return
	if opened:
		dialogue_ui.show_dialogue(PackedStringArray(["El cofre está vacío."]))
		return
	var inventory: InventoryComponent = player.get_node_or_null("InventoryComponent")
	if not inventory or not reward_item:
		dialogue_ui.show_dialogue(PackedStringArray(["El cofre no contiene nada."]))
		return
	var added := inventory.add_item(reward_item, reward_quantity)
	if added == 0:
		dialogue_ui.show_dialogue(PackedStringArray(["No puedes llevar más %s." % reward_item.display_name]))
		return
	opened = true
	var session = get_node_or_null("/root/CharacterSession")
	if session and session.character_data:
		session.character_data.opened_chests.append(String(chest_id))
		session.snapshot_player(player)
	get_node("../Lid").rotation_degrees.x = -35.0
	dialogue_ui.show_dialogue(PackedStringArray(["Obtuviste: %s x%d." % [reward_item.display_name, added]]))
