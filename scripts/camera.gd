# script: camera

extends Camera2D

onready var hud = utils.get_main_node().get_node("hud")
onready var top_cntr = utils.get_main_node().get_node("hud").find_node("top_cntr")
onready var bottom_cntr = utils.get_main_node().get_node("hud").find_node("bottom_cntr")

var camera_resolution = Vector2() setget ,get_camera_resolution

# Size of one square
const UNIT_LENGTH = 64.0
const PAD_MULTIPLIER = 2

var min_x_pos = 0.0
var max_x_pos = 0.0
var min_y_pos = 0.0
var max_y_pos = 0.0

var ignore_node = ["hud", "boundaries", "camera", "background", "player", "anim", "tutorial"]

var is_camera_set = false
signal camera_set

func _ready():
	utils.get_main_node().get_node("hud").connect("hud_ready", self, "set_camera")
	pass

func get_camera_resolution():
	return camera_resolution

func set_camera():
	# Initialise min and max to player
	var player = utils.get_main_node().get_node("player")
	initialise_min_and_max(player)
	
	# Recursively look through all other nodes in scene
	find_min_and_max_range(get_parent())
	
	# Calculate the zoom for the camera
	var x_len = max_x_pos - min_x_pos
	var y_len = max_y_pos - min_y_pos
	
	# Calulate safe area
	var safe_area = Vector2( utils.get_resolution().x, \
		bottom_cntr.get_pos().y - top_cntr.get_size().y - UNIT_LENGTH)
		
	var zoom_x = (x_len + PAD_MULTIPLIER*UNIT_LENGTH) / safe_area.x
	var zoom_y = (y_len + PAD_MULTIPLIER*UNIT_LENGTH) / safe_area.y
	
	var zoom = max(zoom_x, zoom_y)
	set_zoom(Vector2(zoom, zoom))
	camera_resolution = utils.get_resolution()*get_zoom()
	
	# Calculate camera y_pos offset
	var factor = 0.4
	var y_pos_offset = int(max(0, safe_area.y*factor*zoom - y_len*0.5))
	
	set_pos(Vector2(min_x_pos + x_len*0.5 - camera_resolution.x*0.5, \
					 min_y_pos - y_pos_offset - top_cntr.get_size().y*zoom - UNIT_LENGTH*0.5))
	
	emit_signal("camera_set")
	is_camera_set = true

# Recursively look through tree of nodes
func find_min_and_max_range(obj):
	update_min_and_max(obj)
	
	for child in obj.get_children():
		# Ignore nodes listed in array
		if ignore_node.has(child.get_name()):
			continue
		
		find_min_and_max_range(child)
	pass

func update_min_and_max(obj):
	if !obj.has_method("get_pos"):
		return
	
	# Ignore objects which have the position set to (0,0)
	if obj.get_pos().length_squared() <= utils.EPS:
		return
	
	min_x_pos = min(obj.get_pos().x, min_x_pos)
	min_y_pos = min(obj.get_pos().y, min_y_pos)
	max_x_pos = max(obj.get_pos().x, max_x_pos)
	max_y_pos = max(obj.get_pos().y, max_y_pos)

func initialise_min_and_max(obj):
	min_x_pos = obj.get_pos().x
	min_y_pos = obj.get_pos().y
	max_x_pos = obj.get_pos().x
	max_y_pos = obj.get_pos().y