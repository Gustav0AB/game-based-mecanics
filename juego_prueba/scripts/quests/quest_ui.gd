extends PanelContainer

@onready var quest = get_tree().get_first_node_in_group("quest_manager")
@onready var title_label: Label = $MarginContainer/VBoxContainer/Title
@onready var description_label: Label = $MarginContainer/VBoxContainer/Description
@onready var progress_label: Label = $MarginContainer/VBoxContainer/Progress


func _ready() -> void:
	visible = true
	quest.state_changed.connect(_on_state_changed)
	quest.progress_changed.connect(_on_progress_changed)
	_on_state_changed(quest.state)


func _on_state_changed(state: int) -> void:
	visible = true
	title_label.text = "Misiones"
	match state:
		quest.QuestState.NOT_STARTED:
			description_label.text = "No hay misiones"
			progress_label.text = ""
		quest.QuestState.ACTIVE:
			description_label.text = quest.description
			progress_label.text = "%d / %d" % [quest.current_count, quest.target_count]
		quest.QuestState.COMPLETED:
			description_label.text = "Objetivo completado"
			progress_label.text = "Regresa con el Explorador."
		quest.QuestState.TURNED_IN:
			description_label.text = "Misión completada"
			progress_label.text = "Recibiste el Amuleto del explorador."
			_hide_later()


func _on_progress_changed(current: int, target: int) -> void:
	progress_label.text = "%d / %d" % [current, target]


func _hide_later() -> void:
	await get_tree().create_timer(3.0).timeout
	if quest.state == quest.QuestState.TURNED_IN:
		description_label.text = "No hay misiones"
		progress_label.text = ""
