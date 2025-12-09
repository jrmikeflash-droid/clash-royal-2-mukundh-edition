extends Node2D

var elixir := 0.0
var max_elixir := 10.0
var game_started := false

var player_tower_hp := 200
var enemy_tower_hp := 200

var units := []

func _ready():
	$UI/Card1.pressed.connect(spawn_player_unit)
	$UI/Intro.gui_input.connect(start_game)
	$UI/Elixir.text = "Elixir: 0"

func start_game(event):
	if event is InputEventMouseButton:
		game_started = true
		$UI/Intro.visible = false

func _process(delta):
	if not game_started:
		return

	# Elixir regen
	elixir += delta
	if elixir > max_elixir:
		elixir = max_elixir
	$UI/Elixir.text = "Elixir: " + str(int(elixir))

	# Enemy auto spawn
	if randi() % 120 == 0:
		spawn_enemy_unit()

	# Move units
	for u in units:
		if u["player"]:
			u["pos"].x += 80 * delta
		else:
			u["pos"].x -= 80 * delta

	# Combat
	check_combat()
	queue_redraw()

func spawn_player_unit():
	if elixir < 3:
		return
	elixir -= 3
	units.append({
		"pos": Vector2(160, 400),
		"player": true,
		"hp": 30
	})

func spawn_enemy_unit():
	units.append({
		"pos": Vector2(880, 400),
		"player": false,
		"hp": 30
	})

func check_combat():
	for u in units:
		if u["player"] and u["pos"].x > 880:
			enemy_tower_hp -= 5
			u["hp"] = 0

		if not u["player"] and u["pos"].x < 160:
			player_tower_hp -= 5
			u["hp"] = 0

	units = units.filter(func(x): return x["hp"] > 0)

	if enemy_tower_hp <= 0:
		end_game("YOU WIN")

	if player_tower_hp <= 0:
		end_game("YOU LOSE")

func end_game(msg):
	game_started = false
	$UI/Intro.text = msg + "\nCLICK TO RESTART"
	$UI/Intro.visible = true
	units.clear()
	player_tower_hp = 200
	enemy_tower_hp = 200
	elixir = 0

func _draw():
	for u in units:
		if u["player"]:
			draw_circle(u["pos"], 10, Color.GREEN)
		else:
			draw_circle(u["pos"], 10, Color.RED)
