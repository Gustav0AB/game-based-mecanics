extends TextureRect

@export var drift := Vector2(12.0, 7.0)
@export var cycle_seconds := 18.0
var elapsed := 0.0


func _ready() -> void:
	pivot_offset = size * 0.5
	resized.connect(func() -> void: pivot_offset = size * 0.5)
	scale = Vector2.ONE * 1.04


func _process(delta: float) -> void:
	elapsed += delta / cycle_seconds * TAU
	position = Vector2(sin(elapsed), cos(elapsed * 0.73)) * drift
	modulate = Color(1.0, 0.98 + sin(elapsed * 0.5) * 0.02, 0.94 + sin(elapsed * 0.5) * 0.03)
