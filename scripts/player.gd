extends CharacterBody2D
## Игрок: смотритель маяка. Спрайт и анимации — из art/source/hero_keeper.aseprite.
## Точка (0, 0) узла Player — у ног персонажа, поэтому спрайт сдвинут вверх,
## а маленькая коллизия стоит под ногами (как принято в играх с видом сверху).
## Двигается клавишами WASD / стрелками или левым стиком / крестовиной геймпада.
## Клавиша E / пробел (или A на геймпаде) — ударить ближайшее дерево или камень.

## Скорость в пикселях в секунду. Значение можно менять прямо
## в инспекторе Godot, не открывая код (для этого нужен @export).
@export var speed: float = 90.0

## Зона вокруг игрока: всё, что в неё попадает, можно ударить.
## Её размер — круг у узла InteractArea в сцене player.tscn.
@onready var interact_area: Area2D = $InteractArea

## Анимированный спрайт. Анимации (idle_down, walk_left и т.д.) лежат
## в ресурсе art/characters/hero_keeper_frames.tres — их видно на панели
## SpriteFrames внизу редактора, если выбрать узел Sprite.
@onready var sprite: AnimatedSprite2D = $Sprite

## Куда смотрит персонаж: "down", "up", "left" или "right".
## Запоминаем, чтобы после остановки он стоял лицом туда, куда шёл.
var facing := "down"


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

	_update_animation(direction)

	# is_action_just_pressed срабатывает один раз в момент нажатия,
	# поэтому зажатая кнопка не бьёт каждый кадр — нужно нажимать.
	if Input.is_action_just_pressed("interact"):
		_hit_nearest()


## Выбрать анимацию по направлению движения: walk_* при ходьбе, idle_* на месте.
func _update_animation(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		# По диагонали выбираем ту ось, по которой движение сильнее.
		# abs() — модуль числа (убирает минус).
		if abs(direction.x) > abs(direction.y):
			facing = "right" if direction.x > 0 else "left"
		else:
			facing = "down" if direction.y > 0 else "up"
		sprite.play("walk_" + facing)
	else:
		sprite.play("idle_" + facing)
	# play() с той же анимацией, что уже играет, ничего не сбрасывает,
	# поэтому вызывать его каждый кадр безопасно.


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
