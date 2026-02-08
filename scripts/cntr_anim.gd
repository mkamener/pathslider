# scipt: cntr_anim

extends Node2D

export var player_colour = Color(1,0,0,1)

onready var anim = get_node("anim")
var sprite_dir = game.DIR.UP

func _ready():
	get_node("spr_stretch").hide()
	get_node("spr_squash").hide()
	
	set_player_colour()
	pass

func set_sprite_dir(dir):
	var rot = 0 # UP is rotation by zero, so do not need to check
	if dir == game.DIR.LEFT:
		rot = 90
	elif dir == game.DIR.RIGHT:
		rot = 270
	elif dir == game.DIR.DOWN:
		rot = 180
	get_node("spr_squash").set_rotd(rot)
	get_node("spr_stretch").set_rotd(rot)
	sprite_dir = dir

func get_sprite_dir():
	return sprite_dir

func set_active_sprite(spr):
	for child in get_children():
		if child.get_name() == "anim":
			continue
		# Only show the selected sprite and hide the rest
		if child.get_name() == spr:
			child.show()
		else:
			child.hide()

func hide_active_sprite():
	# Since only one sprite should be active, hiding all has the same effect
	for child in get_children():
		if child.get_name() == "anim":
			continue
		child.hide()
	pass

func set_player_colour():
	for child in get_children():
		if child.get_name() == "anim":
			continue
		child.set_modulate(player_colour)