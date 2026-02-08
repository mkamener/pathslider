extends TextureFrame

onready var shine_controller = utils.get_main_node().get_node("shine_controller")
var material

func _ready():
	# Make the material unique
	set_material(get_material().duplicate())
	material = get_material()

	# Set the size for the shader
	material.set_shader_param("x_px", get_size().x)
	material.set_shader_param("y_px", get_size().y)
	
	set_shader_process()
	connect("visibility_changed", self, "set_shader_process")
	pass

func _process(delta):
	update_shine_position()

func update_shine_position():
	var global_pos = shine_controller.shine_pos
	material.set_shader_param("shine_pos", global_pos - get_global_pos().x - get_global_pos().y)

func set_shader_process():
	if is_hidden():
		set_process(false)
		return
	set_process(true)
	