class_name PlayerStats
extends Node

signal stats_changed
signal mana_changed(current_mana: int, max_mana: int)

@export var base_attack := 10
@export var base_max_health := 100
@export var base_max_mana := 50

var base_stats: Dictionary = {}
var current_mana := 50

@onready var equipment: EquipmentComponent = $"../EquipmentComponent"
@onready var health = $"../HealthComponent"


func _ready() -> void:
	equipment.equipment_changed.connect(_refresh)
	base_stats = {
		"max_health": base_max_health,
		"max_mana": base_max_mana,
		"strength": 10,
		"defense": 10,
		"dexterity": 10,
		"intelligence": 10,
		"speed": 10,
		"physical_attack": base_attack,
		"magical_attack": 0,
		"elemental_damage": 0,
		"fire_damage": 0,
		"water_damage": 0,
		"light_damage": 0,
		"dark_damage": 0,
		"fire_resistance": 0,
		"water_resistance": 0,
		"light_resistance": 0,
		"dark_resistance": 0,
	}
	_refresh()


func get_attack() -> int:
	return get_stat(&"physical_attack")


func get_max_health() -> int:
	return get_stat(&"max_health")


func get_max_mana() -> int:
	return get_stat(&"max_mana")


func get_stat(stat: StringName) -> int:
	return int(base_stats.get(stat, 0)) + equipment.get_stat_bonus(stat)


func restore_mana(amount: int) -> void:
	current_mana = min(current_mana + amount, get_max_mana())
	mana_changed.emit(current_mana, get_max_mana())


func get_elemental_damage(element: int) -> int:
	if element == ElementSystem.Element.NONE:
		return 0
	var stat_name := StringName("%s_damage" % ElementSystem.name_of(element).to_lower())
	var total := get_stat(stat_name) + equipment.get_stat_bonus(&"elemental_damage")
	if equipment.elemental_soul and equipment.elemental_soul.element == element:
		total += equipment.elemental_soul.elemental_damage_bonus
	return total


func configure(values: Dictionary, restore := true) -> void:
	base_stats = values.duplicate(true)
	base_attack = int(base_stats.get("physical_attack", 10))
	base_max_health = int(base_stats.get("max_health", 100))
	base_max_mana = int(base_stats.get("max_mana", 50))
	_refresh()
	if restore:
		health.current_health = get_max_health()
		current_mana = get_max_mana()
		health.health_changed.emit(health.current_health, health.max_health)
	mana_changed.emit(current_mana, get_max_mana())


func _refresh() -> void:
	health.set_max_health(get_max_health())
	current_mana = min(current_mana, get_max_mana())
	mana_changed.emit(current_mana, get_max_mana())
	stats_changed.emit()
