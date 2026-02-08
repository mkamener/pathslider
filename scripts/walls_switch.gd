# script: walls_switch

extends Node2D

onready var player = utils.get_main_node().get_node("player")
var player_stationary = true

func _ready():
	player.connect("state_changed", self, "_on_player_state_changed")
	player.connect("player_move", self, "_on_player_move")
	pass

func change_state():
	for child in get_children():
		child.change_state()
	pass

func _on_player_state_changed(player):
	# Only change wall state if player just moved
	if player_stationary:
		return
	
	if player.get_state() == player.STATE.SQUASH:
		change_state()
		# Reset flag
		player_stationary = true
	pass

func _on_player_move():
	player_stationary = false
	pass
	