# script: goal_controller

extends Node2D

onready var player = utils.get_main_node().get_node("player")

signal all_keys_collected	# is emitted when all keys have been collected

var n_keys_collected = 0
var n_keys_at_goal = 0
var total_keys = 0

func _ready():
	# Check how many keys are present
	for child in get_children():
		if child.is_in_group(game.GROUP_KEY):
			# Add to key count and connect signal
			n_keys_collected += 1
			child.connect("key_collected", self, "_on_key_collected", [], CONNECT_ONESHOT)
			child.connect("key_at_goal", self, "_on_key_at_goal", [], CONNECT_ONESHOT)
	total_keys = n_keys_collected
	n_keys_at_goal = n_keys_collected
	
	# Set goal state based on if at least one key is present
	get_node("goal").set_active_startup(total_keys == 0)
	
	set_key_idle_offset()
	pass

# Consider goal activated as soon as the key is collected
func _on_key_collected():
	n_keys_collected -= 1
	if n_keys_collected <= 0:
		# If no more keys are left then activate goal
		get_node("goal").set_active()
		emit_signal("all_keys_collected")
	pass

# Animate goal when the key reaches the goal
func _on_key_at_goal():
	n_keys_at_goal -= 1
	# Animate goal
	get_node("goal").add_key(n_keys_at_goal, total_keys)
	pass

# Set key idle offset so that movement is not at the same time
func set_key_idle_offset():
	var current_key = 0.0
	for key in get_children():
		if !key.is_in_group(game.GROUP_KEY):
			continue	# Not a key
		
		key.idle_offset = float(current_key)/total_keys
		current_key += 1.0
	pass