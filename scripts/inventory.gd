extends Node
## Инвентарь игрока. Этот скрипт подключён как Autoload (синглтон):
## Project > Project Settings > Globals > Autoload, имя "Inventory".
## Поэтому из любого другого скрипта можно написать Inventory.add("wood", 1),
## и не нужно искать узел инвентаря в дереве сцены.

## Сигнал срабатывает каждый раз, когда количество ресурса меняется.
## На него подписан HUD, чтобы обновить надпись на экране.
signal changed(resource_type: String, new_amount: int)

## Сколько чего у игрока. Ключ — название ресурса, значение — количество.
## Пока только два ресурса, остальные (ракушки, рыба...) добавим позже.
var items: Dictionary = {
	"wood": 0,
	"stone": 0,
}


## Добавить ресурс (amount может быть и отрицательным — так будем тратить).
func add(resource_type: String, amount: int) -> void:
	# get(ключ, 0) вернёт 0, если такого ресурса ещё нет в словаре.
	items[resource_type] = items.get(resource_type, 0) + amount
	changed.emit(resource_type, items[resource_type])
	print("Inventory: ", resource_type, " = ", items[resource_type])


## Узнать, сколько у игрока ресурса.
func get_amount(resource_type: String) -> int:
	return items.get(resource_type, 0)
