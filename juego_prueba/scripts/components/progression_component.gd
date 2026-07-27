class_name ProgressionComponent
extends Node

signal experience_changed(current_xp: int, xp_required: int)
signal level_changed(current_level: int)

var current_level := 1
var current_xp := 0
var xp_required := 100
var data: CharacterData
@onready var stats: PlayerStats = $"../PlayerStats"


func configure(character_data: CharacterData) -> void:
	data = character_data
	current_level = data.current_level
	current_xp = data.current_xp
	xp_required = data.xp_required
	_emit_changes()


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	current_xp += amount
	while current_xp >= xp_required:
		current_xp -= xp_required
		current_level += 1
		xp_required = 100 * current_level
		_apply_level_bonus()
	if data:
		data.current_level = current_level
		data.current_xp = current_xp
		data.xp_required = xp_required
		get_node("/root/CharacterSession").save_character()
	_emit_changes()


func _apply_level_bonus() -> void:
	if not data:
		return
	for stat in ["strength", "defense", "dexterity", "intelligence"]:
		data.base_stats[stat] = int(data.base_stats.get(stat, 0)) + 2
	data.base_stats.max_health = int(data.base_stats.get("max_health", 100)) + 10
	stats.configure(data.base_stats, false)
	level_changed.emit(current_level)


func _emit_changes() -> void:
	level_changed.emit(current_level)
	experience_changed.emit(current_xp, xp_required)
