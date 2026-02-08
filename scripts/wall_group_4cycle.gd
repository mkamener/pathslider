# script: wall_group

extends Node2D

# State 0:  On
# State 1:  On
# State 2:  Off
# State 3:  Off
export var start_state = 0

func _ready():
	for child in get_children():
		child.set_state_startup(start_state)
	pass

func change_state():
	for child in get_children():
		child.switch_state()
	pass
