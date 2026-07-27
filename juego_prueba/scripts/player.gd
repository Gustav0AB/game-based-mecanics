extends CharacterBody3D

enum FacingDirection { DOWN, UP, LEFT, RIGHT }
enum PlayerState { IDLE, WALK, RUN, ATTACK, INVENTORY }

const DIRECTION_NAMES := ["down", "up", "left", "right"]
const STATE_NAMES := ["idle", "walk", "run", "attack"]
const DIAGONAL_THRESHOLD := 0.414
const PROJECTILE_SCENE := preload("res://scenes/combat/projectile.tscn")
const WEAPON_TEXTURES := {
	&"basic_sword": preload("res://assets/equipment/sword.png"),
	&"iron_sword": preload("res://assets/equipment/sword.png"),
	&"basic_staff": preload("res://assets/equipment/staff.png"),
	&"basic_bow": preload("res://assets/equipment/bow.png"),
}
const ARMOR_TEXTURE := preload("res://assets/equipment/armor_chest.svg")

@export var walk_speed := 5.0
@export var run_speed := 7.5
@export var acceleration := 24.0
@export var deceleration := 30.0
@export var auto_run_delay := 5.0
@export var attack_distance := 0.9
@export var attack_target_range := 2.25
@export var attack_cooldown := 0.12
@export var click_arrival_distance := 0.25

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var facing := FacingDirection.DOWN
var movement_direction := "down"
var facing_world := Vector3.BACK
var state := PlayerState.IDLE
var attack_cooldown_remaining := 0.0
var held_direction := Vector2.ZERO
var held_direction_time := 0.0
var combat_target: CharacterBody3D
var damage_tween: Tween
var weapon_tween: Tween
var attack_fired := false
var click_destination := Vector3.ZERO
var click_move_active := false
var click_consumed_attack := false

@onready var camera_pivot: Node3D = $CameraPivot
@onready var animated_sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var attack_pivot: Node3D = $AttackPivot
@onready var attack_hitbox: Area3D = $AttackPivot/Hitbox
@onready var health = $HealthComponent
@onready var stats: PlayerStats = $PlayerStats
@onready var equipment: EquipmentComponent = $EquipmentComponent
@onready var weapon_sprite: Sprite3D = $CharacterAppearance/WeaponSprite
@onready var armor_sprite: Sprite3D = $CharacterAppearance/ArmorSprite
@onready var health_bar: ProgressBar = $HUD/MarginContainer/VBoxContainer/HealthBar
@onready var health_label: Label = $HUD/MarginContainer/VBoxContainer/HealthLabel
@onready var player_name_label: Label = $HUD/MarginContainer/VBoxContainer/PlayerName


func _ready() -> void:
	animated_sprite.frame_changed.connect(_on_animation_frame_changed)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	$Hurtbox.damaged.connect(_on_damaged)
	health.health_changed.connect(_update_health_ui)
	health.died.connect(_on_died)
	equipment.equipment_changed.connect(_update_equipment_visual)
	var character_session = get_node("/root/CharacterSession")
	if character_session.character_data:
		character_session.apply_to_player(self)
		player_name_label.text = character_session.character_data.character_name
	_update_equipment_visual()
	_update_health_ui(health.current_health, health.max_health)
	_update_visual_facing()
	_update_animation(PlayerState.IDLE)


func _physics_process(delta: float) -> void:
	attack_cooldown_remaining = max(attack_cooldown_remaining - delta, 0.0)
	if $HUD/DialoguePanel.active or state == PlayerState.INVENTORY:
		_update_run_hold(Vector2.ZERO, delta)
		velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
		_apply_gravity(delta)
		if state != PlayerState.INVENTORY:
			state = PlayerState.IDLE
		_update_visual_facing()
		_update_animation(PlayerState.IDLE)
		move_and_slide()
		return
	if state != PlayerState.ATTACK and Input.is_action_just_pressed("attack") and not click_consumed_attack and attack_cooldown_remaining == 0.0:
		_start_attack()
	click_consumed_attack = false

	if state == PlayerState.ATTACK:
		_update_run_hold(Vector2.ZERO, delta)
		velocity.x = move_toward(velocity.x, 0.0, deceleration * 2.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, deceleration * 2.0 * delta)
		_apply_gravity(delta)
		_update_visual_facing()
		move_and_slide()
		return

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if not input.is_zero_approx():
		click_move_active = false
	var target_direction := _camera_relative_direction(input) if not input.is_zero_approx() else _click_direction()
	var moving := not target_direction.is_zero_approx()
	var auto_running := _update_run_hold(input, delta)
	var running := not input.is_zero_approx() and (Input.is_action_pressed("run") or auto_running)
	var target_speed := run_speed if running else walk_speed
	var target_velocity := target_direction * target_speed
	var change_rate := acceleration if moving else deceleration

	velocity.x = move_toward(velocity.x, target_velocity.x, change_rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, change_rate * delta)
	_apply_gravity(delta)

	if moving:
		facing_world = target_velocity.normalized()
	_update_visual_facing()
	state = PlayerState.RUN if running else PlayerState.WALK if moving else PlayerState.IDLE
	_update_animation(state)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	var origin := camera.project_ray_origin(event.position)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + camera.project_ray_normal(event.position) * 1000.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		click_destination = hit.position
		click_move_active = true
		click_consumed_attack = true
		get_viewport().set_input_as_handled()


func _click_direction() -> Vector3:
	if not click_move_active:
		return Vector3.ZERO
	# ponytail: dirección recta; añadir NavigationAgent3D cuando los mapas tengan NavMesh.
	var offset := click_destination - global_position
	offset.y = 0.0
	if offset.length() <= click_arrival_distance:
		click_move_active = false
		return Vector3.ZERO
	return offset.normalized()


func _update_run_hold(input: Vector2, delta: float) -> bool:
	if input.is_zero_approx():
		held_direction = Vector2.ZERO
		held_direction_time = 0.0
		return false
	var direction := input.normalized()
	if held_direction.is_zero_approx() or held_direction.dot(direction) < 0.98:
		held_direction = direction
		held_direction_time = delta
	else:
		held_direction_time += delta
	return held_direction_time >= auto_run_delay


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta


func _camera_relative_direction(input: Vector2) -> Vector3:
	var forward := -camera_pivot.global_basis.z
	var right := camera_pivot.global_basis.x
	forward.y = 0.0
	right.y = 0.0
	return right.normalized() * input.x - forward.normalized() * input.y


func _update_facing(input: Vector2) -> void:
	if abs(input.x) > abs(input.y):
		facing = FacingDirection.RIGHT if input.x > 0.0 else FacingDirection.LEFT
	else:
		facing = FacingDirection.DOWN if input.y > 0.0 else FacingDirection.UP
	var horizontal: float = abs(input.x)
	var vertical: float = abs(input.y)
	if horizontal >= vertical * DIAGONAL_THRESHOLD and vertical >= horizontal * DIAGONAL_THRESHOLD:
		movement_direction = "%s_%s" % ["down" if input.y > 0.0 else "up", "right" if input.x > 0.0 else "left"]
	else:
		movement_direction = DIRECTION_NAMES[facing]


func _update_visual_facing() -> void:
	var camera_right := camera_pivot.global_basis.x.normalized()
	var camera_forward := -camera_pivot.global_basis.z.normalized()
	_update_facing(Vector2(facing_world.dot(camera_right), -facing_world.dot(camera_forward)))
	_update_weapon_overlay()


func _update_animation(next_state: int) -> void:
	var visual_state: int = PlayerState.IDLE if next_state == PlayerState.INVENTORY else next_state
	var direction: String = DIRECTION_NAMES[facing] if visual_state == PlayerState.ATTACK else movement_direction
	var prefix := "armed_" if equipment.weapon else ""
	var animation_name := StringName("%s%s_%s" % [prefix, STATE_NAMES[visual_state], direction])
	if animated_sprite.animation != animation_name:
		animated_sprite.play(animation_name)
	_update_weapon_overlay()


func _start_attack() -> void:
	if not equipment.weapon:
		return
	_acquire_attack_target()
	state = PlayerState.ATTACK
	attack_fired = false
	attack_hitbox.damage = stats.get_attack()
	attack_hitbox.damage_data = _build_damage()
	attack_pivot.position = facing_world * attack_distance + Vector3.UP * 0.75
	attack_hitbox.set_active(false)
	_update_animation(PlayerState.ATTACK)


func _animate_weapon() -> void:
	if not weapon_sprite.visible:
		return
	if weapon_tween and weapon_tween.is_valid():
		weapon_tween.kill()
	weapon_sprite.rotation.z = deg_to_rad(-45.0)
	weapon_tween = create_tween()
	weapon_tween.tween_property(weapon_sprite, "rotation:z", deg_to_rad(75.0), 0.18)
	weapon_tween.tween_property(weapon_sprite, "rotation:z", 0.0, 0.12)


func _update_equipment_visual() -> void:
	var weapon_id: StringName = equipment.weapon.id if equipment.weapon else &""
	weapon_sprite.texture = WEAPON_TEXTURES.get(weapon_id)
	_update_weapon_overlay()
	armor_sprite.texture = ARMOR_TEXTURE
	armor_sprite.visible = equipment.chest != null
	if equipment.chest:
		armor_sprite.modulate = {
			&"swordsman_chest": Color(0.62, 0.7, 0.78),
			&"archer_chest": Color(0.25, 0.52, 0.28),
			&"mage_robe": Color(0.38, 0.25, 0.68),
		}.get(equipment.chest.id, Color.WHITE)
	if state != PlayerState.ATTACK:
		_update_animation(state)


func _update_weapon_overlay() -> void:
	var weapon_id: StringName = equipment.weapon.id if equipment.weapon else &""
	var integrated_sword := weapon_id in [&"basic_sword", &"iron_sword"]
	weapon_sprite.visible = weapon_sprite.texture != null and not integrated_sword


func _acquire_attack_target() -> void:
	combat_target = null
	var nearest_distance := attack_target_range
	for enemy: Node in get_tree().get_nodes_in_group("enemies"):
		if not enemy is CharacterBody3D or enemy.get_node("HealthComponent").dead:
			continue
		var offset: Vector3 = enemy.global_position - global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance > 0.001 and distance <= nearest_distance:
			nearest_distance = distance
			combat_target = enemy
	if combat_target:
		facing_world = (combat_target.global_position - global_position).normalized()
		facing_world.y = 0.0
		facing_world = facing_world.normalized()
		_update_visual_facing()


func set_inventory_open(open: bool) -> void:
	state = PlayerState.INVENTORY if open else PlayerState.IDLE
	attack_hitbox.set_active(false)
	_update_animation(PlayerState.IDLE)


func _on_animation_frame_changed() -> void:
	if state == PlayerState.ATTACK:
		var ranged := _is_ranged_class()
		attack_hitbox.set_active(not ranged and animated_sprite.frame in [5, 6, 7])
		if ranged and animated_sprite.frame == 2 and not attack_fired:
			attack_fired = true
			_spawn_projectile()


func _on_animation_finished() -> void:
	if state != PlayerState.ATTACK:
		return
	attack_hitbox.set_active(false)
	attack_cooldown_remaining = attack_cooldown
	state = PlayerState.IDLE
	_update_animation(PlayerState.IDLE)


func _on_damaged(_amount: int, _impact_direction: Vector3, _source: Node) -> void:
	if damage_tween and damage_tween.is_valid():
		damage_tween.kill()
	animated_sprite.modulate = Color(1.0, 0.35, 0.35, 0.45)
	damage_tween = create_tween()
	damage_tween.tween_property(animated_sprite, "modulate", Color.WHITE, $Hurtbox.invulnerability_duration)


func _update_health_ui(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_label.text = "HP: %d / %d" % [current_health, max_health]


func _on_died() -> void:
	attack_hitbox.set_active(false)
	set_physics_process(false)
	animated_sprite.modulate = Color(0.35, 0.35, 0.35, 1.0)
	health_label.text = "Derrotado"


func _build_damage() -> DamageData:
	var data := DamageData.new()
	var character_session = get_node("/root/CharacterSession")
	if character_session.character_data and character_session.character_data.class_id == &"mage":
		data.magic_damage = stats.get_stat(&"magical_attack")
	else:
		data.physical_damage = stats.get_attack()
	data.element = stats.equipment.get_active_element()
	data.elemental_damage = stats.get_elemental_damage(data.element)
	data.source = self
	return data


func _is_ranged_class() -> bool:
	var data = get_node("/root/CharacterSession").character_data
	return data and data.class_id in [&"archer", &"mage"]


func _spawn_projectile() -> void:
	var projectile: CombatProjectile = PROJECTILE_SCENE.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = global_position + Vector3.UP * 0.9 + facing_world * 0.65
	projectile.direction = facing_world
	projectile.damage_data = _build_damage()
	projectile.team = &"player"
	var mesh: MeshInstance3D = projectile.get_node("MeshInstance3D")
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = ElementSystem.color_of(projectile.damage_data.element) if projectile.damage_data.element else Color("#f6d66b")
	material.emission_enabled = true
	material.emission = material.albedo_color
	mesh.material_override = material


func calculate_incoming_damage(data: DamageData) -> int:
	var resistance_name := StringName("%s_resistance" % ElementSystem.name_of(data.element).to_lower())
	var resistance: int = stats.get_stat(resistance_name) if data.element != ElementSystem.Element.NONE else 0
	return data.calculate(stats.get_stat(&"defense"), ElementSystem.Element.NONE, resistance)
