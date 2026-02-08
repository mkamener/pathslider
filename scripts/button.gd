# script: button

extends Area2D

enum COLOUR{BLUE, GREEN}

onready var anim = get_node("anim_button")

export var start_colour = COLOUR.BLUE
var curr_colour

signal button_pressed

func _ready():
	add_to_group(game.GROUP_BUTTON)
	connect("body_enter", self, "_on_body_enter")
	curr_colour = start_colour
	set_starting_sprite()
	pass

func _on_body_enter(other_body):
	# Play the animation of pressing down the current colour
	if curr_colour == COLOUR.BLUE:
		anim.play("blue_down")
	elif curr_colour == COLOUR.GREEN:
		anim.play("green_down")
	# And set to new colour. Animation changes the sprite
	next_colour()
	
	# Emit signal to change all other components
	emit_signal("button_pressed", self)
	pass

func set_starting_sprite():
	if start_colour == COLOUR.BLUE:
		get_node("spr_button").set_frame(1)
	elif start_colour == COLOUR.GREEN:
		get_node("spr_button").set_frame(3)
	pass

func next_colour():
	if curr_colour == COLOUR.BLUE:
		curr_colour = COLOUR.GREEN
	elif curr_colour == COLOUR.GREEN:
		curr_colour = COLOUR.BLUE
	pass

func change_state():
	# Change the colour
	next_colour()
	# Set the sprite to the new colour
	if curr_colour == COLOUR.BLUE:
		get_node("spr_button").set_frame(1)
	elif curr_colour == COLOUR.GREEN:
		get_node("spr_button").set_frame(3)
	pass