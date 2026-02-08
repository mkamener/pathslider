# script: utils

extends Node2D

var screen_resolution = Vector2(Globals.get("display/width"),Globals.get("display/height"))
var iphone_x_resolution = Vector2(1125, 2436)
var is_iphone_x = false

const EPS = 0.0005

func _init():
	OS.set_window_size(Vector2(432,768))

func _ready():
	get_tree().get_root().connect("size_changed", self, "resize")
	screen_resolution = get_tree().get_root().get_visible_rect().size
	
	if OS.get_name() == "iOS" and OS.get_screen_size() == iphone_x_resolution:
		is_iphone_x = true
		print("Device is iPhone X") 
	
	if OS.get_name() == "Android":
		get_tree().set_auto_accept_quit(false)
	pass  

func resize():
	screen_resolution = get_tree().get_root().get_visible_rect().size

func get_main_node():
	# Skip over all global nodes
	var root_node = get_tree().get_root()
	return root_node.get_child(root_node.get_child_count()-1)
	pass

func get_digits(number):
	var str_number = str(number)
	var digits     = []
	
	for i in range(str_number.length()):
		digits.append(str_number[i].to_int())
	
	return digits
	pass

func get_resolution():
	return screen_resolution

func is_device_iphone_x():
	return is_iphone_x

func random_bool():
	randomize()
	return randi()%2

func get_top_iphone_x_offset():
	return 90.0 * (utils.get_resolution().y / utils.iphone_x_resolution.y)

func get_bottom_iphone_x_offset():
	return 120.0 * (utils.get_resolution().y / utils.iphone_x_resolution.y)

func open_mail_uri(subject=null):
	var subject_suffix = "PathSlider v" + game.VERSION + " " + OS.get_name()
	if subject == null:
		subject = subject_suffix
	else:
		subject = subject + " " + subject_suffix
	subject = subject.percent_encode()
	OS.shell_open("mailto:support@pathslider.com?subject=" + subject)

func open_rate_app_link():
	if OS.get_name() == "iOS":
		OS.shell_open("https://itunes.apple.com/us/app/pathslider/id1347618566?ls=1&mt=8")
		pass
	elif OS.get_name() == "Android":
		OS.shell_open("market://details?id=org.mkamener.android.pathslider")
	else:
		OS.shell_open("https://pathslider.com")
		pass
	pass

func open_twitter_link():
	OS.shell_open("https://twitter.com/mischkakamener")