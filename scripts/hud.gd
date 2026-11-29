extends CanvasLayer
## HUD — надписи поверх игры. CanvasLayer рисуется отдельно от мира,
## поэтому не двигается вместе с камерой.

@onready var label: Label = $InventoryLabel


func _ready() -> void:
	# Подписываемся на сигнал инвентаря: при каждом изменении
	# Godot сам вызовет нашу функцию _on_inventory_changed.
	Inventory.changed.connect(_on_inventory_changed)
	_update_text()


func _on_inventory_changed(_resource_type: String, _new_amount: int) -> void:
	_update_text()


func _update_text() -> void:
	# Текст в игре на английском (язык игры на старте).
	label.text = "Wood: %d   Stone: %d" % [
		Inventory.get_amount("wood"),
		Inventory.get_amount("stone"),
	]
