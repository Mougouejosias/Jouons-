extends Node2D

const UnitScene = preload("res://unit.tscn")

const ARENA_LEFT := 20.0
const ARENA_RIGHT := 1260.0
const ARENA_TOP := 120.0
const ARENA_BOTTOM := 700.0

var rng := RandomNumberGenerator.new()
var elixir_left := 5.0
var elixir_right := 5.0
var left_score := 0
var right_score := 0
var match_time := 120.0
var match_over := false

func _ready() -> void:
	rng.randomize()
	reset_match()

func reset_match() -> void:
	for child in get_children():
		if child is CharacterBody2D:
			child.queue_free()
	elixir_left = 5.0
	elixir_right = 5.0
	left_score = 0
	right_score = 0
	match_time = 120.0
	match_over = false
	spawn_initial_units()

func _process(delta: float) -> void:
	if match_over:
		if Input.is_action_just_pressed("spawn_unit"):
			reset_match()
		queue_redraw()
		return

	match_time -= delta
	elixir_left = min(10.0, elixir_left + delta * 0.45)
	elixir_right = min(10.0, elixir_right + delta * 0.45)

	if rng.randf() < delta * 0.28:
		ai_spawn(true)
	if rng.randf() < delta * 0.28:
		ai_spawn(false)

	if match_time <= 0:
		finish_match("Temps écoulé")

	queue_redraw()

func spawn_initial_units() -> void:
	for i in range(3):
		spawn_unit(true, Vector2(rng.randf_range(180, 430), rng.randf_range(250, 620)))
		spawn_unit(false, Vector2(rng.randf_range(850, 1100), rng.randf_range(250, 620)))

func ai_spawn(is_left: bool) -> void:
	var pool: float = elixir_left if is_left else elixir_right
	if pool < 3.0:
		return

	var count := count_team(is_left)
	if count >= 12:
		return

	var y := rng.randf_range(250, 620)
	var x := rng.randf_range(180, 430) if is_left else rng.randf_range(850, 1100)
	spawn_unit(is_left, Vector2(x, y))

	if is_left:
		elixir_left -= 3.0
	else:
		elixir_right -= 3.0

func count_team(is_left: bool) -> int:
	var count := 0
	for child in get_children():
		if child is CharacterBody2D and child.get("is_left") == is_left:
			count += 1
	return count

func spawn_unit(is_left: bool, position: Vector2) -> void:
	var unit := UnitScene.instantiate()
	unit.is_left = is_left
	unit.position = position
	unit.died.connect(_on_unit_died)
	add_child(unit)

func _on_unit_died(is_left: bool) -> void:
	if is_left:
		right_score += 1
	else:
		left_score += 1

	if left_score >= 10:
		finish_match("Victoire de l'équipe bleue")
	elif right_score >= 10:
		finish_match("Victoire de l'équipe rouge")

func finish_match(message: String) -> void:
	if match_over:
		return
	match_over = true
	match_time = max(0.0, match_time)
	left_score = 10 if left_score > right_score and left_score >= 10 else left_score
	right_score = 10 if right_score > left_score and right_score >= 10 else right_score

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("172033"))
	draw_rect(Rect2(ARENA_LEFT, ARENA_TOP, ARENA_RIGHT - ARENA_LEFT, ARENA_BOTTOM - ARENA_TOP), Color("1d2b45"))
	draw_line(Vector2(640, ARENA_TOP), Vector2(640, ARENA_BOTTOM), Color("65758f"), 3)
	draw_rect(Rect2(40, 300, 160, 120), Color("204fa1", 0.75))
	draw_rect(Rect2(1080, 300, 160, 120), Color("9b302b", 0.75))
	draw_string(ThemeDB.fallback_font, Vector2(470, 50), "Arena — IA autonome", HORIZONTAL_ALIGNMENT_CENTER, 340, 30)
	draw_string(ThemeDB.fallback_font, Vector2(470, 90), "Bleu: %d  |  Rouge: %d  |  Temps: %02d" % [left_score, right_score, ceili(match_time)], HORIZONTAL_ALIGNMENT_CENTER, 340, 22)
	draw_string(ThemeDB.fallback_font, Vector2(40, 170), "Elixir bleu: %.1f" % elixir_left, HORIZONTAL_ALIGNMENT_LEFT, 300, 20, Color.CYAN)
	draw_string(ThemeDB.fallback_font, Vector2(930, 170), "Elixir rouge: %.1f" % elixir_right, HORIZONTAL_ALIGNMENT_LEFT, 300, 20, Color.ORANGE)

	if match_over:
		var result := "Match nul"
		if left_score > right_score:
			result = "Victoire de l'équipe bleue"
		elif right_score > left_score:
			result = "Victoire de l'équipe rouge"
		draw_rect(Rect2(390, 300, 500, 120), Color("101521", 0.95))
		draw_string(ThemeDB.fallback_font, Vector2(420, 345), result, HORIZONTAL_ALIGNMENT_CENTER, 440, 32)
		draw_string(ThemeDB.fallback_font, Vector2(420, 390), "Appuie sur Espace pour rejouer", HORIZONTAL_ALIGNMENT_CENTER, 440, 20)
