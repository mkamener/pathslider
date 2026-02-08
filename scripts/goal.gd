# script: goal

extends StaticBody2D

onready var burst = get_node("burst")
onready var spr = get_node("bb_copy/spr")
onready var tween = get_node("tween")
onready var hud = utils.get_main_node().get_node("hud")

signal level_complete	# is emitted when level is completed
signal goal_reached		# is emitted when the goal is reached

# Active and inactive colours
export var active_colour = Color()
export var inactive_colour = Color()
export var tween_duration = 0.1

# Constants
const MIN_WALL_THICKNESS = 0.13
const MAX_WALL_THICKNESS = 0.51
const FINAL_KEY_BIAS = 0.7

# Total number of keys
var total_keys = 0

func _ready():
	add_to_group(game.GROUP_GOAL)
	pass

func set_active_startup(is_active):
	
	var val = 0
	if is_active:
		val = 1
	# Setting goal to correct collision state
	set_collision_mask_bit(0,val)
	set_layer_mask_bit(0,val)
	
	# Set starting sprite
	if is_active:
		spr.get_material().set_shader_param("c", active_colour)
		spr.get_material().set_shader_param("wall_thickness", MAX_WALL_THICKNESS)
		spr.get_node("anim").play("shine")
	else:
		spr.get_material().set_shader_param("c", inactive_colour)
		spr.get_material().set_shader_param("wall_thickness", MIN_WALL_THICKNESS)
	pass

func set_active():
	# Allow player collisions with goal
	set_collision_mask_bit(0,true)
	set_layer_mask_bit(0,true)

func add_key(curr_key, total_keys):
	
	# Calculate shader param values
	var initial_val = spr.get_material().get_shader_param("wall_thickness")
	var final_val = lerp(MIN_WALL_THICKNESS, MAX_WALL_THICKNESS, \
						FINAL_KEY_BIAS*float(total_keys - curr_key)/(total_keys))
	
	var initial_color = spr.get_material().get_shader_param("c")
	# Bias the final colour so that the last key has the biggest impact
	var final_color = inactive_colour.linear_interpolate(active_colour, \
						FINAL_KEY_BIAS*float(total_keys - curr_key)/(total_keys))
	
	# If it is the final key, set the values to what they should be
	if curr_key == 0:
		final_color = active_colour
		final_val = MAX_WALL_THICKNESS
		audio_manager.final_key_at_goal()
		get_node("bb_copy_burst/goal_active_burst").play_anim()
		get_node("bb_copy/spr/anim").play("shine")
	
	# Tween the wall thickness
	tween.interpolate_property(spr.get_material(),
								"shader_param/wall_thickness",
								initial_val,
								final_val,
								tween_duration,
								tween.TRANS_LINEAR, 
								tween.EASE_OUT)
	# Tween the colour if it is being activated
	
	tween.interpolate_property(spr.get_material(),
							"shader_param/c",
							initial_color,
							final_color,
							tween_duration,
							tween.TRANS_LINEAR, 
							tween.EASE_OUT)
	tween.start()
	
	pass

func _on_burst_draw_finished():
	emit_signal("level_complete")
	pass

func goal_reached(val):
	audio_manager.goal_reached(val)
	emit_signal("goal_reached", val)
	burst.connect("draw_finished", self, "_on_burst_draw_finished")
	burst.start_draw(val)
	pass

