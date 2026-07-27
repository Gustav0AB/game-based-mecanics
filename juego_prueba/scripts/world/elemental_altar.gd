extends "res://scripts/interaction/interactable.gd"

@export var altar_id: StringName
@export var soul: ItemData


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = ElementSystem.color_of(soul.element) if soul else Color.WHITE
	material.emission_enabled = true
	material.emission = material.albedo_color * 0.6
	$Soul.material_override = material


func interact(player: Node3D) -> void:
	var session = get_node("/root/CharacterSession")
	var data: CharacterData = session.character_data
	var dialogue = get_tree().get_first_node_in_group("dialogue_ui")
	if altar_id in data.activated_altars:
		dialogue.show_dialogue(PackedStringArray(["El altar ya fue activado."]))
		return
	if player.get_node("InventoryComponent").add_item(soul) == 0:
		dialogue.show_dialogue(PackedStringArray(["No puedes llevar esta alma."]))
		return
	data.activated_altars.append(String(altar_id))
	if soul.item_type == ItemData.ItemType.ELEMENTAL_SOUL:
		var element_name := ElementSystem.name_of(soul.element).to_lower()
		if element_name not in data.unlocked_elements:
			data.unlocked_elements.append(element_name)
	session.snapshot_player(player)
	dialogue.show_dialogue(PackedStringArray(["Obtuviste: %s." % soul.display_name]))
