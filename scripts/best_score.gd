# script: best_score

extends Label

export var COLOUR_0 = Color(255/255.0, 213/255.0, 0/255.0, 1)
export var COLOUR_1 = Color(82/255.0, 181/255.0, 255/255.0, 1)
export var COLOUR_2 = Color(244/255.0,237/255.0,215/255.0, 1)

var colour_dict = {
	game.LVL.UNBEATEN:COLOUR_2,
	game.LVL.COMPLETE:COLOUR_2,
	game.LVL.GREAT:COLOUR_1,
	game.LVL.PERFECT:COLOUR_0
}

var best_score

func _ready():
	utils.get_main_node().connect("node_ready", self, "_on_level_ready")
	pass

func _on_level_ready():
	var state = save_manager.get_completion_state(utils.get_main_node().level_name)
	
	# Don't show if the level hasn't been beaten yet
	if state == game.LVL.UNBEATEN:
		hide()
		return
	
	# Set the number and the colour
	best_score = save_manager.get_n_moves(utils.get_main_node().level_name)
	set_text(str(best_score))
	set("custom_colors/font_color", colour_dict[state])