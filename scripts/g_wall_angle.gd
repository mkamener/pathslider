# script: g_wall_angle

extends StaticBody2D

onready var anim = get_node("anim")

# Flag to determine if wall is active or not
var is_active = true

# Active and inactive colours
export var active_colour = Color()
export var inactive_colour = Color()

# Vectors defining the angle directions
var vec1 = Vector2(0.0, 1.0)
var vec2 = Vector2(1.0, 0.0)

func _ready():
	add_to_group(game.GROUP_WALL)
	add_to_group(game.GROUP_WALL_ANGLE)
	rotate_vectors()
	
	# Set the correct colours in the animation player
	var on_anim = anim.get_animation("on")
	var off_anim = anim.get_animation("off")
	
	var on_idx = on_anim.find_track("spr:material/material:shader_param/c")
	var off_idx = off_anim.find_track("spr:material/material:shader_param/c")
	
	# Set the "on" animation colours
	on_anim.track_set_key_value(on_idx, 0, inactive_colour)
	on_anim.track_set_key_value(on_idx, 1, active_colour)
	
	# Set the "off" animation colours
	off_anim.track_set_key_value(off_idx, 0, active_colour)
	off_anim.track_set_key_value(off_idx, 1, inactive_colour)
	pass

# Angle wall based functions --------------------------------------------------

func rotate_vectors():
	vec1 = vec1.rotated(get_rot())
	vec2 = vec2.rotated(get_rot())
	pass

func check_direction(player_movement_vec):
	# Check if the player movement vec is aligned with either of the angle directions.
	# Since they are pointing in the opposite direction, look for negative value
	if player_movement_vec.dot(vec1) < -0.1:
		return [1, vec2]
	if player_movement_vec.dot(vec2) < -0.1:
		return [2, vec1]
	return [0, player_movement_vec]
	pass

# Switch based functions ------------------------------------------------------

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
		get_node("spr").get_material().set_shader_param("radius", -0.01)
		get_node("spr").get_material().set_shader_param("c", active_colour)
	else:
		get_node("spr").get_material().set_shader_param("radius", 0.5)
		get_node("spr").get_material().set_shader_param("c", inactive_colour)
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