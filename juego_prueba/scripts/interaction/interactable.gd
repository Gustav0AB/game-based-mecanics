extends Area3D

@export var display_name := "Interactuar"
@export var dialogue_lines: PackedStringArray


func interact(_player: Node3D) -> void:
	var dialogue_ui = get_tree().get_first_node_in_group("dialogue_ui")
	if dialogue_ui:
		dialogue_ui.show_dialogue(dialogue_lines)
