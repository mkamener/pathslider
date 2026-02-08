extends CanvasLayer

onready var goal = utils.get_main_node().get_node("goal_controller").get_node("goal")
onready var score = find_node("score")
onready var best_score = find_node("best_score")
onready var button_utilities = find_node("button_utilities")
onready var end_menu = find_node("end_menu")

const HUD_COLOUR1 = Color(244/255.0, 237/255.0, 215/255.0)

var hud_colour = HUD_COLOUR1 setget set_hud_colour, get_hud_colour
var hud_opacity = 0.8 setget set_hud_opacity, get_hud_opacity

signal hud_colour_changed
signal hud_opacity_changed
signal disable_hud_buttons
signal end_level
signal hud_ready

func _ready():
	emit_signal("hud_colour_changed", hud_colour)
	emit_signal("hud_opacity_changed", hud_opacity)
	emit_signal("hud_ready")
	pass

func end_level(move_count):
	end_menu.set_finish_colour(move_count)
	end_menu.display_end_menu()
	emit_signal("end_level")
	pass

func fade_out_hud():
	emit_signal("disable_hud_buttons")
	change_hud_colour(Color(1,1,1))
	change_hud_opacity(0.0)

func set_hud_colour(colour):
	hud_colour = colour
	emit_signal("hud_colour_changed", hud_colour)

func get_hud_colour():
	return hud_colour

func set_hud_opacity(opacity):
	hud_opacity = opacity
	emit_signal("hud_opacity_changed", hud_opacity)

func get_hud_opacity():
	return hud_opacity

func change_hud_colour(new_colour):
	var twn = get_node("twn_colour")
	twn.interpolate_method(self,
				"set_hud_colour",
				get_hud_colour(),
				new_colour,
				0.75,
				Tween.TRANS_QUAD,
				Tween.EASE_OUT)
	twn.start()

func change_hud_opacity(new_opacity):
	var twn = get_node("twn_colour")
	twn.interpolate_method(self,
				"set_hud_opacity",
				get_hud_opacity(),
				new_opacity,
				0.75,
				Tween.TRANS_QUAD,
				Tween.EASE_OUT)
	twn.start()
