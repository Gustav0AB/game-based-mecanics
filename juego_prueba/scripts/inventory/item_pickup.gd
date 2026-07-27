extends Area3D

var item: ItemData


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var material := StandardMaterial3D.new()
	material.albedo_color = ElementSystem.color_of(item.element) if item and item.element else Color("#d8c36c")
	material.emission_enabled = true
	material.emission = material.albedo_color * 0.45
	$MeshInstance3D.material_override = material


func _on_body_entered(body: Node3D) -> void:
	var inventory: InventoryComponent = body.get_node_or_null("InventoryComponent")
	if inventory and inventory.add_item(item):
		queue_free()
