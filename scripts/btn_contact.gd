extends Patch9Frame

var button_was_pressed = false
var button_down_pos

func _ready():
	pass

func _input_event(ev):
	if ev.type == InputEvent.MOUSE_BUTTON:
		# Check if press landed on button
		if ev.is_pressed():
			button_was_pressed = true
			button_down_pos = get_global_pos()
		# Upon release, if the button was previously pressed and the screen hasn't scrolled, press button
		elif !ev.is_pressed() and button_was_pressed and button_down_pos == get_global_pos() and get_global_rect().has_point(ev.global_pos):
			_on_button_pressed()
		else:
			button_was_pressed = false

func _on_button_pressed():
	OS.shell_open("mailto:support@pathslider.com")
	pass