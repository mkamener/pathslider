# script: level

extends Node

signal node_ready

export var gold = 6
export var silver = 8

var level_name
var curr_level_path

const level_select_menu = "res://stages/level_select_menu.tscn"
const level_order_path = "res://stages/level_order.tscn"
const level_pool = "res://stages/level_pool/"

func _ready():
	level_name = get_filename().get_file()
	stage_manager.set_curr_level(level_name)
	
	# Set path to current level
	curr_level_path = get_filename()
	
	emit_signal("node_ready")
	audio_manager.start_new_level()
	
	# Print info to console
	print("Level: ", level_order.get_number_of_level(level_name), \
		"\t File: ",get_filename().get_file())
	pass

func _notification(what):
	if OS.get_name() == "Android" and what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST:
		if get_node("player").get_state() == get_node("player").STATE.GOAL:
			restart_level()
		else:
			load_level_select_menu()

func has_blocks(type):
	var block_dict = {"blue": "group1", "green": "group2"}
	var node = find_node(block_dict[type])
	if node == null:
		return false
	if node.get_child_count() > 0:
		return true
	return false

func has_next_level():
	return level_order.has_next_level(level_name)

func has_prev_level():
	return level_order.has_prev_level(level_name)

func get_next_level():
	return level_pool.plus_file(level_order.get_next_level(level_name))

func get_prev_level():
	return level_pool.plus_file(level_order.get_prev_level(level_name))

func restart_level():
	stage_manager.set_prev_level(level_name)
	stage_manager.change_stage(curr_level_path)

func load_next_level():
	stage_manager.set_prev_level(level_name)
	stage_manager.change_stage(get_next_level())

func load_prev_level():
	stage_manager.set_prev_level(level_name)
	stage_manager.change_stage(get_prev_level())
	

func load_level_select_menu():
	stage_manager.set_level_pack(level_order.level_pack)
	stage_manager.set_prev_level(level_name)
	stage_manager.change_stage(level_select_menu)
