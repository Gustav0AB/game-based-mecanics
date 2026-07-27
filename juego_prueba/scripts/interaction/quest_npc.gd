extends "res://scripts/interaction/interactable.gd"

@export var reward_item: ItemData


func interact(player: Node3D) -> void:
	var dialogue_ui = get_tree().get_first_node_in_group("dialogue_ui")
	var quest = get_tree().get_first_node_in_group("quest_manager")
	if not dialogue_ui or not quest:
		return
	match quest.state:
		quest.QuestState.NOT_STARTED:
			dialogue_ui.show_dialogue(PackedStringArray([
				"¿Vas hacia las ruinas?",
				"Vi varias criaturas cerca del puente.",
				"Si las derrotas, podré continuar mi camino.",
			]), quest.start)
		quest.QuestState.ACTIVE:
			dialogue_ui.show_dialogue(PackedStringArray([
				"Las criaturas siguen cerca del puente.",
				"Progreso: %d / %d." % [quest.current_count, quest.target_count],
			]))
		quest.QuestState.COMPLETED:
			dialogue_ui.show_dialogue(PackedStringArray([
				"Lo lograste.",
				"Ahora podré seguir adelante.",
				"Encontré esto cerca de las ruinas. Quizá te sea útil.",
				"Recibiste el Amuleto del explorador.",
			]), _turn_in.bind(player))
		quest.QuestState.TURNED_IN:
			dialogue_ui.show_dialogue(PackedStringArray(["Gracias. El camino vuelve a ser seguro."]))


func _turn_in(player: Node3D) -> void:
	var quest = get_tree().get_first_node_in_group("quest_manager")
	var inventory: InventoryComponent = player.get_node_or_null("InventoryComponent")
	if quest.state != quest.QuestState.COMPLETED or not inventory or not reward_item:
		return
	if inventory.add_item(reward_item) == 1:
		quest.turn_in()
