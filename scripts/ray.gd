# script: ray

extends RayCast2D

const LENGTH = 4000

func _ready():
	add_exception(get_parent())
	set_enabled(true)
	pass

func set_dir(dir):
	if dir == game.DIR.LEFT:
		set_cast_to(Vector2(-LENGTH,0))
	elif dir == game.DIR.RIGHT:
		set_cast_to(Vector2(LENGTH,0))
	elif dir == game.DIR.UP:
		set_cast_to(Vector2(0,-LENGTH))
	elif dir == game.DIR.DOWN:
		set_cast_to(Vector2(0,LENGTH))
	
	# Ensure that the information is up to date
	force_raycast_update()
	pass

func set_dir_vec(v_dir):
	set_cast_to(v_dir*LENGTH)
	
	# Ensure that the information is up to date
	force_raycast_update()
	pass