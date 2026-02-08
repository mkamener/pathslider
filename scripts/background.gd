# script: background

extends Node2D

export(float) var background_value = 0.22
export(float) var shape_value = 0.25
export(float) var saturation = 0.0
export(float) var hue = 0.0

var bg_colour = Color()
var shape_colour = Color()

var standalone_bg = ["level_pack_menu"]
var custom_bg = ["level_select_menu"]

func _ready():
	if custom_bg.has(get_parent().get_name()):
		saturation = colours.bg.saturation
		hue = colours.bg.hue
	
	if utils.get_main_node().has_node("camera"):
		set_pos(utils.get_main_node().get_node("camera").get_pos())
	set_colours(hue)
	get_node("bg_colour").set_color(bg_colour)
	get_node("cntr_bg_shapes").set_color(shape_colour)
	pass

func set_colours(hue):
	bg_colour.v = clamp(background_value, 0.0, 1.0)
	bg_colour.s = clamp(saturation, 0.0, 1.0)
	bg_colour.h = clamp(hue, 0.0, 1.0)
	
	shape_colour.v = clamp(shape_value, 0.0, 1.0)
	shape_colour.s = clamp(saturation, 0.0, 1.0)
	shape_colour.h = clamp(hue, 0.0, 1.0)
	pass