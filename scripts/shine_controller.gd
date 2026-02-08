extends Node2D

onready var anim = get_node("anim")

export var shine_pos = -32

var shine_min = -32
var shine_max = 0

func _ready():
	shine_max = utils.get_resolution().x + utils.get_resolution().y - shine_min
	
	# Set the correct colours in the animation player
	var shine_anim = anim.get_animation("shine")
	
	var shine_pos = shine_anim.find_track(".:shine_pos")
	
	# Set the correct starting position and ending position
	shine_anim.track_set_key_value(shine_pos, 0, shine_min)
	shine_anim.track_set_key_value(shine_pos, 1, shine_max)
	
	anim.play("shine")
	pass
