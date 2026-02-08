extends ScrollContainer

var btn_level_pack = preload("res://scenes/btn_level_pack.tscn")
var btn_level_pack_locked = preload("res://scenes/btn_level_pack_locked.tscn")
var pad = preload("res://scenes/pad.tscn")
#var test_delete_save = preload("res://scenes/test_delete_save_data.tscn")
var test_rate_link = preload("res://scenes/test_rate_link.tscn")
var test_contact_button = preload("res://scenes/test_contact_button.tscn")
#var test_popup_contact = preload("res://scenes/test_popup_contact.tscn")

# Grid padding variables
onready var sep = get_node("vbox_scroll").get("custom_constants/separation")
var std_pad = 125
var top_limit = std_pad
var bottom_limit = std_pad
var first_draw = true
var is_pressed = false

var increment = 1500

var bottom_margin_original= 0

func _ready():
	save_manager.load_pack_list()
	add_all_level_packs()
	
	ad_manager.connect("banner_height_changed", self, "_on_banner_height_changed")
	bottom_margin_original = get_margin(MARGIN_BOTTOM)
	_on_banner_height_changed()
	
	calculate_bottom_limit()
	set_process(true)
	connect("input_event", self, "_on_input_event")
	pass

func _process(delta):
	# Setting v_scroll in ready doesn't work properly
	if first_draw:
		first_draw = false
		set_v_scroll(std_pad)
		set_process(false)
		return
	
	var pos = get_v_scroll()
	
	var target = null
	if pos < top_limit:
		target = top_limit
	if pos > bottom_limit:
		target = bottom_limit
	
	# Don't need to move scroll container
	if target == null:
		return
	
	if abs(pos - target) < delta*increment:
		# Target has been reached
		set_v_scroll(target)
		set_process(false)
		return
	
	set_v_scroll(sign(target-pos)*increment*delta + pos)
	
	pass

func _on_input_event(ev):
	if ev.type == InputEvent.MOUSE_BUTTON:
		if ev.is_pressed():
			set_process(false)
			is_pressed = true
		else:
			set_process(true)
			is_pressed = false
	pass

func add_all_level_packs():
	# Add top padding
	add_padding()
	
	for pack in level_order.packs:
		# Check if pack is locked
		if level_order.pack_locked_conditions[pack] != null:
			# If unlock conditions are not met, load locked button and continue to next pack
			var conditions = level_order.pack_locked_conditions[pack]
			var levels_to_go = levels_to_go(conditions)
			if levels_to_go > 0:
				var btn = btn_level_pack_locked.instance()
				get_node("vbox_scroll").add_child(btn)
				btn.set_unlock_text(conditions.completion, levels_to_go, conditions.level_pack, pack)
				
				continue
		
		# if level pack is not locked, then load it normally	
		add_level_pack_button(pack)
		pass
	
	# Add additional buttons
	add_padding(40)
	get_node("vbox_scroll").add_child(test_contact_button.instance())
#	get_node("vbox_scroll").add_child(test_popup_contact.instance())
#	get_node("vbox_scroll").add_child(test_delete_save.instance())
		
	# End padding
	add_padding()

func add_level_pack_button(pack):
	# Instantiate node
	var btn = btn_level_pack.instance()
	get_node("vbox_scroll").add_child(btn)
	
	# Set button to have correct settings
	btn.set_lp_name(pack, level_order.pack_subtitle[pack])
	
	# Set complete level fraction
	var complete_levels = save_manager.pack_list_dict[pack][game.LVL.COMPLETE] + \
						save_manager.pack_list_dict[pack][game.LVL.GREAT] + \
						save_manager.pack_list_dict[pack][game.LVL.PERFECT]
	var state = game.LVL.UNBEATEN
	
	if save_manager.pack_list_dict[pack].n_levels == save_manager.pack_list_dict[pack][game.LVL.PERFECT]:
		state = game.LVL.PERFECT
	elif save_manager.pack_list_dict[pack].n_levels == \
			save_manager.pack_list_dict[pack][game.LVL.GREAT] + \
			save_manager.pack_list_dict[pack][game.LVL.PERFECT]:
		state = game.LVL.GREAT
	elif save_manager.pack_list_dict[pack].n_levels == complete_levels:
		state = game.LVL.COMPLETE

	btn.set_completion_info(state, complete_levels, save_manager.pack_list_dict[pack].n_levels)

func levels_to_go(conditions):
	var levels_to_go = conditions.n_levels
	
	if game.LVL.PERFECT <= conditions.completion:
		levels_to_go -= save_manager.pack_list_dict[conditions.level_pack][game.LVL.PERFECT]
	if game.LVL.GREAT <= conditions.completion:
		levels_to_go -= save_manager.pack_list_dict[conditions.level_pack][game.LVL.GREAT]	
	if game.LVL.COMPLETE <= conditions.completion:
		levels_to_go -= save_manager.pack_list_dict[conditions.level_pack][game.LVL.COMPLETE]
	
	if levels_to_go <= 0:
		levels_to_go = 0
	
	return levels_to_go

func calculate_bottom_limit():
	bottom_limit = get_node("vbox_scroll").get_size().y - std_pad

	# v_scroll is calculated from top, so take into account the height of the scroll area
	bottom_limit -= get_size().y

	bottom_limit = max(bottom_limit, top_limit)

func _on_banner_height_changed():
	var bottom_margin = bottom_margin_original
	if ad_manager.show_ads:
		bottom_margin += ad_manager.banner_height + bottom_margin
	if utils.is_device_iphone_x():
		bottom_margin += utils.get_bottom_iphone_x_offset()
	set_margin(MARGIN_BOTTOM, bottom_margin)

func add_padding(height = std_pad):
	var p = pad.instance()
	p.set_custom_minimum_size(Vector2(10, height))
	get_node("vbox_scroll").add_child(p)