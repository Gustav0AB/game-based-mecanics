class_name MeadowSlime
extends CharacterBody3D

enum State { IDLE, CHASE, ATTACK, HURT, DEAD }

@export var movement_speed := 2.0
@export var display_name := "Slime"
@export var detection_range := 5.0
@export var attack_range := 1.25
@export var attack_damage := 8
@export var xp_reward := 15

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var state := State.IDLE
var target: CharacterBody3D
var attack_ready := true
var bob_phase := randf() * TAU

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var health = $HealthComponent
@onready var hitbox: Area3D = $AttackHitbox


func _ready() -> void:
	$DetectionArea/CollisionShape3D.shape.radius = detection_range
	$DetectionArea.body_entered.connect(_on_body_entered)
	$DetectionArea.body_exited.connect(_on_body_exited)
	$Hurtbox.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	hitbox.damage = attack_damage
	sprite.play(&"idle")


func _physics_process(delta: float) -> void:
	if state in [State.IDLE, State.CHASE]:
		var pulse := sin(Time.get_ticks_msec() * 0.001 * (9.0 if state == State.CHASE else 4.0) + bob_phase)
		sprite.scale = Vector3(1.0 - pulse * 0.04, 1.0 + pulse * 0.07, 1.0)
	if not is_on_floor():
		velocity.y -= gravity * delta
	if state in [State.ATTACK, State.HURT, State.DEAD]:
		move_and_slide()
		return
	if not is_instance_valid(target):
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, movement_speed * 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, movement_speed * 4.0 * delta)
		_play(&"idle")
	else:
		var direction := target.global_position - global_position
		direction.y = 0.0
		if direction.length() <= attack_range and attack_ready:
			_attack(direction.normalized())
		else:
			state = State.CHASE
			velocity.x = direction.normalized().x * movement_speed
			velocity.z = direction.normalized().z * movement_speed
			_play(&"walk")
	move_and_slide()


func _play(animation: StringName) -> void:
	if sprite.animation != animation:
		sprite.play(animation)


func _attack(direction: Vector3) -> void:
	state = State.ATTACK
	attack_ready = false
	velocity = Vector3.ZERO
	hitbox.position = direction * 0.7 + Vector3.UP * 0.45
	sprite.play(&"attack")
	var squash := create_tween()
	squash.tween_property(sprite, "scale", Vector3(1.2, 0.72, 1.0), 0.16)
	squash.tween_property(sprite, "scale", Vector3(0.82, 1.3, 1.0), 0.12)
	squash.tween_property(sprite, "scale", Vector3.ONE, 0.22)
	await get_tree().create_timer(0.25).timeout
	if state != State.ATTACK:
		return
	hitbox.set_active(true)
	await get_tree().create_timer(0.2).timeout
	hitbox.set_active(false)
	await get_tree().create_timer(0.35).timeout
	if state == State.ATTACK:
		state = State.CHASE if is_instance_valid(target) else State.IDLE
	attack_ready = true


func _on_damaged(_amount: int, impact: Vector3, _source: Node) -> void:
	if state == State.DEAD:
		return
	state = State.HURT
	hitbox.set_active(false)
	velocity = impact
	sprite.play(&"hurt")
	await get_tree().create_timer(0.2).timeout
	if state == State.HURT:
		state = State.CHASE if is_instance_valid(target) else State.IDLE
		attack_ready = true


func _on_died() -> void:
	state = State.DEAD
	hitbox.set_active(false)
	if is_instance_valid(target):
		target.get_node("ProgressionComponent").add_xp(xp_reward)
	$CollisionShape3D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape3D.set_deferred("disabled", true)
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "scale", Vector3(1.25, 0.1, 1.0), 0.3)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	await tween.finished
	queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		target = body as CharacterBody3D


func _on_body_exited(body: Node3D) -> void:
	if body == target:
		target = null


func calculate_incoming_damage(data: DamageData) -> int:
	return data.calculate(0, ElementSystem.Element.NONE, 0)
