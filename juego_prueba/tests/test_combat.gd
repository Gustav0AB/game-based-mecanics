extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.get_node("CharacterSession").create_default_character()
	var player = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(player)
	player.set_physics_process(false)

	assert(InputMap.has_action("attack"))
	var sprite: AnimatedSprite3D = player.get_node("AnimatedSprite3D")
	for direction in ["down", "up", "left", "right"]:
		assert(sprite.sprite_frames.get_frame_count("armed_attack_" + direction) == 12)

	var sword: ItemData = load("res://resources/items/classes/basic_sword.tres")
	assert(player.get_node("EquipmentComponent").toggle_item(sword))
	player.facing_world = Vector3.RIGHT
	player.call("_update_visual_facing")
	player.call("_start_attack")
	assert(sprite.animation == &"armed_attack_right")
	assert(player.get_node("AttackPivot/Hitbox").damage == 15)
	sprite.frame = 5
	assert(player.get_node("AttackPivot/Hitbox").active)
	sprite.frame = 8
	assert(not player.get_node("AttackPivot/Hitbox").active)
	player.call("_on_animation_finished")
	assert(player.get_node("EquipmentComponent").toggle_item(sword))
	player.call("_start_attack")
	assert(player.state == player.PlayerState.IDLE)
	assert(sprite.animation == &"idle_right")

	var damage := DamageData.new()
	damage.physical_damage = 10
	assert(damage.calculate(3, ElementSystem.Element.NONE, 0) == 7)
	damage.element = ElementSystem.Element.FIRE
	damage.elemental_damage = 8
	assert(damage.calculate(3, ElementSystem.Element.NONE, 0) > 7)

	var slime = load("res://scenes/enemies/meadow_slime.tscn").instantiate()
	root.add_child(slime)
	slime.set_physics_process(false)
	assert(slime.is_in_group("enemies"))
	assert(slime.display_name == "Slime")
	assert(slime.get_node("HealthComponent").max_health == 25)
	assert(slime.get_node("AnimatedSprite3D").sprite_frames.get_frame_count("attack") == 6)

	print("Combat checks passed: armed states, attack frames, damage and meadow slime.")
	quit()
