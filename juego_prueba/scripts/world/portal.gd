extends "res://scripts/interaction/interactable.gd"

@export_file("*.tscn") var target_scene: String
@export var portal_color := Color.WHITE


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = portal_color
	material.emission_enabled = true
	material.emission = portal_color * 0.7
	$MeshInstance3D.material_override = material


func interact(player: Node3D) -> void:
	if target_scene.is_empty():
		return
	var session = get_node("/root/CharacterSession")
	session.snapshot_player(player)
	session.character_data.current_scene = target_scene
	session.character_data.player_position = Vector3.ZERO
	session.save_character()
	get_tree().change_scene_to_file(target_scene)
