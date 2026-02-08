# script: wall_angle

extends StaticBody2D

# Vectors defining the angle directions
var vec1 = Vector2(0.0, 1.0)
var vec2 = Vector2(1.0, 0.0)

func _ready():
	add_to_group(game.GROUP_WALL)
	add_to_group(game.GROUP_WALL_ANGLE)
	rotate_vectors()
	pass

func rotate_vectors():
	vec1 = vec1.rotated(get_rot())
	vec2 = vec2.rotated(get_rot())
	pass

func check_direction(player_movement_vec):
	# Check if the player movement vec is aligned with either of the angle directions.
	# Since they are pointing in the opposite direction, look for negative value
	if player_movement_vec.dot(vec1) < -0.1:
		return [1, vec2]
	if player_movement_vec.dot(vec2) < -0.1:
		return [2, vec1]
	return [0, player_movement_vec]
	pass
	