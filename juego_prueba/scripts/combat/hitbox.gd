extends Area3D

signal hit_landed(hurtbox: Area3D)

@export var damage := 10
@export var knockback_strength := 3.5
@export var team: StringName

var active := false
var hit_targets: Dictionary = {}
var damage_data: DamageData

@onready var collision_shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	set_active(false)


func set_active(value: bool) -> void:
	active = value
	if value:
		hit_targets.clear()
	set_deferred("monitoring", value)
	collision_shape.set_deferred("disabled", not value)


func _on_area_entered(hurtbox: Area3D) -> void:
	if not active or not hurtbox.has_method("receive_hit") or hurtbox.get("team") == team:
		return
	var target_id := hurtbox.get_instance_id()
	if hit_targets.has(target_id):
		return
	hit_targets[target_id] = true
	var impact_direction := (hurtbox.global_position - global_position).normalized() * knockback_strength
	if damage_data and hurtbox.has_method("receive_damage"):
		damage_data.source = owner
		hurtbox.call("receive_damage", damage_data, impact_direction, owner)
	else:
		hurtbox.call("receive_hit", damage, impact_direction, owner)
	hit_landed.emit(hurtbox)
