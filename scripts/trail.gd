# script: trail

extends Node2D

onready var player = get_parent().get_parent()

export var TRAIL_COLOUR = Color(1.0, 0.0, 0.0, 1)
export var TRAIL_THICKNESS = 1

const MAX_TRAIL_LEN = 256
var trail = Vector2Array()
var n_points = MAX_TRAIL_LEN
var player_moving = false

func _ready():
	if !is_hidden():
	# Add the first position
		add_position()
		
		# Connect signals
		player.connect("state_changed", self, "_on_player_state_changed")
		player.connect("player_fast_move", self, "add_position")
		player.connect("player_move", self, "_on_player_move")
		player.connect("angle_collision", self, "_on_player_angle_collision")
		set_process(true)
	pass

func _on_player_state_changed(player):
	# If the player changes out of moving state, add current point
	if player_moving:
		# Change flag
		player_moving = false
		
		# Update position to new position if player is not out of bounds
		if player.get_state() != player.STATE.OUT_OF_BOUNDS:
			trail.set(trail.size()-1, player.get_pos())
	pass

func _on_player_move():
	# Add a new point and update flag
	add_position()
	
	player_moving = true
	pass

func _on_player_angle_collision():
	# Update the current position and add a new point
	trail.set(trail.size()-1, player.get_pos())
	add_position()
	pass

func add_position():
	if trail.size() < MAX_TRAIL_LEN:
		trail.append(player.get_pos())
	pass

func _process(delta):
	# Draw the trail
	update()
	
	# If the player is moving, update the last position
	if player_moving:
		# Replace last position with current position
		trail.set(trail.size()-1, player.get_pos())
	pass

func _draw():
	# Early exit if there are not enough points to draw
	if trail.size() < 2:
		return
	
	# Loop through the last n_points to draw
	var start = max(0.0, trail.size() - n_points)
	for i in range(start, trail.size()-1):
		draw_line(trail[i], trail[i+1], TRAIL_COLOUR, TRAIL_THICKNESS)
		pass
	pass