extends Sprite

var top_limit
var bottom_limit

onready var scroll_bar_length = get_scale().y
onready var scroll_area_length = get_parent().get_size().y
onready var scroll_box = get_node("../../scroll_level_packs")
onready var anim = get_node("anim")

func _ready():
	top_limit = scroll_box.top_limit
	bottom_limit = scroll_box.bottom_limit
	get_parent().connect("resized", self, "_on_parent_resized")
	set_opacity(0.0)
	set_process(true)
	
func _process(delta):
	# Move the scroll bar based on the current scroll position
	var v_scroll = scroll_box.get_v_scroll()
	var scroll_pos = v_scroll - top_limit
	var new_y = lerp(0.0, scroll_area_length - scroll_bar_length, scroll_pos/(bottom_limit - top_limit))
	
	# Adjust new scroll value if it is beyond limits
	if v_scroll < top_limit:
		new_y = lerp(-0.75*scroll_bar_length, 0.0, float(v_scroll)/top_limit)
	if v_scroll > bottom_limit:
		new_y = lerp(scroll_area_length - scroll_bar_length, scroll_area_length - scroll_bar_length + 0.75*scroll_bar_length, \
						(v_scroll - bottom_limit)/top_limit)
	
	# If scroll bar has moved, set new position
	if abs(new_y - get_pos().y) > utils.EPS:
		set_pos(Vector2(get_pos().x, new_y))
		
		# Ensure that scroll bar is visible
		anim.stop_all()
		set_opacity(1.0)
		return
	
	# If scroll_bar is not moving, and not currently being pressed, fade it
	if !anim.is_playing() and get_opacity() > 0.1 and !scroll_box.is_pressed:
		anim.play("fade")

func _on_parent_resized():
	scroll_area_length = get_parent().get_size().y
