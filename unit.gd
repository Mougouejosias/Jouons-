extends CharacterBody2D

var is_left := true
var speed := 55.0
var hp := 100.0
var attack_range := 38.0
var attack_cooldown := 0.0
var team_color := Color.CYAN

func _ready() -> void:
	team_color = Color.CYAN if is_left else Color.ORANGE_RED
	$CollisionShape2D.shape = CircleShape2D.new()
	$CollisionShape2D.shape.radius = 12

func _physics_process(delta: float) -> void:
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
		move_and_slide()
	else:
		velocity = Vector2.RIGHT if is_left else Vector2.LEFT
		velocity *= speed
		move_and_slide()
	
	if hp <= 0:
		queue_free()

func find_nearest_enemy() -> Node:
	var nearest: Node = null
	var nearest_distance := INF
	for node in get_parent().get_children():
		if node is CharacterBody2D and node != self:
			var enemy := node as CharacterBody2D
			if enemy.has_method("get") and (enemy as Node).get("is_left") != is_left:
				var distance := global_position.distance_to(enemy.global_position)
				if distance < nearest_distance:
					nearest = enemy
					nearest_distance = distance
	return nearest

func attack(target: Node) -> void:
	target.hp -= 24.0
	attack_cooldown = 0.8

func _draw() -> void:
	draw_circle(Vector2.ZERO, 12, team_color)
	draw_rect(Rect2(-14, -22, 28 * hp / 100.0, 4), Color.GREEN)
