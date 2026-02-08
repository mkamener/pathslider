extends Control

onready var anim = get_node("anim")

signal popup_closed

func _ready():
	set_hidden(true)
	pass

func popup():
	# Save popup event so it doesn't happen again
	save_manager.set_setting("rate_contact_popup_shown", true)
	
	# Display popup
	anim.play("fade_in")
	anim.connect("finished", self, "_on_fade_in_finished")

func _on_fade_in_finished():
	get_node("border/cntr_1").enable_buttons(true)
	get_node("border/cntr_2").enable_buttons(false)
	get_node("border/cntr_3").enable_buttons(false)
	pass

func close_popup():
	enable_buttons(false)
	set_hidden(true)
	emit_signal("popup_closed")

func enable_buttons(val):
	get_node("border/cntr_1").enable_buttons(val)
	get_node("border/cntr_2").enable_buttons(val)
	get_node("border/cntr_3").enable_buttons(val)
