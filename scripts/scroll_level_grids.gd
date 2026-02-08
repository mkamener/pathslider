# script: scroll_level_grids

extends ScrollContainer

var level_pack = null

var level_grid = preload("res://scenes/level_grid.tscn")
var pad = preload("res://scenes/pad.tscn")
onready var hbox = get_node("hbox_scroll")

var prev_level_num = level_order.get_number_of_level(stage_manager.get_prev_level())
var levels_per_grid = 20

# Grid organisation variables
var overpad = 200
var grid_size = 535
onready var sep = get_node("hbox_scroll").get("custom_constants/separation")
onready var std_pad = (850 - grid_size)/2 - sep 

# Snap to screen target variables
var curr_target = 0
var targets = []
var increment = 1500
var tolerance = 100

var first_draw = true

signal target_changed
signal scroll_level_grids_ready

func _ready():	
	# Get current level pack from stage manager
	level_pack = stage_manager.get_level_pack() 
	
	# Determine which screen position to display first
	curr_target = int((prev_level_num-1)/levels_per_grid)
	
	add_padding()
	
	var level_num = 1
	
	# If there are more levels to come, continue creating grids
	while level_num <= level_order.get_n_levels():
		var grid_cntr = level_grid.instance()
		hbox.add_child(grid_cntr)
		
		add_scroll_target()
		
		# Set all the levels for that grid
		for child in grid_cntr.get_children():
			if level_num > level_order.get_n_levels():
				break
			
			# Set the level link
			child.set_linked_level(level_order.get_level_as_path(level_num))
			
			# Set the level state
			var completion_state = save_manager.get_completion_state(level_order.get_level_number(level_num))
			child.set_completion_state(completion_state)
			
			# Set the level number
			child.set_level_number(level_num)
			
			level_num += 1
	
	add_padding()
	set_process(true)
	set_process_input(true)
	connect("input_event", self, "_on_input_event")
	emit_signal("scroll_level_grids_ready")
	pass

func _process(delta):
	# Setting h_scroll in ready doesn't work properly
	if first_draw:
		first_draw = false
		set_h_scroll(targets[curr_target])
		set_process(false)
		return
	
	var pos = get_h_scroll()
	
	if abs(pos - targets[curr_target]) < delta*increment:
		# Target has been reached
		set_h_scroll(targets[curr_target])
		set_process(false)
		return
	
	set_h_scroll(sign(targets[curr_target]-pos)*increment*delta + pos)
	pass

func _input(ev):
	if ev.is_action_pressed("right"):
		set_next_target(1)
		set_process(true)
	if ev.is_action_pressed("left"):
		set_next_target(-1)
		set_process(true)

func _on_input_event(ev):
	if ev.type == InputEvent.MOUSE_BUTTON:
		if ev.is_pressed():
			set_process(false)
		else:
			set_new_target()
			set_process(true)
	pass

func add_scroll_target():
	targets.append( (sep + grid_size)*targets.size() + overpad )
	pass

func add_padding():
	var p = pad.instance()
	p.set_custom_minimum_size(Vector2(std_pad+overpad, std_pad))
	hbox.add_child(p)

func set_new_target():
	var pos = get_h_scroll()
	
	if abs(pos - targets[curr_target]) < tolerance:
		return
	
	set_next_target(sign(pos - targets[curr_target]))

func set_next_target(next_target_direction):
	curr_target = clamp(curr_target + next_target_direction, 0, targets.size() - 1)
	emit_signal("target_changed", curr_target)
	