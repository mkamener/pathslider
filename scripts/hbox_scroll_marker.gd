extends HBoxContainer

var scroll_marker = preload("res://scenes/scroll_marker.tscn")

onready var scroll_cntr = get_parent().get_node("scroll_level_grids")

func _ready():
	create_markers()
	
	var height = 0
	if ad_manager.show_ads:
		height = height + ad_manager.banner_height
	if utils.is_device_iphone_x():
		height = height + utils.get_bottom_iphone_x_offset()
	set_margin(1, height + get_margin(1))
	pass

func create_markers():
	if scroll_cntr.targets.size() == 1:
		return
	
	for i in range(scroll_cntr.targets.size()):
		add_child(scroll_marker.instance())
	get_child(scroll_cntr.curr_target).set_active(true)
	
	scroll_cntr.connect("target_changed", self, "_on_target_changed")

func _on_target_changed(idx):
	for i in range(get_child_count()):
		get_child(i).set_active(i == idx)