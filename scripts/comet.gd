# script: comet

# NOTE: This node assumes constant frame rate, as it gives equal weight to
# each frame in process
extends Node2D

onready var parent = get_parent()

# Constants
const MAX_TRAIL_LEN = 32
const MIN_DIST = 1.0 # Pixels

# Export variables
export var n_points = 8
export var color = Color()
export var width = 16

# Variables
var is_active = true setget set_is_active, get_is_active
var points = Vector2Array()
var poly = Vector2Array()
var active_points = 1
var scale = 1

func _ready():
	if !parent.has_method("get_pos") || !parent.has_method("get_scale"):
		print("Comet does not have appropriate parent node")
		set_hidden(true)
	scale = (1.0/parent.get_scale().x)
	
	# Set the array length and initialize. Polygon has two vertices for each point
	# except the final point only has one vertex (2*N - 1 total)
	points.resize(min(n_points, MAX_TRAIL_LEN))
	poly.resize(min(n_points*2-1, MAX_TRAIL_LEN*2-1))
	
	for idx in range(n_points):
		points.set(idx, parent.get_pos())
	pass
	
	set_process(true)

func _process(delta):
	# Update values only if the new point is different
	if points[0].distance_squared_to(parent.get_pos()) > MIN_DIST:
		# We have added an active point
		active_points = min(active_points + 1, n_points)
		update_values(parent.get_pos())
	else:
		# A point has become inactive
		active_points = max(active_points - 1, 1)
	
	# If there is more than one active point, draw the comet
	if active_points > 1:
		create_polygon()
	update()
	pass

func _draw():
	if active_points > 1:
		var active_poly = Vector2Array()
		
		for idx in range(active_points*2-1):
			active_poly.push_back(poly[idx])
		# Draw polygon
		assert(active_poly.size() >= 3)
		draw_colored_polygon(active_poly, color)
	pass

func create_polygon():
	assert(active_points != 1)
	
	# Get the normal vector between the first two points
	var normal_vec = (points[0] - points[1]).normalized().rotated(PI/2)
	
	# Add the points associated with the first point
	poly.set(0, width*normal_vec)
	poly.set(active_points*2 - 2, -width*normal_vec)
	
	var mid_point
	
	# Loop through middle points
	var w = float(width)
	for i in range(1, active_points-1):
		var p1 = Vector2(0.0, 0.0)
		var p2 = Vector2(0.0, 0.0)
		
		# Add poly vertices from point i due to line between point i
		# and i-1
		p1 = (points[i]-points[0])*scale + w*normal_vec
		p2 = (points[i]-points[0])*scale - w*normal_vec
		
		# Calculate line between point i+1 and i
		normal_vec = (points[i] - points[i+1]).normalized().rotated(PI/2)
		
		# Update width value
		w = width*(float(active_points - (i + 1))/(active_points - 1))
				
		# Update poly vertices from point i based on effect from line
		# between point i+1 and i
		p1 = (p1 + ((points[i]-points[0])*scale + w*normal_vec))/2.0
		p2 = (p2 + ((points[i]-points[0])*scale - w*normal_vec))/2.0										
		mid_point = (p1+p2)/2
		
		# Add points to polygon
		poly.set(i, p1)
		poly.set(active_points*2 - 2 - i, p2)
		pass
	
	# Add last comet point at mid_point of previous point to avoid bad polygon draw
	if active_points > 2:
		poly.set(active_points-1, mid_point)
	else:
		poly.set(active_points-1, (points[active_points-1]-points[0])*scale)
	
	pass

func update_values(new_point):
	# Shuffle old points along array
	for idx in range(active_points-1, 0, -1):
		points.set(idx, points[idx-1])
	
	# Add new point
	points.set(0, new_point)
	pass

func set_is_active(val):
	is_active = val
	set_process(val)
	pass

func get_is_active():
	return is_active
	pass
