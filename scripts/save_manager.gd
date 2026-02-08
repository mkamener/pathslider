# script: save_manager

extends Node

const USER = "user://"
const LVL_PACK_PATH  = "res://stages/"
const LVL_ORDER_FILE = "level_order.txt"
const SETTINGS_FILE = "settings"

const PACK_LIST = "pack_list"

var level_pack = "Unsorted"
var completed_levels = 0

var level_pack_dict = {}
var pack_list_dict = {}
var settings_dict = {
	"is_muted":false,
	"tutorial_complete":false,
	"rate_contact_popup_shown":false,
	"hi_score_popup_shown":false
}

signal level_saved

func _ready():
	load_settings()
	stage_manager.connect("level_pack_changed", self, "_on_level_pack_changed")
	audio_manager.connect("is_muted_changed", self, "_on_is_muted_changed")
	pass

func _on_is_muted_changed(is_muted):
	set_setting("is_muted", is_muted)

func load_settings():
	# Check if a save file already exists
	var save_file = File.new()
	if !save_file.file_exists(USER + SETTINGS_FILE):
		return
	
	# Open file and save extract dictionary contents
	save_file.open(USER + SETTINGS_FILE, File.READ)
	var temp_settings = {}
	temp_settings.parse_json(save_file.get_line())
	save_file.close()
	
	# Overwrite default settings where they have been saved
	for key in temp_settings.keys():
		settings_dict[key] = temp_settings[key]

func get_setting(setting):
	return settings_dict[setting]

func set_setting(setting, val):
	settings_dict[setting] = val	
	
	var save_file = File.new()
	save_file.open(USER + SETTINGS_FILE, File.WRITE)
	save_file.store_line(settings_dict.to_json())
	save_file.close()

func _on_level_pack_changed(new_level_pack):
	level_pack = new_level_pack
	load_level_pack()

func load_level_pack():
	level_pack_dict = get_level_pack_save_file(level_pack)
	pass

func get_level_pack_save_file(pack):
	var level_pack_dict = {}
	# Check if a save file already exists
	var save_file = File.new()
	if !save_file.file_exists(USER + pack):
		return level_pack_dict
	
	# Open file and save extract dictionary contents
	save_file.open(USER + pack, File.READ)
	level_pack_dict.parse_json(save_file.get_line())
	save_file.close()
	
	return level_pack_dict

func load_pack_list():
	# Update completed levels count
	completed_levels = 0
	
	# Get pack names from level order
	var packs = level_order.packs
	
	# Clear previous dictionary
	pack_list_dict = {}
	
	# For each pack in the list
	for pack in packs:
		# Read info from save file and level order file
		var state = get_completion_state_in_pack(pack)
		
		var single_pack_dict = {
			"n_levels":state["n_levels"],
			game.LVL.COMPLETE:state[game.LVL.COMPLETE],
			game.LVL.GREAT:state[game.LVL.GREAT],
			game.LVL.PERFECT:state[game.LVL.PERFECT],
		}
		
		pack_list_dict[pack] = single_pack_dict
		
		completed_levels += state[game.LVL.COMPLETE] + state[game.LVL.GREAT] + state[game.LVL.PERFECT]
	pass

func get_completion_state_in_pack(pack):
	var levels = level_order.get_level_array(pack)
	var save_file = get_level_pack_save_file(pack)
	
	var state = {
		"n_levels":levels.size(),
		game.LVL.COMPLETE:0,
		game.LVL.GREAT:0,
		game.LVL.PERFECT:0,
		game.LVL.UNBEATEN:0
	}
	
	for level in levels:
		if save_file.has(level):
			state[int(save_file[level].state)] += 1
		else:
			state[game.LVL.UNBEATEN] += 1
	
	return state

func save_level(level_name, n_moves, state):
	var prev_state = get_completion_state(level_name)
	
	# If nothing has changes, don't need to resave file
	if state == prev_state and \
	n_moves == get_n_moves(level_name):
		return
	
	# Add to completed level count if level was previously unbeaten, as it has now changed
	if prev_state == game.LVL.UNBEATEN:
		completed_levels += 1
	
	state = min(state, prev_state)
	n_moves = min(n_moves, get_n_moves(level_name))
	
	# Save level pack file
	var save_dict = {
		n_moves=n_moves,
		state=state
		}
	
	level_pack_dict[level_name] = save_dict
	
	var save_file = File.new()
	save_file.open(USER + level_pack, File.WRITE)
	save_file.store_line(level_pack_dict.to_json())
	save_file.close()
	
	emit_signal("level_saved", save_dict)
	pass

func get_completion_state(level_name):
	if level_pack_dict.has(level_name):
		return int(level_pack_dict[level_name].state)
	else:
		return int(game.LVL.UNBEATEN)

func get_n_moves(level_name):
	if level_pack_dict.has(level_name):
		return int(level_pack_dict[level_name].n_moves)
	else:
		return int(game.MAX_SCORE)

func get_completed_levels():
	return completed_levels
