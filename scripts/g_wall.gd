# script: g_wall

extends StaticBody2D

onready var anim = get_node("anim")
onready var spr = get_node("bb_copy/spr")

# Flag to determine if wall is active or not
var is_active = true

# Active and inactive colours
export var active_colour = Color()
export var inactive_colour = Color()

func _ready():
	add_to_group(game.GROUP_WALL)
	
	# Set the correct colours in the animation player
	var on_anim = anim.get_animation("on")
	var off_anim = anim.get_animation("off")
	
	var on_idx = on_anim.find_track("bb_copy/spr:material/material:shader_param/c")
	var off_idx = off_anim.find_track("bb_copy/spr:material/material:shader_param/c")
	
	# Set the "on" animation colours
	on_anim.track_set_key_value(on_idx, 0, inactive_colour)
	on_anim.track_set_key_value(on_idx, 1, active_colour)
	
	# Set the "off" animation colours
	off_anim.track_set_key_value(off_idx, 0, active_colour)
	off_anim.track_set_key_value(off_idx, 1, inactive_colour)
	pass

func set_active_startup(is_active):
	# Set intial state
	self.is_active = is_active
	
	var val = 0
	if is_active:
		val = 1
	# Setting wall to correct collision state
	set_collision_mask_bit(0,val)
	set_layer_mask_bit(0,val)
	
	# Set starting sprite
	if is_active:
		spr.get_material().set_shader_param("radius", -0.01)
		spr.get_material().set_shader_param("c", active_colour)
	else:
		spr.get_material().set_shader_param("radius", 0.6)
		spr.get_material().set_shader_param("c", inactive_colour)
	pass

func switch_active():
	# Switch collision state
	is_active = !is_active
	
	var val = 0
	if is_active:
		val = 1
	set_collision_mask_bit(0,val)
	set_layer_mask_bit(0,val)
	
	# Play animation
	if is_active:
		anim.play("on")
	else:
		anim.play("off")