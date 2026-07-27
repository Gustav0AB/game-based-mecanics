extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var player = load("res://scenes/player/player.tscn").instantiate()
	root.add_child(player)
	var sprite: AnimatedSprite3D = player.get_node("AnimatedSprite3D")
	var frames := sprite.sprite_frames

	for direction in ["down", "up", "left", "right"]:
		assert(frames.get_frame_count("idle_" + direction) == 8)
		assert(frames.get_frame_count("walk_" + direction) == 8)
		assert(frames.get_frame_count("run_" + direction) == 8)
		assert(frames.get_frame_count("armed_idle_" + direction) == 8)
		assert(frames.get_frame_count("armed_walk_" + direction) == 8)
		assert(frames.get_frame_count("armed_run_" + direction) == 8)
		assert(frames.get_frame_count("armed_attack_" + direction) == 12)
	var expected_textures := {
		"down": "south",
		"up": "north",
		"left": "west",
		"right": "east",
	}
	for direction: String in expected_textures:
		assert(frames.get_frame_texture("idle_" + direction, 0).resource_path == "res://assets/characters/silver_rogue_48x64_candidate/Original_young_androgynous_agile_fantasy_rogue_abu/animations/idle_unarmed/%s/frame_000.png" % expected_textures[direction])
		assert(frames.get_frame_texture("walk_" + direction, 0).resource_path == "res://assets/characters/silver_rogue_48x64_candidate/Original_young_androgynous_agile_fantasy_rogue_abu/animations/walk_unarmed_fluid/%s/frame_000.png" % expected_textures[direction])
		assert(frames.get_frame_texture("walk_" + direction, 1) != frames.get_frame_texture("walk_" + direction, 0))
	for direction in ["up_right", "up_left", "down_right", "down_left"]:
		assert(frames.get_frame_count("idle_" + direction) == 8)
		assert(frames.get_frame_count("armed_walk_" + direction) == 8)

	assert(InputMap.has_action("run"))
	assert(InputMap.action_get_events("move_up").any(func(event: InputEvent) -> bool: return event is InputEventJoypadMotion))
	assert(InputMap.action_get_events("move_up").any(func(event: InputEvent) -> bool: return event is InputEventJoypadButton))
	assert(InputMap.action_get_events("camera_left").any(func(event: InputEvent) -> bool: return event is InputEventJoypadMotion))
	assert(InputMap.action_get_events("run").any(func(event: InputEvent) -> bool: return event is InputEventJoypadButton))
	player.auto_run_delay = 5.0
	assert(not player.call("_update_run_hold", Vector2.UP, 4.9))
	assert(player.call("_update_run_hold", Vector2.UP, 0.2))
	assert(not player.call("_update_run_hold", Vector2.RIGHT, 0.1))
	player.call("_update_facing", Vector2.LEFT)
	player.call("_update_animation", 0)
	assert(sprite.animation == &"idle_left")
	player.call("_update_facing", Vector2.RIGHT)
	player.call("_update_animation", 2)
	assert(sprite.animation == &"run_right")
	player.call("_update_facing", Vector2(-1, -1).normalized())
	player.call("_update_animation", 1)
	assert(sprite.animation == &"walk_up_left")
	player.call("_update_facing", Vector2(1, 1).normalized())
	player.call("_update_animation", 2)
	assert(sprite.animation == &"run_down_right")
	player.click_destination = Vector3(3, 0, 4)
	player.click_move_active = true
	assert(player.call("_click_direction").is_equal_approx(Vector3(0.6, 0, 0.8)))
	player.click_destination = Vector3(0.1, 0, 0.1)
	assert(player.call("_click_direction") == Vector3.ZERO and not player.click_move_active)

	var pivot: Node3D = player.get_node("CameraPivot")
	pivot.call("_zoom", -1.0)
	assert(pivot.target_zoom == 13.5)
	pivot.target_zoom = pivot.min_zoom
	pivot.call("_zoom", -1.0)
	assert(pivot.target_zoom == pivot.min_zoom)
	player.facing_world = Vector3.BACK
	pivot.rotation.y = 0.0
	player.call("_update_visual_facing")
	player.call("_update_animation", 0)
	assert(sprite.animation == &"idle_down")
	pivot.rotation.y = PI / 2.0
	player.call("_update_visual_facing")
	player.call("_update_animation", 0)
	assert(sprite.animation == &"idle_left")
	pivot.rotation.y = PI
	player.call("_update_visual_facing")
	player.call("_update_animation", 0)
	assert(sprite.animation == &"idle_up")
	pivot.rotation.y = PI / 2.0
	var forward: Vector3 = player.call("_camera_relative_direction", Vector2.UP)
	var diagonal: Vector3 = player.call("_camera_relative_direction", Vector2(1, -1).normalized())
	assert(forward.is_equal_approx(Vector3.LEFT))
	assert(is_equal_approx(diagonal.length(), 1.0))

	print("Player checks passed: animations, run input, facing, camera-relative movement and click destination.")
	quit()
