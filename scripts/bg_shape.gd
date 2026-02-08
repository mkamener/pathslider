# script: bg_shape

extends Polygon2D

const ANGLE_LENGTH = Vector2(1.0, -1.0)/sqrt(2)
const ANGLE_WIDTH  = Vector2(-1.0, 0)

export(bool) var is_top = true
var width = 0.35
var length = 1.0
var duration = 15
var pause_between_shapes = 1

var is_first_animation = true

var res
var min_res

var v_width
var v_up
var v_length
var move_length

signal anim_finished

func _ready():
	if utils.get_main_node().has_node("camera"):
		res = utils.get_main_node().get_node("camera").get_camera_resolution()
	else:
		res = utils.get_resolution()
	min_res = min(res.x, res.y)
	
	v_width  = min_res*width*ANGLE_WIDTH
	v_up     = min_res*width*Vector2(0.0, -1.0)
	v_length = min_res*length*ANGLE_LENGTH
	move_length = v_length
	
	get_material().set("shader_param/opacity", 1.0)
	pass

func assign_points():
	var new_points = Vector2Array()
	
	# Choose random bottom style
	if utils.random_bool():
		new_points.append(-v_width/2.0)
		new_points.append(v_width/2.0)
	else:
		new_points.append(-v_up/2.0)
		new_points.append(v_up/2.0)
	# Choose random top style
	if utils.random_bool():
		new_points.append(v_width/2.0 + v_length)
		new_points.append(-v_width/2.0 + v_length)
	else:
		new_points.append(v_up/2.0 + v_length)
		new_points.append(-v_up/2.0 + v_length)
	set_polygon(new_points)
	
	if is_top:
		set_offset(v_width/2.0 - v_length/2.0)
	else:
		set_offset(-v_width/2.0 - v_length/2.0)
	pass


func set_animation():
	var pos1 = Vector2()
	var pos2 = Vector2()
	if is_top:
		pos1 = get_pos() - move_length
		pos2 = get_pos() + move_length
	else:
		pos1 = get_pos() + move_length
		pos2 = get_pos() - move_length
	get_node("twn_pos").start_tween(pos1, pos2, duration)
	set_fade(duration)

func set_fade(total_duration):
	if get_name() == "bottom":
		return
	
	var fade_time = total_duration*0.05
	var wait_time
	var twn_fade = get_node("twn_fade")
	
	if is_first_animation:
		wait_time = total_duration - fade_time
		is_first_animation = false
	else:
		wait_time = total_duration - 2*fade_time
		twn_fade.fade_in(fade_time)
		yield(twn_fade, "tween_complete")
	
	# Create timer
	var t = Timer.new()
	t.set_wait_time(wait_time)
	t.set_one_shot(true)
	self.add_child(t)
	
	# Start timer
	t.start()
	yield(t, "timeout")
	
	twn_fade.fade_out(fade_time)
	yield(twn_fade, "tween_complete")
	
	# Pause until next shape begins
	t.set_wait_time(pause_between_shapes)
	t.set_one_shot(true)
	t.start()
	yield(t, "timeout")
	t.queue_free()
	
	emit_signal("anim_finished")

func set_shape(pos, offset, move_ratio):
	if is_top:
		pos += offset*ANGLE_WIDTH
	else:
		pos -= offset*ANGLE_WIDTH
	move_length = v_length*move_ratio
	set_pos(pos)
	assign_points()
	set_animation()
	pass
