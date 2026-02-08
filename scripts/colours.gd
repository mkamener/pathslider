extends Node

const PATH = "res://stages/"
const BG_COLOUR = "/bg_colour.txt"

var PERFECT 	= Color(255.0/255.0, 213.0/255.0, 0.0/255.0)
var GREAT		= Color(0.0/255.0, 108.0/255.0, 189.0/255.0)
var COMPLETE	= Color(244.0/255.0, 237.0/255.0, 215.0/255.0)

var completion_map = {
	game.LVL.PERFECT:PERFECT,
	game.LVL.GREAT:GREAT,
	game.LVL.COMPLETE:COMPLETE
}

var bg = {
	saturation = 0,
	hue = 0
}

func _ready():
	stage_manager.connect("level_pack_changed", self, "_on_level_pack_changed")
	pass

func _on_level_pack_changed(level_pack):
	# Check if a save file already exists
	var f = File.new()
	if !f.file_exists(PATH + level_pack + BG_COLOUR):
		return
	
	# Open file and save extract dictionary contents
	f.open(PATH + level_pack + BG_COLOUR, File.READ)
	
	while !f.eof_reached():
		f.get_line()	# Line of text
		bg.saturation = float(f.get_line())
		f.get_line() # Line of text
		bg.hue = float(f.get_line())
		
	f.close()