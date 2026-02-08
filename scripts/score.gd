# script: score

extends Label

onready var player = utils.get_main_node().get_node("player")
onready var hud = utils.get_main_node().get_node("hud")

var score = 0 setget ,get_score

func _ready():
	player.connect("player_move", self, "_on_player_move")
	hud.connect("hud_colour_changed", self, "_on_hud_colour_changed")
	pass

func _on_player_move():
	score += 1
	score = int(min(score,game.MAX_SCORE)) 
	update_score()
	pass

func update_score():
	set_text(str(score))
	pass

func get_score():
	return score

func _on_hud_colour_changed(colour):
	set("custom_colors/font_color", colour)
	pass