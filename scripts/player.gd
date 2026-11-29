extends CharacterBody2D
## Игрок: смотритель маяка. Пока это просто цветной квадрат.
## Двигается клавишами WASD / стрелками или левым стиком / крестовиной геймпада.

## Скорость в пикселях в секунду. Значение можно менять прямо
## в инспекторе Godot, не открывая код (для этого нужен @export).
@export var speed: float = 90.0


func _physics_process(_delta: float) -> void:
	# Input.get_vector собирает 4 действия из Input Map в один вектор.
	# Например, при нажатой D получится (1, 0), при W — (0, -1).
	# По диагонали вектор не длиннее 1, поэтому игрок не бегает быстрее наискосок.
	# Настроить кнопки: Project > Project Settings > Input Map.
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# velocity — встроенное свойство CharacterBody2D: куда и как быстро двигаться.
	velocity = direction * speed

	# move_and_slide двигает тело и сам останавливает его у стен
	# (у всех, у кого есть CollisionShape2D), позволяя скользить вдоль них.
	move_and_slide()
