extends Node

var playing_same_level = false
var perfect_progression = false

var previous_save = null

func _ready():
	stage_manager.connect("current_level_changed", self, "_on_current_level_changed")
	save_manager.connect("level_saved", self, "_on_level_saved")
	pass

func _on_current_level_changed():
	perfect_progression = false
	
	# Check if the same level is being played
	if stage_manager.get_curr_level() == stage_manager.get_prev_level():
		playing_same_level = true
	else:
		previous_save = null

func _on_level_saved(current_save):
	if previous_save == null:
		previous_save = current_save
		return
	
	if previous_save.state == game.LVL.GREAT and current_save.state == game.LVL.PERFECT:
		perfect_progression = true
	previous_save = current_save

# Determine whether to show the rate/contact popup to user. This will be shown if the user has played at
# least a certain number of levels, and has just perfected a level that they previously got great in
# the last turn.
func show_popup_rate_contact():
	if save_manager.get_completed_levels() < 27:
		return false
	
	if !perfect_progression:
		return false
	
	if save_manager.get_setting("rate_contact_popup_shown"):
		return false
	
	return true

# Determine whether to show the hi-score popup to user. This will be shown when the user is replaying a level that they
# have beaten for the first time.
func show_popup_hi_score():
	if save_manager.get_setting("hi_score_popup_shown"):
		return false
	
	if save_manager.get_completed_levels() < 3:
		return false	

	if save_manager.get_completion_state(utils.get_main_node().level_name) == game.LVL.UNBEATEN:
		return false
	
	return true
