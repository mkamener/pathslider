# script: level_order

extends Node

const LVL_ORDER_FILE = "level_order.txt"
const LVL_PACK_FILE  = "lp_order.txt"
const LVL_PACK_PATH  = "res://stages/"
const LEVEL_POOL     = "level_pool"
const LVL_LOCK_FILE	 = "locked.txt"

var level_pack = null

var level = []
var packs = []
var pack_subtitle = {}
var pack_locked_conditions = {}

func _ready():
	load_pack_order()
	load_locked_condition()
	stage_manager.connect("level_pack_changed", self, "load_level_order")
	pass

func load_pack_order():
	# Clear old array
	packs = []
	
	# Load the level order from file
	var f = File.new()
	f.open((LVL_PACK_PATH).plus_file(LVL_PACK_FILE), File.READ)
	
	# Loop through contents of file, alternating between pack and pack description
	var line1
	var line2
	while !f.eof_reached():
		# Get pack
		line1 = f.get_line()
		if line1 != "": packs.append(line1)
		
		if f.eof_reached(): break
		
		# Get pack subtitle
		line2 = f.get_line()
		if line2 != "": pack_subtitle[line1] = line2
				
	f.close()

func load_locked_condition():
	var name_map = {
		"Perfect":game.LVL.PERFECT,
		"Great":game.LVL.GREAT,
		"Complete":game.LVL.COMPLETE
	}
	var f = File.new()
	for pack in packs:
		pack_locked_conditions[pack] = null
		var path = (LVL_PACK_PATH + pack).plus_file(LVL_LOCK_FILE)
		
		if f.file_exists(path):
			f.open(path, File.READ)
			var locked_conditions = {
				completion = null,
				n_levels = 0,
				level_pack = ""
			}
			
			# Line 1 is completion state required
			locked_conditions.completion = name_map[f.get_line()]
			
			# Line 2 is number of levels
			locked_conditions.n_levels = int(f.get_line())
			
			# Line 3 is level pack
			locked_conditions.level_pack = f.get_line()
			
			pack_locked_conditions[pack] = locked_conditions
			f.close()

func load_level_order(new_level_pack):
	level_pack = new_level_pack
	
	# Clear the old array
	level = get_level_array(level_pack)
	pass

func get_level_array(new_level_pack):
	var level_array = []
	
	# Load the level order from file
	var f = File.new()
	f.open((LVL_PACK_PATH + new_level_pack).plus_file(LVL_ORDER_FILE), File.READ)
	
	# Loop through contents of file
	while !f.eof_reached():
		var line = f.get_line()
		# Skip through lines starting with #
		if line.begins_with('#'):
			continue
		
		if line != "": level_array.append(line)
	f.close()
	return level_array

# Returns the string in the n-1th position of the level array 
func get_level_number(n):
	return level[n-1]

# Returns the number of the level starting from 1
func get_number_of_level(lvl):
	return level.find(lvl) + 1

# Returns the string following the current level, or null if it is the last level
func get_next_level(curr_level_as_str):
	var idx = level.find(curr_level_as_str)
	if idx == level.size() - 1:
		return null
	else:
		return level[idx+1]
	pass

# Returns the string before the current level, or null if it is the first
func get_prev_level(curr_level_as_str):
	var idx = level.find(curr_level_as_str)
	if idx == 0:
		return null
	else:
		return level[idx-1]
	pass

func has_next_level(level_as_str):
	var idx = level.find(level_as_str)
	return idx < level.size() - 1

func has_prev_level(level_as_str):
	var idx = level.find(level_as_str)
	return idx != 0

func get_level_as_path(n):
	return (LVL_PACK_PATH + LEVEL_POOL).plus_file(get_level_number(n))

func get_n_levels():
	return level.size()