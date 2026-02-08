# script: end_polygon

extends Polygon2D

onready var res = utils.get_resolution()

var overhang_fraction = 0.3
var overhang
var size

func _ready():
	get_parent().get_parent().connect("ready", self, "_on_parent_ready")

func _on_parent_ready():
	size = get_parent().get_size()
	size.x = ceil(size.x)
	size.y = ceil(size.y)
	
	overhang = int(overhang_fraction*res.x)
	if get_name() == "poly_right":
		set_right_polygon()
	if get_name() == "poly_left":
		set_left_polygon()
	pass

func set_right_polygon():
	var points = Vector2Array()
	points.append(Vector2(-overhang, 0.0))
	points.append(Vector2(size.x, 0.0))
	points.append(Vector2(size.x, size.y))
	points.append(Vector2(0.0, size.y))
	set_polygon(points)
	pass

func set_left_polygon():
	var points = Vector2Array()
	points.append(Vector2(0.0, 0.0))
	points.append(Vector2(size.x, 0.0))
	points.append(Vector2(size.x + overhang, size.y))
	points.append(Vector2(0.0, size.y))
	set_polygon(points)
	pass
