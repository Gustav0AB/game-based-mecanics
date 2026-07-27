extends Node

signal state_changed(state: int)
signal progress_changed(current: int, target: int)

enum QuestState { NOT_STARTED, ACTIVE, COMPLETED, TURNED_IN }

@export var quest_id: StringName = &"quest"
@export var title := "Camino a las ruinas"
@export var description := "Derrota criaturas cerca del puente"
@export var target_tag: StringName = &"bridge_creature"
@export var target_count := 3

var current_count := 0
var state := QuestState.NOT_STARTED


func _ready() -> void:
	get_tree().node_added.connect(_register_enemy)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		_register_enemy(enemy)


func start() -> void:
	if state != QuestState.NOT_STARTED:
		return
	state = QuestState.ACTIVE
	state_changed.emit(state)
	progress_changed.emit(current_count, target_count)


func turn_in() -> void:
	if state != QuestState.COMPLETED:
		return
	state = QuestState.TURNED_IN
	state_changed.emit(state)


func _register_enemy(node: Node) -> void:
	if not node.has_signal("enemy_defeated"):
		return
	var callback := Callable(self, "_on_enemy_defeated")
	if not node.is_connected("enemy_defeated", callback):
		node.connect("enemy_defeated", callback)


func _on_enemy_defeated(enemy_tag: StringName) -> void:
	if state != QuestState.ACTIVE or enemy_tag != target_tag:
		return
	current_count = min(current_count + 1, target_count)
	progress_changed.emit(current_count, target_count)
	if current_count == target_count:
		state = QuestState.COMPLETED
		state_changed.emit(state)
