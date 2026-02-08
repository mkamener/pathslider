# script: stage_manager

extends CanvasLayer

const LEVEL_SELECT_MENU = "res://stages/level_select_menu.tscn"
const LEVEL_PACK_MENU = "res://stages/level_pack_menu.tscn"

var is_changing = false
var level_pack = "Unsorted" setget set_level_pack, get_level_pack
var prev_level = null setget set_prev_level, get_prev_level
var curr_level = null setget set_curr_level, get_curr_level

signal stage_changed
signal level_pack_changed
signal splash_finished
signal current_level_changed

func _ready():
	get_node("tex_black").set_size(utils.get_resolution())
	get_node("tex_black").hide()
	connect("splash_finished", ad_manager, "_on_splash_finished")
	pass

func change_stage(stage_path):
	
	get_node("tex_black").set_size(utils.get_resolution())
	if is_changing:
		return
	
	is_changing = true
	get_tree().get_root().set_disable_input(true)
	
	# fade to black
	get_node("anim").play("fade_in")
	audio_manager.scene_change()
	yield(get_node("anim"), "finished")

	
	# change stage
	get_tree().change_scene(stage_path)
	emit_signal("stage_changed")
	
	# fade from black
	get_node("anim").play("fade_out")
	yield(get_node("anim"), "finished")
	
	is_changing = false
	get_tree().get_root().set_disable_input(false)
	
	pass

func fade_from_splash(stage_path):
	
	get_node("tex_black").set_size(utils.get_resolution())
	if is_changing:
		return
	
	is_changing = true
	get_tree().get_root().set_disable_input(true)
	
	# fade to black
	get_node("anim").play("fade_in")
	audio_manager.scene_change()
	yield(get_node("anim"), "finished")

	emit_signal("splash_finished")
	
	# change stage
	get_tree().change_scene(stage_path)
	emit_signal("stage_changed")
	
	# fade from black
	get_node("anim").play("fade_out")
	yield(get_node("anim"), "finished")
	
	is_changing = false
	get_tree().get_root().set_disable_input(false)

func set_level_pack(val):
	level_pack = val
	emit_signal("level_pack_changed", level_pack)

func get_level_pack():
	return level_pack

func set_prev_level(val):
	prev_level = val

func get_prev_level():
	return prev_level

func set_curr_level(val):
	curr_level = val
	emit_signal("current_level_changed")

func get_curr_level():
	return curr_level