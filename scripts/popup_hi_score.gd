extends Control

signal popup_closed

onready var anim = get_node("anim")

func _ready():
	set_hidden(true)
	utils.get_main_node().connect("node_ready", self, "_on_level_ready")
	pass

func _on_level_ready():
	if analysis.show_popup_hi_score():
		popup()

func popup():
	# Save popup event so it doesn't happen again
	save_manager.set_setting("hi_score_popup_shown", true)
	
	# Disable swipe
	utils.get_main_node().get_node("player/swipe").set_process_unhandled_input(false)
	
	set_hidden(false)
	set_buttons(true)
	
	# Display popup
	anim.play("fade_in")
	anim.connect("finished", self, "enable_buttons")

func enable_buttons():
	set_buttons(true)

func set_buttons(val):
	get_node("border/vbox/btn_close").set_enabled(val)

func close_popup():
	set_buttons(false)
	get_node("anim_arrow").stop_all()
	set_hidden(true)
	utils.get_main_node().get_node("player/swipe").set_process_unhandled_input(true)
	emit_signal("popup_closed")