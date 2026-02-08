# script: cntr_bg_shapes

extends Node2D

var res

func _ready():
	if utils.get_main_node().has_node("camera"):
		res = utils.get_main_node().get_node("camera").get_camera_resolution()
	else:
		res = utils.get_resolution()
	
	get_node("top").connect("anim_finished", self, "create_shapes")
	create_shapes()
	pass

func set_color(colour):
	for child in get_children():
		child.set_color(colour)
	pass

func create_shapes():
	var pos = get_random_point()
	var offset = get_random_offset()
	var move_ratio = get_random_move_ratio()
	for child in get_children():
		child.set_shape(pos, offset, move_ratio)

func get_random_point():
	var border = 0.35
	var pos = Vector2(0.0, 0.0)
	
	randomize()
	pos.x = rand_range(res.x*border, res.x*(1-border))
	pos.y = rand_range(res.y*border, res.y*(1-border))
	return pos

func get_random_offset():
	var offset_min = 0.040
	var offset_max = 0.3
	var min_res = min(res.x, res.y)
	
	randomize()
	return rand_range(offset_min*min_res, offset_max*min_res)

func get_random_move_ratio():
	var move_ratio_min = 0.2
	var move_ratio_max = 1.0
	
	randomize()
	return rand_range(move_ratio_min, move_ratio_max)