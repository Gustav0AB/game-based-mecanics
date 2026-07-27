extends PanelContainer

var selected_item: ItemData
var player: CharacterBody3D
var inventory: InventoryComponent
var equipment: EquipmentComponent
var stats: PlayerStats
var health: Node

@onready var item_list: ItemList = $Margin/VBox/Content/ItemList
@onready var name_label: Label = $Margin/VBox/Content/Details/Name
@onready var description_label: Label = $Margin/VBox/Content/Details/Description
@onready var quantity_label: Label = $Margin/VBox/Content/Details/Quantity
@onready var action_button: Button = $Margin/VBox/Content/Details/Action
@onready var weapon_label: Label = $Margin/VBox/Footer/Equipment/Weapon
@onready var accessory_label: Label = $Margin/VBox/Footer/Equipment/Accessory
@onready var chest_label: Label = $Margin/VBox/Footer/Equipment/Chest
@onready var legs_label: Label = $Margin/VBox/Footer/Equipment/Legs
@onready var gloves_label: Label = $Margin/VBox/Footer/Equipment/Gloves
@onready var boots_label: Label = $Margin/VBox/Footer/Equipment/Boots
@onready var soul_label: Label = $Margin/VBox/Footer/Equipment/ElementalSoul
@onready var stats_label: Label = $Margin/VBox/Footer/Stats
@onready var feedback_label: Label = $Margin/VBox/Feedback
@onready var hint_label: Label = $Margin/VBox/Hint


func _ready() -> void:
	add_to_group("inventory_ui")
	visible = false
	player = get_tree().get_first_node_in_group("player")
	inventory = player.get_node("InventoryComponent")
	equipment = player.get_node("EquipmentComponent")
	stats = player.get_node("PlayerStats")
	health = player.get_node("HealthComponent")
	inventory.inventory_changed.connect(_refresh)
	equipment.equipment_changed.connect(_refresh)
	stats.stats_changed.connect(_refresh)
	health.health_changed.connect(_on_health_changed)
	item_list.item_selected.connect(_select_index)
	action_button.pressed.connect(_use_or_equip)
	_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.5):
		hint_label.text = "[Start] Cerrar"
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		hint_label.text = "[Tab / I] Cerrar"


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		_use_or_equip()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("inventory"):
		return
	if visible:
		close()
	elif player.state != player.PlayerState.ATTACK and not player.get_node("HUD/DialoguePanel").active:
		open()
	get_viewport().set_input_as_handled()


func open() -> void:
	visible = true
	player.set_inventory_open(true)
	feedback_label.text = ""
	_refresh()
	item_list.grab_focus()


func close() -> void:
	visible = false
	player.set_inventory_open(false)


func _refresh() -> void:
	if not is_instance_valid(inventory):
		return
	var selected_id: StringName = selected_item.id if selected_item else &""
	item_list.clear()
	selected_item = null
	for item in inventory.get_items():
		var equipped := " [Equipado]" if equipment.is_equipped(item) else ""
		var index := item_list.add_item("%s x%d%s" % [item.display_name, inventory.get_quantity(item.id), equipped])
		item_list.set_item_metadata(index, item.id)
		if item.id == selected_id:
			item_list.select(index)
			_select_index(index)
	weapon_label.text = "Arma: %s" % (equipment.weapon.display_name if equipment.weapon else "Ninguna")
	accessory_label.text = "Accesorio: %s" % (equipment.accessory.display_name if equipment.accessory else "Ninguno")
	chest_label.text = "Pecho: %s" % (equipment.chest.display_name if equipment.chest else "Ninguno")
	legs_label.text = "Piernas: %s" % (equipment.legs.display_name if equipment.legs else "Ninguno")
	gloves_label.text = "Guantes: %s" % (equipment.gloves.display_name if equipment.gloves else "Ninguno")
	boots_label.text = "Botas: %s" % (equipment.boots.display_name if equipment.boots else "Ningunas")
	soul_label.text = "Alma: %s" % (equipment.elemental_soul.display_name if equipment.elemental_soul else "Ninguna")
	stats_label.text = "HP: %d / %d\nMP: %d / %d\nAtaque: %d\nAtaque mágico: %d\nDefensa: %d\nFUE %d/%d  AGUA %d/%d\nLUZ %d/%d  OSC %d/%d" % [
		health.current_health, health.max_health, stats.current_mana, stats.get_max_mana(),
		stats.get_attack(), stats.get_stat(&"magical_attack"), stats.get_stat(&"defense"),
		stats.get_elemental_damage(ElementSystem.Element.FIRE), stats.get_stat(&"fire_resistance"),
		stats.get_elemental_damage(ElementSystem.Element.WATER), stats.get_stat(&"water_resistance"),
		stats.get_elemental_damage(ElementSystem.Element.LIGHT), stats.get_stat(&"light_resistance"),
		stats.get_elemental_damage(ElementSystem.Element.DARK), stats.get_stat(&"dark_resistance"),
	]
	if item_list.item_count == 0:
		_clear_details()
	elif not selected_item:
		item_list.select(0)
		_select_index(0)


func _select_index(index: int) -> void:
	var item_id: StringName = item_list.get_item_metadata(index)
	selected_item = inventory.entries[item_id].item
	name_label.text = selected_item.display_name
	description_label.text = selected_item.description
	quantity_label.text = "Cantidad: %d" % inventory.get_quantity(selected_item.id)
	action_button.visible = selected_item.item_type not in [ItemData.ItemType.KEY_ITEM, ItemData.ItemType.MATERIAL]
	if selected_item.item_type == ItemData.ItemType.CONSUMABLE:
		action_button.text = "Usar"
	else:
		action_button.text = "Desequipar" if equipment.is_equipped(selected_item) else "Equipar"


func _use_or_equip() -> void:
	if not selected_item:
		return
	if selected_item.item_type == ItemData.ItemType.CONSUMABLE:
		inventory.use_item(selected_item, health, stats)
		feedback_label.text = inventory.last_message
	else:
		equipment.toggle_item(selected_item)
		feedback_label.text = "%s actualizado · HP %d · ATQ %d · MAG %d · DEF %d" % [
			selected_item.display_name,
			stats.get_max_health(),
			stats.get_attack(),
			stats.get_stat(&"magical_attack"),
			stats.get_stat(&"defense"),
		]
	_refresh()


func _on_health_changed(_current: int, _maximum: int) -> void:
	_refresh()


func _clear_details() -> void:
	name_label.text = "Inventario vacío"
	description_label.text = ""
	quantity_label.text = ""
	action_button.visible = false
