extends Control

const WORLD := "res://scenes/world/small_meadow.tscn"


func _ready() -> void:
	$Menu/Margin/Options/Play.pressed.connect(_start_game)
	$Menu/Margin/Options/Controls.pressed.connect(_show_controls)
	$Menu/Margin/Options/Quit.pressed.connect(get_tree().quit)
	$Controls/Margin/Content/Back.pressed.connect(_show_menu)
	$Menu/Margin/Options/Play.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and $Controls.visible:
		_show_menu()
		get_viewport().set_input_as_handled()


func _start_game() -> void:
	CharacterSession.create_default_character()
	get_tree().change_scene_to_file(WORLD)


func _show_controls() -> void:
	$Menu.visible = false
	$Controls.visible = true
	$Controls/Margin/Content/Back.grab_focus()


func _show_menu() -> void:
	$Controls.visible = false
	$Menu.visible = true
	$Menu/Margin/Options/Play.grab_focus()
