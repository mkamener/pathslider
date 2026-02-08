# script: boundary_generator
extends Node2D

onready var camera = utils.get_main_node().get_node("camera")
var offset = 0.2

func _ready():
	camera.connect("camera_set", self, "init_boundaries")

func init_boundaries():
	var camera_size = camera.get_camera_resolution() 
	
	var pos = Vector2(0,0)
	var size = Vector2(0,0)
	var boundary
	
	# Boundary 1
	pos.x = camera.get_pos().x + camera_size.x/2
	pos.y = camera.get_pos().y - camera_size.y*offset
	size.x = camera_size.x
	size.y = camera_size.y*offset/2
	boundary = get_node("boundary1")
	set_boundary_params(boundary, pos, size)
	
	# Boundary 2
	pos.x = camera.get_pos().x + camera_size.x/2
	pos.y = camera.get_pos().y + camera_size.y*(1 + offset)
	size.x = camera_size.x
	size.y = camera_size.y*offset/2
	boundary = get_node("boundary2")
	set_boundary_params(boundary, pos, size)
	
	# Boundary 3
	pos.x = camera.get_pos().x - camera_size.x*offset
	pos.y = camera.get_pos().y + camera_size.y/2
	size.x = camera_size.x*offset/2
	size.y = camera_size.y
	boundary = get_node("boundary3")
	set_boundary_params(boundary, pos, size)
	
	# Boundary 4
	pos.x = camera.get_pos().x + camera_size.x*(1 + offset)
	pos.y = camera.get_pos().y + camera_size.y/2
	size.x = camera_size.x*offset/2
	size.y = camera_size.y
	boundary = get_node("boundary4")
	set_boundary_params(boundary, pos, size)
	pass

func set_boundary_params(boundary, pos, size):
	boundary.set_pos(pos)
	var rect = boundary.get_node("coll").get_shape()
	rect.set_extents(size)
	boundary.get_node("coll").set_shape(rect)
	pass