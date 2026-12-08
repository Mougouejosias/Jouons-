extends Node2D

const UnitScene = preload("res://unit.tscn")

var rng := RandomNumberGenerator.new()
var elixir_left := 5.0
var elixir_right := 5.0
var left_score := 0
var right_score := 0
var match_time := 120.0

func _ready() -> void:
	rng.randomize()
	spawn_initial_units()

func _process(delta: float) -> void:
	match_time -= delta
	elixir_left = min(10.0, elixir_left + delta * 0.45)
	elixir_right = min(10.0, elixir_right + delta * 0.45)

	if match_time <= 0:
		match_time = 120.0
		elixir_left = 5.0
		elixir_right = 5.0

	if rng.randf() < delta * 0.35:
		ai_spawn(true)
	if rng.randf() < delta * 0.35:
		ai_spawn(false)

	queue_redraw()

func spawn_initial_units() -> void:
	for i in range(3):
		spawn_unit(true, Vector2(rng.randf_range(180, 400), rng.randf_range(300, 620)))
		spawn_unit(false, Vector2(rng.randf_range(880, 1100), rng.randf_range(300, 620)))

func ai_spawn(is_left: bool) -> void:
	var pool: float = elixir_left if is_left else elixir_right
	if pool < 3.0:
		return
	var y := rng.randf_range(250, 620)
	var x := rng.randf_range(80, 430) if is_left else rng.randf_range(850, 1200)
	spawn_unit(is_left, Vector2(x, y))
	if is_left:
		elixir_left -= 3.0
	else:
		elixir_right -= 3.0

func spawn_unit(is_left: bool, position: Vector2) -> void:
	var unit := UnitScene.instantiate()
	unit.is_left = is_left
	unit.position = position
	add_child(unit)

func _draw() -> void:
	var center := Vector2(640, 360)
	draw_rect(Rect2(0, 0, 1280, 720), Color("172033"))
	draw_line(Vector2(center.x, 0), Vector2(center.x, 720), Color("65758f"), 3)
	draw_rect(Rect2(40, 300, 160, 120), Color("204fa1"))
	draw_rect(Rect2(1080, 300, 160, 120), Color("9b302b"))
	draw_string(ThemeDB.fallback_font, Vector2(470, 50), "Arena — IA autonome", HORIZONTAL_ALIGNMENT_CENTER, 340, 30)
	draw_string(ThemeDB.fallback_font, Vector2(470, 90), "Bleu: %d  |  Rouge: %d  |  Temps: %02d" % [left_score, right_score, ceili(match_time)], HORIZONTAL_ALIGNMENT_CENTER, 340, 22)
	draw_string(ThemeDB.fallback_font, Vector2(40, 170), "Elixir bleu: %.1f" % elixir_left, HORIZONTAL_ALIGNMENT_LEFT, 300, 20, Color.CYAN)
	draw_string(ThemeDB.fallback_font, Vector2(930, 170), "Elixir rouge: %.1f" % elixir_right, HORIZONTAL_ALIGNMENT_LEFT, 300, 20, Color.ORANGE)
