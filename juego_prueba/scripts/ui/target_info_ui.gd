extends PanelContainer

var player: CharacterBody3D

@onready var name_label: Label = $Margin/VBox/Name
@onready var health_label: Label = $Margin/VBox/HealthLabel
@onready var health_bar: ProgressBar = $Margin/VBox/HealthBar


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	visible = false


func _process(_delta: float) -> void:
	var target = player.combat_target
	if not is_instance_valid(target) or player.global_position.distance_to(target.global_position) > player.attack_target_range * 2.0:
		player.combat_target = null
		visible = false
		return
	var health = target.get_node("HealthComponent")
	visible = not health.dead
	name_label.text = target.display_name
	health_bar.max_value = health.max_health
	health_bar.value = health.current_health
	health_label.text = "HP: %d / %d" % [health.current_health, health.max_health]
