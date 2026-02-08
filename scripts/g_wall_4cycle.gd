# script: g_wall_4cycle

extends StaticBody2D

onready var anim = get_node("anim")

# State 0:  On
# State 1:  On
# State 2:  Off
# State 3:  Off
var state = 0

func _ready():
	add_to_group(game.GROUP_WALL)
	pass

func set_state_startup(state):
	# Set intial state
	self.state = state
	
	var val = 0
	if state == 0 or state == 1:
		val = 1
	# Setting wall to correct collision state
	set_collision_mask_bit(0,val)
	set_layer_mask_bit(0,val)
	
	# Set starting sprite
	if state == 0:
		get_node("spr_wall").set_frame(6)
	elif state == 1:
		get_node("spr_wall").set_frame(8)
	elif state == 2:
		get_node("spr_wall").set_frame(0)
	elif state == 3:
		get_node("spr_wall").set_frame(2)
	pass

func switch_state():
	# Switch collision state, increment by 1 and wrap
	state = fposmod(state+1, 4)
	
	var val = 0
	if state == 0 or state == 1:
		val = 1
	# Setting wall to correct collision state
	set_collision_mask_bit(0,val)
	set_layer_mask_bit(0,val)
	
	# Play animation
	if state == 1:
		anim.play("off_1")
	elif state == 2:
		anim.play("off_2")
	elif state == 3:
		anim.play("on_1")
	elif state == 0:
		anim.play("on_2")
	pass