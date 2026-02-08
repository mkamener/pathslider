# script: lvl_button

extends Container

const LVL_LOCKED = "locked"
const LVL_READY = "ready"
const LVL_COMPLETE = "complete"

var linked_level = null setget set_linked_level
var level_state = LVL_LOCKED

var button_was_pressed = false
var button_down_pos

var tex_dict = {
		game.LVL.PERFECT: "perfect", 
		game.LVL.GREAT: "great",
		game.LVL.COMPLETE: "complete",
		game.LVL.UNBEATEN: "ready"
}

var tex_array = ["perfect", "great", "complete", "ready"]

func _ready():
	set_level_hidden(true)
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

func set_completion_state(completion_state):
	# Show active sprite
	level_state = completion_state
	for tex in tex_array:
		get_node(tex).set_hidden(tex != tex_dict[completion_state])

	# Set medal
#	get_node("medal_cntr").show_medal(completion_state)
	
	# Set text colour
	if completion_state == game.LVL.PERFECT or completion_state == game.LVL.COMPLETE:
		get_node("level_number").set("custom_colors/font_color", Color(0, 0, 0, 1))
	elif completion_state == game.LVL.GREAT:
		get_node("level_number").set("custom_colors/font_color", Color(1, 1, 1, 1))
	pass

func set_linked_level(lvl):
	if lvl == null:
		return
	set_level_hidden(false)
	linked_level = lvl
	pass

func set_level_number(n):
	get_node("level_number").set_text(str(n))

func _on_button_pressed():
	if linked_level != null:
		stage_manager.change_stage(linked_level)
	pass

func set_level_hidden(is_hidden):
	if is_hidden:
		set_opacity(0.0)
	else:
		set_opacity(1.0)
	pass
