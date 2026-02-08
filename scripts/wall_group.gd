# script: wall_group

extends Node2D

export var start_active = true

func _ready():
	for child in get_children():
		child.set_active_startup(start_active)
	pass

func change_state():
	for child in get_children():
		child.switch_active()
	pass
