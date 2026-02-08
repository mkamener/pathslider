extends Node

export var icon_colour = Color(1, 1, 1)

var hud_colour = icon_colour
var hud_opacity = 0.9

signal hud_colour_changed
signal hud_opacity_changed

func _ready():
	set_hud_colour(icon_colour)
	set_hud_opacity(hud_opacity)
	pass

func _notification(what):
    if OS.get_name() == "Android" and what == MainLoop.NOTIFICATION_WM_QUIT_REQUEST:
        get_tree().quit()

func set_hud_colour(colour):
	hud_colour = colour
	emit_signal("hud_colour_changed", hud_colour)

func set_hud_opacity(opacity):
	hud_opacity = opacity
	emit_signal("hud_opacity_changed", hud_opacity)
