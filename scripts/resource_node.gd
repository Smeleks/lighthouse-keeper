extends StaticBody2D
## Объект, из которого добывают ресурс: дерево или камень.
## Один и тот же скрипт используется в сценах tree.tscn и stone.tscn,
## разница только в настройках ниже (их видно в инспекторе).
##
## Как это работает: игрок подходит и жмёт E (или A на геймпаде),
## player.gd вызывает у ближайшего объекта метод hit().
## После нескольких ударов объект «ломается», ресурс уходит в инвентарь,
## а сам объект прячется и через время вырастает снова.

## Какой ресурс даёт объект: "wood" или "stone".
@export var resource_type: String = "wood"
## Сколько ударов нужно, чтобы добыть ресурс.
@export var hits_needed: int = 3
## Сколько единиц ресурса получает игрок.
@export var amount: int = 1
## Через сколько секунд объект появится снова.
@export var respawn_time: float = 10.0

## Сколько ударов осталось до добычи.
var hits_left: int


func _ready() -> void:
	hits_left = hits_needed


## Вызывается игроком при каждом ударе.
func hit() -> void:
	# Если объект сейчас «сломан» и ждёт появления — бить нечего.
	if not visible:
		return

	hits_left -= 1
	_flash()

	if hits_left <= 0:
		Inventory.add(resource_type, amount)
		_disappear()


## Короткая вспышка, чтобы было видно, что удар засчитан.
## modulate — множитель цвета узла и всех его детей.
## Значения больше 1 делают цвет ярче.
func _flash() -> void:
	modulate = Color(2, 2, 2)
	# Tween плавно меняет свойство за указанное время (здесь 0.15 с).
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1, 1, 1), 0.15)


## Спрятать объект и запустить таймер появления.
func _disappear() -> void:
	hide()
	# Отключаем столкновения, чтобы сквозь пустое место можно было пройти.
	# set_deferred — потому что менять физику прямо во время её расчёта нельзя.
	$Collision.set_deferred("disabled", true)

	# Ждём respawn_time секунд. await приостанавливает функцию,
	# а игра в это время продолжает работать.
	await get_tree().create_timer(respawn_time).timeout

	hits_left = hits_needed
	$Collision.set_deferred("disabled", false)
	show()
