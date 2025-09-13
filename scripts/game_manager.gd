extends Node
class_name GameManager

@onready var main_node: Node2D
@onready var start_screen: CanvasLayer
@onready var game_world: Node2D
@onready var current_level_container: Node2D
@onready var player: CharacterBody2D

var current_level_index: int = 0
var level_scenes: Array[PackedScene] = []
var is_game_active: bool = false
var test

# Called when the node enters the scene tree for the first time.
func _ready():
	print("Game Manager Ready")
	setup_node_references()
	setup_level_scenes()
	setup_signals()
	start_game_flow()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func setup_node_references():
	main_node = get_parent()
	
	start_screen = main_node.get_node("StartScreen")
	game_world = main_node.get_node("GameWorld")
	current_level_container = game_world.get_node("CurrentLevel") # Does not exist
	
	var player_node = game_world.find_child("Player")
	if player_node:
		player = player_node
	else:
		print("ERROR: no player node")
		

func setup_level_scenes():
	level_scenes.clear()
	
	level_scenes.append(preload("res://scenes/levels/level1.tscn"))
	level_scenes.append(preload("res://scenes/levels/level2.tscn"))
	
	print("Loaded ", level_scenes.size(), " level scenes.")
	
func load_level(level_index: int):
	print("Loading level: ", level_index + 1)
	if level_index < 0 or level_index >= level_scenes.size():
		print("Invalid level index: ", level_index)
		return false
		
	clear_current_level()
	
	var level_scene = level_scenes[level_index]
	var level_instance = level_scene.instantiate()
	current_level_container.add_child(level_instance)
	
	current_level_index = level_index
	
	connect_level_signals(level_instance)
	
	position_player_at_start(level_instance)
	
	print("Level ", level_index + 1, " loaded successfully.")
	return true
	
func clear_current_level():
	for child in current_level_container.get_children():
		test = child
		child.queue_free()
		
	# Wait one frame for cleanup
	await get_tree().process_frame
	
func setup_signals():
	if start_screen:
		var start_button = start_screen.find_child("StartButton")
		if start_button:
			start_button.pressed.connect(_on_start_button_pressed)
			
func connect_level_signals(level_instance):
	# Find and connect to the level's end zone
	var end_zone = level_instance.get_node_or_null("EndZone")
	if end_zone:
		# Connect the Area2D signal for level completion
		end_zone.body_entered.connect(_on_level_completed)
	else:
		print("ERROR: No EndZone found in level")
			
func _on_start_button_pressed():
	start_first_level()
	
func _on_level_completed(body):
	if body == player:
		print("Player completed level ", current_level_index + 1)
		advance_to_next_level()
	
func start_game_flow():
	show_start_screen()
	hide_game_world()
	
func show_start_screen():
	if start_screen:
		start_screen.visible = true
		
func hide_start_screen():
	if start_screen:
		start_screen.visible = false
		
func show_game_world():
	if game_world:
		game_world.visible = true
		
func hide_game_world():
	if game_world:
		game_world.visible = false
		
func start_first_level():
	hide_start_screen()
	show_game_world()
	load_level(0)
	
func advance_to_next_level():
	var next_level = current_level_index + 1
	if next_level < level_scenes.size():
		print("Advancing to level ", next_level + 1)
		load_level.call_deferred(next_level)
	else:
		print("Game Completed")
	
	
func position_player_at_start(level_instance):
	if not player:
		print("ERROR: no player present")
		return
		
	# Debug the level instance positioning
	print("Level instance position: ", level_instance.global_position)
	print("Level instance local position: ", level_instance.position)
	
	var start_position = level_instance.get_node_or_null("StartPosition")
	if start_position:
		print("StartPosition coordinates: ", start_position.global_position)
		
		# Use the reset function instead of direct assignment
		player.reset_position(start_position.global_position)
		
		print("Player positioned at: ", player.global_position)
	else:
		print("ERROR: no player position found in start level")
		
			
