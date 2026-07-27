extends Area3D

var nearby: Array[Area3D] = []
var current: Area3D
var using_gamepad := false

@onready var dialogue_ui = $"../HUD/DialoguePanel"
@onready var prompt_label: Label = $"../HUD/InteractionPrompt"


func _ready() -> void:
	using_gamepad = not Input.get_connected_joypads().is_empty()
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.5):
		using_gamepad = true
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		using_gamepad = false


func _process(_delta: float) -> void:
	current = _closest_interactable()
	var inventory_ui = get_tree().get_first_node_in_group("inventory_ui")
	prompt_label.visible = current != null and not dialogue_ui.active and (not inventory_ui or not inventory_ui.visible)
	if prompt_label.visible:
		prompt_label.text = "%s %s" % ["[X / □]" if using_gamepad else "[E]", current.get("display_name")]


func _unhandled_input(event: InputEvent) -> void:
	var inventory_ui = get_tree().get_first_node_in_group("inventory_ui")
	if not dialogue_ui.active and (not inventory_ui or not inventory_ui.visible) and current and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		current.call("interact", get_parent())


func _closest_interactable() -> Area3D:
	var closest: Area3D
	var closest_distance := INF
	for interactable in nearby:
		if not is_instance_valid(interactable):
			continue
		var distance := global_position.distance_squared_to(interactable.global_position)
		if distance < closest_distance:
			closest = interactable
			closest_distance = distance
	return closest


func _on_area_entered(area: Area3D) -> void:
	if area.has_method("interact"):
		nearby.append(area)


func _on_area_exited(area: Area3D) -> void:
	nearby.erase(area)
