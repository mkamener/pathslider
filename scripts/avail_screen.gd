extends Container

signal hud_screen_ready

func _init():
	var height = 0
	if ad_manager.show_ads:
		height = height + ad_manager.banner_height
	if utils.is_device_iphone_x():
		height = height + utils.get_bottom_iphone_x_offset()

	set_size(utils.get_resolution() - Vector2(0.0, height))

func _ready():
#	var height = 0
#	if ad_manager.show_ads:
#		height = height + ad_manager.banner_height
#	if utils.is_device_iphone_x():
#		height = height + utils.get_bottom_iphone_x_offset()
#
#	set_size(utils.get_resolution() - Vector2(0.0, height))
	
	emit_signal("hud_screen_ready")
	pass
