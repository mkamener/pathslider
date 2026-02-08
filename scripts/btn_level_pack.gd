# script: btn_level_pack

extends Container

var tex_dict = {
		game.LVL.PERFECT: "perfect", 
		game.LVL.GREAT: "great",
		game.LVL.COMPLETE: "complete",
		game.LVL.UNBEATEN: "ready"
}

var tex_array = ["perfect", "great", "complete", "ready"]

var lp_name = "" setget set_lp_name

onready var level_pack_name = get_node("level_pack_name")
onready var complete_fraction = get_node("complete_fraction")
onready var level_pack_subtitle = get_node("level_pack_subtitle")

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

func set_completion_info(state, complete_levels, total_levels):
	complete_fraction.set_text(str(complete_levels) + " / " + str(total_levels))
	
	set_visible_texture(state)

func set_visible_texture(state):
	for tex in tex_array:
		get_node(tex).set_hidden(tex != tex_dict[state])
	# Set text colour
	if state == game.LVL.PERFECT or state == game.LVL.COMPLETE:
		level_pack_name.set("custom_colors/font_color", Color(0, 0, 0, 1))
		complete_fraction.set("custom_colors/font_color", Color(0, 0, 0, 1))
		level_pack_subtitle.set("custom_colors/font_color", Color(0, 0, 0, 1))
	elif state == game.LVL.GREAT:
		level_pack_name.set("custom_colors/font_color", Color(1, 1, 1, 1))
		complete_fraction.set("custom_colors/font_color", Color(1, 1, 1, 1))
		level_pack_subtitle.set("custom_colors/font_color", Color(1, 1, 1, 1))
	pass

func set_lp_name(name, subtitle):
	lp_name = name
	level_pack_name.set_text(name)
	level_pack_subtitle.set_text(subtitle)
	pass

func _on_button_pressed():
	stage_manager.set_level_pack(lp_name)
	stage_manager.change_stage(stage_manager.LEVEL_SELECT_MENU)
	pass