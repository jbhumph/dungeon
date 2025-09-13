extends CharacterBody2D


@export var grid_size: int = 32 * 3
@export var move_duration: float = 0.5
@export var move_speed = 160.0

var last_direction: Vector2 = Vector2.ZERO
var moved = false
var stuck = false

var is_moving: bool = false
var target_position: Vector2
var start_position: Vector2
var move_timer: float = 0.0

@onready var sprite = $Sprite2D

func _ready():
	print("player ready")
	#snap_to_grid()
	target_position = global_position
	
func _physics_process(delta):
	if is_moving:
		handle_grid_movement(delta)
	else:
		#handle_input_buffer(delta)
		check_for_movement_input()
	
func check_for_movement_input():
	var input_dir = Vector2.ZERO
	
	if Input.is_action_just_pressed("up"):
		input_dir = Vector2.UP
	elif Input.is_action_just_pressed("down"):
		input_dir = Vector2.DOWN
	elif Input.is_action_just_pressed("left"):
		input_dir = Vector2.LEFT
	elif Input.is_action_just_pressed("right"):
		input_dir = Vector2.RIGHT
	# Handle held keys for continuous movement
	elif Input.is_action_pressed("up"):
		input_dir = Vector2.UP
	elif Input.is_action_pressed("down"):
		input_dir = Vector2.DOWN
	elif Input.is_action_pressed("left"):
		input_dir = Vector2.LEFT
	elif Input.is_action_pressed("right"):
		input_dir = Vector2.RIGHT
	
	if input_dir != Vector2.ZERO:
		attempt_move(input_dir)
		
func attempt_move(direction: Vector2):
	# calculate target grid position
	var new_target = global_position + (direction * grid_size)
	if direction == last_direction and !moved:
		stuck = true
	else:
		stuck = false
	
	if !stuck:
		# check to see if new location is accessible
		if can_move_to(new_target):
			update_sprite_direction(direction)
			start_move_to(new_target)
			moved = true
		else:
			update_sprite_direction(direction)
			print("movement blocked")
			moved = false
		
func update_sprite_direction(direction: Vector2):
	# Store the last direction for reference
	if direction != Vector2.ZERO:
		last_direction = direction
	
	# Flip sprite based on horizontal movement
	if direction.x > 0:  # Moving right
		sprite.flip_h = true  # Face right (normal)
	elif direction.x < 0:  # Moving left
		sprite.flip_h = false
		
func can_move_to(target_pos: Vector2) -> bool:
	# create temporary collision shape and move to area
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = target_pos
	query.collision_mask = collision_mask
	query.exclude = [self]
	
	var result = space_state.intersect_point(query)
	return result.is_empty()
	
func start_move_to(target_pos: Vector2):
	is_moving = true
	start_position = global_position
	target_position = target_pos
	move_timer = 0.0
	
func handle_grid_movement(delta):
	move_timer += delta
	var progress = move_timer / move_duration
	
	if progress >= 1.0:
		global_position = target_position
		is_moving = false
		move_timer = 0.0
	else:
		var smooth_progress = smoothstep(0.0, 1.0, progress)
		global_position = start_position.lerp(target_position, smooth_progress)
		

func reset_position(new_position: Vector2):
	# Stop any current movement
	is_moving = false
	move_timer = 0.0
	
	# Set all position variables to the new location
	global_position = new_position
	target_position = new_position
	start_position = new_position
	
	print("Player position reset to: ", new_position)
		

	
