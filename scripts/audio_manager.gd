# script: audio_manager

extends Node

onready var sample_player = get_node("sample_player")

var is_muted = true setget set_is_muted

var phase = false
var has_level_been_beaten = false

onready var goal_sound_dict = {game.LVL.PERFECT: "perfect", game.LVL.GREAT: "great", game.LVL.COMPLETE: "complete"}

signal is_muted_changed

func _ready():
	is_muted = save_manager.get_setting("is_muted")
	pass

func set_is_muted(val):
	is_muted = val
	emit_signal("is_muted_changed", is_muted)	
	
func start_new_level():
	has_level_been_beaten = false
	phase = false
	level_start()
	pass

func move_squash():
	if phase:
		play("menu_button1")
	else:
		play("menu_button2")
		
	# Phase state
	phase = !phase

	play("move_squash")

func no_impact_squash():
	play("no_impact_squash")

func angle_squash():
	play("angle_squash")

func key_collected():
	play("key_collected3")

func final_key_at_goal():
	if !has_level_been_beaten:
		var voice = play("key_collected3")
		if voice != null:
			sample_player.set_pitch_scale(voice,0.80)
		play("final_key_at_goal1")

func goal_reached(val):
	has_level_been_beaten = true
	play(goal_sound_dict[val])

func level_start():
	play("player_fall2")
	pass

func scene_change():
	pass

func play(clip):
	# Don't play if muted
	if is_muted:
		return
	
	# Otherwise continue to play sample and return voice variable
	return sample_player.play(clip)

func shift_semitone(voice, semitones):		
	# Shifting by 1.06^N to create piano semitones
	sample_player.set_pitch_scale(voice,pow(1.06,semitones))

func random_shift(voice):
	# Shifting by X/Y with x,y relatively small integers
	var x = randi()%3+4
	var y = randi()%3+2
	sample_player.set_pitch_scale(voice,float(x)/float(y))