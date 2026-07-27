class_name CharacterData
extends Resource

@export var character_name := "Ari"
@export_range(0, 2, 1) var gender := 0
@export var hair_style := 0
@export var hair_color := Color(0.08, 0.06, 0.05)
@export var eye_style := 0
@export var eye_color := Color(0.35, 0.2, 0.1)
@export var skin_tone := Color(0.95, 0.75, 0.6)
@export var class_id: StringName
@export var current_level := 1
@export var current_xp := 0
@export var xp_required := 100
@export var base_stats: Dictionary = {}
@export var inventory: Dictionary = {}
@export var equipped: Dictionary = {}
@export var item_enchantments: Array[Dictionary] = []
@export var current_health := 100
@export var current_mana := 50
@export var unlocked_elements: PackedStringArray
@export var activated_altars: PackedStringArray
@export var opened_chests: PackedStringArray
@export var current_scene := "res://scenes/world/small_meadow.tscn"
@export var player_position := Vector3.ZERO
