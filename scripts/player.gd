extends CharacterBody2D
## Игрок: смотритель маяка. Пока это просто цветной квадрат.
## Двигается клавишами WASD / стрелками или левым стиком / крестовиной геймпада.
## Клавиша E / пробел (или A на геймпаде) — ударить ближайшее дерево или камень.

## Скорость в пикселях в секунду. Значение можно менять прямо
## в инспекторе Godot, не открывая код (для этого нужен @export).
@export var speed: float = 90.0

## Зона вокруг игрока: всё, что в неё попадает, можно ударить.
## Её размер — круг у узла InteractArea в сцене player.tscn.
@onready var interact_area: Area2D = $InteractArea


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

	# is_action_just_pressed срабатывает один раз в момент нажатия,
	# поэтому зажатая кнопка не бьёт каждый кадр — нужно нажимать.
	if Input.is_action_just_pressed("interact"):
		_hit_nearest()


## Найти ближайший объект с методом hit() в зоне InteractArea и ударить его.
func _hit_nearest() -> void:
	var nearest: Node2D = null
	var nearest_distance := INF  # INF — «бесконечность», любое число меньше.

	# get_overlapping_bodies() — все физические тела, которые сейчас в зоне.
	for body in interact_area.get_overlapping_bodies():
		# Бить можно только то, у чего есть метод hit() (деревья и камни).
		# Сам игрок, берег и маяк этот метод не имеют — их пропускаем.
		if not body.has_method("hit"):
			continue
		var distance := global_position.distance_to(body.global_position)
		if distance < nearest_distance:
			nearest = body
			nearest_distance = distance

	if nearest != null:
		nearest.hit()
