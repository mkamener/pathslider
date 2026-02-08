# script: key

extends Area2D

onready var goal = get_parent().get_node("goal")
onready var tween_v1 = get_node("tween_v1")
onready var tween_v2 = get_node("tween_v2")

signal key_collected	# is emitted when the key is collected
signal key_at_goal		# is emitted when the key animation reaches the goal

export var orthogonal_movement = 120 	# Number of pixels moved by key orthogonally
export var movement_duration   = 0.4	# Time in sections that key moves for

var original_pos = Vector2(0.0, 0.0)
var is_key_collected = false
var v1 = Vector2(0.0, 0.0)	# Vector pointing towards goal
var v2 = Vector2(0.0, 0.0)	# Vector pointing orthogonal to goal

var v1_mag = 0.0	# Magnitude of v1
var v2_mag = 0.0	# Magnitude of v2

# Variables for idle movement
var idle_offset = 0 setget set_idle_offset
var t0 = 0
var t1 = 0
var hover_distance = 4
var hover_freq = 0.5

func _ready():
	add_to_group(game.GROUP_KEY)
	connect("body_enter", self, "_on_body_enter")
	goal.connect("goal_reached", self, "_on_goal_reached")
	original_pos = get_pos()
	t0 = OS.get_ticks_msec()
	set_process(true)
	
	# Set comet to inactive
	get_node("comet").set_is_active(false)
	get_node("comet_outline").set_is_active(false)
	pass

# Process gets set true when it is collected, and is used to move 
func _process(delta):
	if is_key_collected:
		move_key_to_goal()
	else:
		key_idle_movement(delta)
	pass

# Hover key in place
func key_idle_movement(delta):
	t1 = OS.get_ticks_msec()
	var t_diff = (t1-t0)/1000.0 + idle_offset
	var y_pos = original_pos.y + hover_distance*sin(2.0*PI*t_diff*hover_freq)
	set_pos(Vector2(original_pos.x, y_pos))
	pass

func move_key_to_goal():	
	# Set new pos as original position plus movement along vector
	set_pos(original_pos + v1_mag*v1 + v2_mag*v2)
	pass

func _on_body_enter(body):
	if body.is_in_group(game.GROUP_PLAYER):
		# The key has been collected by the player
		emit_signal("key_collected")
		disconnect("body_enter", self, "_on_body_enter")
		
		# Start post key collection steps
		key_collected()
	pass

func key_collected():
	# Play sound
	audio_manager.key_collected()
	
	# Set original position at which key was collected and change flag state
	original_pos = get_pos()
	is_key_collected = true
	
	# Set vector directions
	v1 = (goal.get_pos() - get_pos()).normalized()
	v2 = v1.rotated(1.3*PI/2.0)
	
	# Set comet to active
	get_node("comet").set_is_active(true)
	get_node("comet_outline").set_is_active(true)
	
	# Start movement
	start_tween_group_1()
	pass

func start_tween_group_1():
		
	# Set tween for vector towards goal
	var distance = self.get_pos().distance_to(goal.get_pos())
	tween_v1.interpolate_method(self,
						"set_v1_mag",
						0,
						distance,
						movement_duration,
						Tween.TRANS_CUBIC, 
						Tween.EASE_IN)
	# TRANS_BACK with EASE_IN makes the key first move backwards, then forwards
	tween_v1.start()
	
	# Set tween for orthogonal goal vector
	tween_v2.interpolate_method(self,
						"set_v2_mag",
						0,
						orthogonal_movement,
						movement_duration*0.5,
						Tween.TRANS_CIRC, 
						Tween.EASE_OUT)
	tween_v2.start()
	tween_v2.connect("tween_complete", self, "start_tween_group_2", [], CONNECT_ONESHOT)
	pass

func start_tween_group_2(obj, string):
	# Set tween for orthogonal goal vector
	tween_v2.interpolate_method(self,
						"set_v2_mag",
						orthogonal_movement,
						0,
						movement_duration - tween_v1.tell(),
						Tween.TRANS_QUAD,  
						Tween.EASE_IN)
	tween_v2.start()
	tween_v2.connect("tween_complete", self, "_on_tween_finished", [], CONNECT_ONESHOT)
	pass

func set_v1_mag(x):
	v1_mag = x
	pass

func set_v2_mag(x):
	v2_mag = x
	pass

func set_idle_offset(val):
	idle_offset = clamp(val, 0.0, 1.0)
	pass

func _on_tween_finished(obj, string):	
	set_process(false)
	move_key_to_goal()
	emit_signal("key_at_goal")
	get_node("spr").set_hidden(true)
	get_node("spr_outline").set_hidden(true)
	
	pass

# If the level has been beaten, 
func _on_goal_reached(val):
	if !get_node("spr").is_hidden() and val == 0:
			get_node("comet_outline").set_hidden(false)