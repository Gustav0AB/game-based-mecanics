extends CanvasLayer

@onready var player = get_parent()
@onready var health = player.get_node("HealthComponent")
@onready var stats: PlayerStats = player.get_node("PlayerStats")
@onready var progression: ProgressionComponent = player.get_node("ProgressionComponent")


func _ready() -> void:
	health.health_changed.connect(_update_health)
	stats.mana_changed.connect(_update_mana)
	progression.level_changed.connect(_update_level)
	progression.experience_changed.connect(_update_experience)
	stats.equipment.equipment_changed.connect(_update_element)
	_update_health(health.current_health, health.max_health)
	_update_mana(stats.current_mana, stats.get_max_mana())
	_update_level(progression.current_level)
	_update_experience(progression.current_xp, progression.xp_required)
	_update_element()


func _update_health(current: int, maximum: int) -> void:
	$MarginContainer/VBoxContainer/HealthLabel.text = "HP: %d / %d" % [current, maximum]
	$MarginContainer/VBoxContainer/HealthBar.max_value = maximum
	$MarginContainer/VBoxContainer/HealthBar.value = current


func _update_mana(current: int, maximum: int) -> void:
	$MarginContainer/VBoxContainer/ManaLabel.text = "MP: %d / %d" % [current, maximum]
	$MarginContainer/VBoxContainer/ManaBar.max_value = maximum
	$MarginContainer/VBoxContainer/ManaBar.value = current


func _update_level(level: int) -> void:
	$MarginContainer/VBoxContainer/LevelLabel.text = "LV. %d" % level


func _update_experience(current: int, required: int) -> void:
	$MarginContainer/VBoxContainer/XPBar.max_value = required
	$MarginContainer/VBoxContainer/XPBar.value = current
	$MarginContainer/VBoxContainer/XPLabel.text = "%d / %d XP" % [current, required]


func _update_element() -> void:
	var element := stats.equipment.get_active_element()
	$MarginContainer/VBoxContainer/ElementLabel.text = "● %s" % ElementSystem.name_of(element)
	$MarginContainer/VBoxContainer/ElementLabel.modulate = ElementSystem.color_of(element)
