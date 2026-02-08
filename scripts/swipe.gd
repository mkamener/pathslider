# script: swipe

extends Node2D

const MINIMUM_MOVEMENT = 10.0
const MAXIMUM_ANGLE = 25.0*PI/180.0
const LEFT = Vector2(-1.0,0.0)
const RIGHT = Vector2(1.0,0.0)
const UP = Vector2(0.0,-1.0)
const DOWN = Vector2(0.0,1.0)
const REQUIRED_FRAMES = 3

var vector_dict = {
	game.DIR.LEFT:LEFT,
	game.DIR.RIGHT:RIGHT,
	game.DIR.UP:UP,
	game.DIR.DOWN:DOWN
	}

var action_dict = {
	game.DIR.LEFT:"left",
	game.DIR.RIGHT:"right",
	game.DIR.UP:"up",
	game.DIR.DOWN:"down"
	}

var active_swipe = false
var swipe_dir = null
var n_consecutive_frames = 0

func _ready():
	set_process_unhandled_input(true)
	pass

func _unhandled_input(event):
	# Check for first press to initialise swipe
	if event.type == InputEvent.SCREEN_TOUCH and event.is_pressed():
		set_active_swipe(true)
	
	if !active_swipe:
		return
	
	if event.type != InputEvent.SCREEN_DRAG:
		return
	
	# Ensure swipe passes minimum movement 
	if max(abs(event.relative_x), abs(event.relative_y)) <= MINIMUM_MOVEMENT:
		return
	
	# Find the dominant direction
	var dir = check_swipe_direction(event)
	if dir == null:
		return
	
	# See if swipe angle is acceptible
	if !is_swipe_angle_ok(event, vector_dict[dir]):
		return
	
	# Check if enough frames have passed to command a swipe
	if !ready_to_send_swipe(dir):
		return
	
	# Pass event to player
	event.set_as_action(action_dict[dir], true)
	get_parent()._input(event)
	set_active_swipe(false)
	pass

func set_active_swipe(is_active):
	swipe_dir = null
	n_consecutive_frames = 0
	active_swipe = is_active
			
func ready_to_send_swipe(dir):
	if swipe_dir != dir:
		swipe_dir = dir
		n_consecutive_frames = 1
		return false
	n_consecutive_frames = n_consecutive_frames + 1
	return n_consecutive_frames >= REQUIRED_FRAMES

func check_swipe_direction(event):
	if abs(event.relative_x) > abs(event.relative_y):
		if event.relative_x < 0:
			return game.DIR.LEFT
		else:
			return game.DIR.RIGHT
	elif abs(event.relative_x) < abs(event.relative_y):
		if event.relative_y < 0:
			return game.DIR.UP
		else:
			return game.DIR.DOWN
	return null

func is_swipe_angle_ok(event, vec):
	return abs(event.relative_pos.angle_to(vec)) <= MAXIMUM_ANGLE
