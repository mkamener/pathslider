# script: burst

extends Node2D

const MIN_RADIUS = 5.0
const MAX_TIME = 0.75    # seconds

export var COLOUR_0 = Color(255/255.0, 213/255.0, 0.0/255.0, 1)
export var COLOUR_1 = Color(82/255.0, 181/255.0, 255/255.0, 1)
export var COLOUR_2 = Color(244/255.0,237/255.0,215/255.0, 1)


onready var camera = utils.get_main_node().get_node("camera")

var camera_size
var camera_pos
var max_radius

var circle_colour = COLOUR_0
var square_colour = COLOUR_0
var square = Rect2()
var radius = 0
var t

signal draw_finished

func _ready():
	# Set burst scale to compensate for parent scaling
	var goal_scale = get_parent().get_scale()
	set_scale(Vector2(1.0/goal_scale.x, 1.0/goal_scale.y))
	
	if camera.is_camera_set:
		initialise_burst()
	else:
		camera.connect("camera_set", self, "initialise_burst")
	pass

func initialise_burst():
	camera_size = camera.get_camera_resolution()
	camera_pos = camera.get_pos()
	max_radius = max(camera_size.x, camera_size.y)*0.75
	
	# Calculate the square dimensions
	square = Rect2(camera_pos - get_parent().get_pos(), camera_size)
	square_colour.a = 0

func start_draw(val):
	set_finish_colour(val)
	t = 0
	square_colour.a = 0
	set_process(true)
	pass

func _process(delta):
	# Increment time
	t = min(t+delta, MAX_TIME)
	
	# Calculate the new radius and alpha
	var r_weight = 1 - pow((MAX_TIME - t)/MAX_TIME, 2)
	var a_weight = t/MAX_TIME
	
	radius = lerp(MIN_RADIUS, max_radius, r_weight)
	square_colour.a = lerp(0, 1, a_weight)
	
	# Redraw the sprite
	update()
	
	# Stop updating if end time has been reached
	if t >= MAX_TIME:
		set_process(false)
		emit_signal("draw_finished")
	pass

func _draw():
	if radius != 0:
		draw_n_circle(Vector2(0.0,0.0), radius, circle_colour, 64)
		#draw_circle(Vector2(0.0,0.0), radius, circle_colour)
	draw_rect(square, square_colour)
	pass

func set_finish_colour(val):
	if val == 0:
		circle_colour = COLOUR_0
		square_colour = COLOUR_0
	elif val == 1:
		circle_colour = COLOUR_1
		square_colour = COLOUR_1
	elif val == 2:
		circle_colour = COLOUR_2
		square_colour = COLOUR_2
	else:
		assert(false)
	pass

# Draws a circle with n vertices
func draw_n_circle(centre, radius, colour, n_points):
	# Do not allow a bad polygon to be drawn
	assert(radius != 0)
	assert(n_points >= 2)
	
	var points = Vector2Array()
	# Add all the points to the array
	for i in range(n_points):
		points.push_back(centre + \
			radius*Vector2(cos((i*2*PI)/n_points), sin((i*2*PI)/n_points)))
	# Draw the polygon
	draw_colored_polygon(points, colour)