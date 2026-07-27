class_name CombatProjectile
extends Area3D

@export var speed := 12.0
@export var lifetime := 2.0
var direction := Vector3.FORWARD
var damage_data: DamageData
var team: StringName


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta


func _on_area_entered(area: Area3D) -> void:
	if area.get("team") == team or not area.has_method("receive_damage"):
		return
	area.receive_damage(damage_data, direction * 2.5, damage_data.source)
	queue_free()
