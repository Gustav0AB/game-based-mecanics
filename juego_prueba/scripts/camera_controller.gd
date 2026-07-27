extends Node3D

@export var mouse_sensitivity := 0.004
@export var keyboard_speed := 1.8
@export var smoothing := 12.0
@export var min_zoom := 7.0
@export var max_zoom := 20.0
@export var zoom_step := 1.5

var target_yaw := 0.0
var target_zoom := 15.0
var dragging := false
@onready var interaction_prompt: Label = $"../HUD/InteractionPrompt"
@onready var spring_arm: SpringArm3D = $SpringArm3D


func _ready() -> void:
	target_yaw = rotation.y
	target_zoom = spring_arm.spring_length


func _input(event: InputEvent) -> void:
	var inventory_ui = get_tree().get_first_node_in_group("inventory_ui")
	if inventory_ui and inventory_ui.visible:
		if dragging:
			dragging = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		dragging = event.pressed
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if dragging else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_zoom(-1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0)
	elif event is InputEventMouseMotion and dragging:
		target_yaw -= event.relative.x * mouse_sensitivity


func _zoom(direction: float) -> void:
	target_zoom = clampf(target_zoom + direction * zoom_step, min_zoom, max_zoom)


func _process(delta: float) -> void:
	var dialogue = get_tree().get_first_node_in_group("dialogue_ui")
	var inventory_ui = get_tree().get_first_node_in_group("inventory_ui")
	if (not dialogue or not dialogue.active) and (not inventory_ui or not inventory_ui.visible) and not interaction_prompt.visible:
		target_yaw += Input.get_axis("camera_left", "camera_right") * keyboard_speed * delta
	rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-smoothing * delta))
	spring_arm.spring_length = lerpf(spring_arm.spring_length, target_zoom, 1.0 - exp(-smoothing * delta))
