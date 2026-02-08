# script: game

extends Node

# enum types
enum DIR{RIGHT, LEFT, UP, DOWN}
enum LVL{PERFECT, GREAT, COMPLETE, UNBEATEN}

const GROUP_WALL = "wall"
const GROUP_PLAYER = "player"
const GROUP_BOUNDARY = "boundary"
const GROUP_GOAL = "goal"
const GROUP_WALL_ANGLE = "wall_angle"
const GROUP_KEY = "key"

const MAX_SCORE = 99

const VERSION = "1.1.2"
const USER = "user://"
const VERSION_FILE = "version"

func _ready():
	check_for_version_change()
#	OS.set_time_scale(0.2)
	pass

func check_for_version_change():
	var version_file = File.new()
	var previous_version = "??"
	if version_file.file_exists(USER + VERSION_FILE):
		version_file.open(USER + VERSION_FILE, File.READ)
		previous_version = version_file.get_line()
		version_file.close()
	
	if previous_version != VERSION:
		version_file.open(USER + VERSION_FILE, File.WRITE)
		version_file.store_line(VERSION)
		print("Updated PathSlider to v" + VERSION + " from v" + previous_version)
		version_file.close()
	else:
		print("PathSlider v" + VERSION)
	