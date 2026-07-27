extends PanelContainer

signal dialogue_finished

var active := false
var lines: PackedStringArray
var line_index := 0
var started_frame := 0
var completion: Callable

@onready var dialogue_label: Label = $MarginContainer/VBoxContainer/DialogueLabel
@onready var continue_hint: Label = $MarginContainer/VBoxContainer/ContinueHint


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.5):
		continue_hint.text = "[X / □] Continuar"
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		continue_hint.text = "[E] Continuar"


func show_dialogue(new_lines: PackedStringArray, on_finished := Callable()) -> void:
	if new_lines.is_empty():
		if on_finished.is_valid():
			on_finished.call()
		return
	lines = new_lines
	line_index = 0
	completion = on_finished
	started_frame = Engine.get_process_frames()
	active = true
	visible = true
	dialogue_label.text = lines[line_index]


func _unhandled_input(event: InputEvent) -> void:
	if active and Engine.get_process_frames() != started_frame and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	line_index += 1
	if line_index < lines.size():
		dialogue_label.text = lines[line_index]
	else:
		active = false
		visible = false
		dialogue_finished.emit()
		if completion.is_valid():
			completion.call()
