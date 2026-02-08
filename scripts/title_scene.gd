extends Node

const LEVEL_PACK_MENU = "res://stages/level_pack_menu.tscn"
const TUTORIAL_1      = "res://stages/level_pool/tutorial_1.tscn"

export var display_time = 2

func _ready():
	var timer = get_node("timer")
	timer.connect("timeout", self, "move_to_next_scene")
	timer.set_wait_time(display_time)
	timer.start()

	
func move_to_next_scene():
	if save_manager.get_setting("tutorial_complete"):
		stage_manager.fade_from_splash(LEVEL_PACK_MENU)
	else:
		stage_manager.set_level_pack("Tutorial")
		stage_manager.fade_from_splash(TUTORIAL_1)
	pass
