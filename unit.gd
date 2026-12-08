extends CharacterBody2D

signal died(is_left: bool)

var is_left := true
var speed := 55.0
var hp := 100.0
var attack_range := 38.0
var attack_cooldown := 0.0
var team_color := Color.CYAN
var died_emitted := false

func _ready() -> void:
	team_color = Color.CYAN if is_left else Color.ORANGE_RED
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	$CollisionShape2D.shape = shape
	set_process(true)

func _physics_process(delta: float) -> void:
	if hp <= 0:
		die()
		return

	attack_cooldown -= delta
	var target = find_nearest_enemy()

	if target:
		var distance := global_position.distance_to(target.global_position)
		if distance > attack_range:
			velocity = global_position.direction_to(target.global_position) * speed
		else:
			velocity = Vector2.ZERO
			if attack_cooldown <= 0:
				attack(target)
	else:
		velocity = Vector2.RIGHT if is_left else Vector2.LEFT
		velocity *= speed

	move_and_slide()
	global_position.x = clamp(global_position.x, 32.0, 1248.0)
	global_position.y = clamp(global_position.y, 132.0, 688.0)

	queue_redraw()

func find_nearest_enemy() -> Node:
	var nearest: Node = null
	var nearest_distance := INF
	for node in get_parent().get_children():
		if node is CharacterBody2D and node != self:
			if node.get("is_left") != is_left:
				var distance := global_position.distance_to(node.global_position)
				if distance < nearest_distance:
					nearest = node
					nearest_distance = distance
	return nearest

func attack(target: Node) -> void:
	if target.has_method("take_damage"):
		target.take_damage(24.0)
	else:
		target.hp -= 24.0
	attack_cooldown = 0.8

func take_damage(amount: float) -> void:
	hp -= amount

func die() -> void:
	if died_emitted:
		return
	died_emitted = true
	died.emit(is_left)
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 12, team_color)
	draw_rect(Rect2(-14, -22, 28.0 * clamp(hp / 100.0, 0.0, 1.0), 4), Color.GREEN)
