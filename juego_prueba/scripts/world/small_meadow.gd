extends Node3D

const GRASS_V1 := preload("res://assets/map_kits/meadow/tiles/grass_v1/grass_v1/rotations/unknown.png")
const GRASS_V2 := preload("res://assets/map_kits/meadow/tiles/grass_v2/grass_v2/rotations/unknown.png")
const TREE := preload("res://assets/map_kits/meadow/objects/tree.png")
const BUSH := preload("res://assets/map_kits/meadow/objects/bush.png")
const ROCK := preload("res://assets/map_kits/meadow/objects/rock.png")
const SLIME := preload("res://scenes/enemies/meadow_slime.tscn")


func _ready() -> void:
	for x in range(-6, 7):
		for z in range(-6, 7):
			var tile := Sprite3D.new()
			tile.texture = GRASS_V2 if posmod(x * 7 + z * 11, 9) == 0 else GRASS_V1
			tile.position = Vector3(x * 1.55, 0.02, z * 1.55)
			tile.rotation_degrees = Vector3(-90.0, 0.0, posmod(x * 3 + z, 4) * 90.0)
			tile.pixel_size = 1.55 / 48.0
			tile.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
			tile.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			$Tiles.add_child(tile)
	for position in [Vector3(-7, 0, -7), Vector3(7, 0, -7), Vector3(-7, 0, 7), Vector3(7, 0, 7), Vector3(-7, 0, 0), Vector3(7, 0, 0)]:
		_add_object(TREE, position, 0.042, 2.32, 0.9)
	for position in [Vector3(-4.5, 0, -5), Vector3(4.5, 0, 4), Vector3(-5, 0, 4)]:
		_add_object(BUSH, position, 0.018, 0.55, 0.35)
	for position in [Vector3(4.2, 0, -4.5), Vector3(-4, 0, 2.5), Vector3(5.2, 0, 1.5)]:
		_add_object(ROCK, position, 0.018, 0.45, 0.4)
	for position in [Vector3(-5, 0.1, -8), Vector3(0, 0.1, -8), Vector3(5, 0.1, -8), Vector3(-8, 0.1, 4), Vector3(8, 0.1, -3), Vector3(0, 0.1, 8)]:
		var slime := SLIME.instantiate()
		slime.position = position
		$Enemies.add_child(slime)


func _add_object(texture: Texture2D, at: Vector3, pixel_size: float, height: float, radius: float) -> void:
	var body := StaticBody3D.new()
	body.position = at
	body.collision_layer = 1
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.position.y = height
	sprite.pixel_size = pixel_size
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	body.add_child(sprite)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height * 1.4
	collision.position.y = shape.height * 0.5
	collision.shape = shape
	body.add_child(collision)
	$Objects.add_child(body)
