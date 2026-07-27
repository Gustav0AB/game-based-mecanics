extends Area3D

signal damaged(amount: int, impact_direction: Vector3, source: Node)

@export var team: StringName
@export var invulnerability_duration := 0.0
@export var health_path: NodePath = ^"../HealthComponent"

var invulnerable_until_msec := 0
@onready var health = get_node(health_path)


func receive_hit(amount: int, impact_direction: Vector3, source: Node) -> void:
	var now := Time.get_ticks_msec()
	if health.dead or now < invulnerable_until_msec:
		return
	invulnerable_until_msec = now + int(invulnerability_duration * 1000.0)
	health.take_damage(amount)
	damaged.emit(amount, impact_direction, source)


func receive_damage(data: DamageData, impact_direction: Vector3, source: Node) -> void:
	var target: Node = health.get_parent()
	var amount: int = target.calculate_incoming_damage(data) if target.has_method("calculate_incoming_damage") else data.calculate(0, ElementSystem.Element.NONE, 0)
	receive_hit(amount, impact_direction, source)
