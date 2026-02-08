# script: player

extends KinematicBody2D

onready var cntr_anim = get_node("cntr_anim")
onready var ray = get_node("ray")
onready var anim = cntr_anim.get_node("anim")

onready var state = FallState.new(self)

enum STATE{FALL, WAIT, MOVING, SQUASH, OUT_OF_BOUNDS, GOAL}

signal state_changed
signal player_move
signal player_fast_move
signal angle_collision

export var speed = 1200

# Size of one square
var unit_length = 64.0

var process_factor = 1

func _ready():
	set_fixed_process(true)
	set_process_input(true)
	
	add_to_group(game.GROUP_PLAYER)
	pass

# Delegate processing to current state
func _fixed_process(delta):
	state.process(delta*process_factor)
	pass

func _input(event):
	state.input(event)
	pass

func set_state(new_state, new_info=null):
	state.exit()
	
	if new_state == STATE.WAIT:
		state = WaitState.new(self)
	elif new_state == STATE.MOVING:
		state = MovingState.new(self, new_info)
	elif new_state == STATE.SQUASH:
		state = SquashState.new(self)
	elif new_state == STATE.FALL:
		state = FallState.new(self)
	elif new_state == STATE.OUT_OF_BOUNDS:
		state = OutOfBoundsState.new(self)
	elif new_state == STATE.GOAL:
		state = GoalState.new(self)
	
	emit_signal("state_changed", self)
	pass

func get_state():
	if state extends WaitState:
		return STATE.WAIT
	elif state extends MovingState:
		return STATE.MOVING
	elif state extends SquashState:
		return STATE.SQUASH
	elif state extends FallState:
		return STATE.FALL
	elif state extends OutOfBoundsState:
		return STATE.OUT_OF_BOUNDS
	elif state extends GoalState:
		return STATE.GOAL
	pass

func slow_process(seconds, slow_factor):
	# Create timer
	var t = Timer.new()
	t.set_wait_time(seconds)
	t.set_one_shot(true)
	self.add_child(t)
	
	# Stop process and start timer
	process_factor = slow_factor
	t.start()
	yield(t, "timeout")
	
	# Start process again once timer finished
	process_factor = 1
	t.queue_free()
	pass

# Player State base class -----------------------------------------------------

class PlayerState:
	var player
	
	func process(delta):
		pass
	
	func input(event):
		pass
	
	func exit():
		yield(player.get_tree(), "idle_frame")
		pass
	
	func check_dir(event):
		var dir = null
		if event.is_action_pressed("right"):
			dir = game.DIR.RIGHT
		elif event.is_action_pressed("up"):
			dir = game.DIR.UP
		elif event.is_action_pressed("down"):
			dir = game.DIR.DOWN
		elif event.is_action_pressed("left"):
			dir = game.DIR.LEFT
		return dir
		pass
	
	func vec_to_dir(vec):
		var dir = null
		# Dot products should be 1 when pointing in same directiton. Look for
		# > 0.1 to allow for float arithmetic
		if vec.dot(Vector2(1.0, 0.0)) > 0.1:
			dir = game.DIR.RIGHT
		elif vec.dot(Vector2(0.0, 1.0)) > 0.1:
			dir = game.DIR.DOWN
		elif vec.dot(Vector2(-1.0, 0.0)) > 0.1:
			dir = game.DIR.LEFT
		elif vec.dot(Vector2(0.0, -1.0)) > 0.1:
			dir = game.DIR.UP
		
		assert(dir != null)
		return dir
		
		pass

# Falling State class ---------------------------------------------------------

class FallState extends PlayerState:
	
	func _init(player):
		self.player = player
		var anim = player.cntr_anim.get_node("anim")
		
		anim.play("fall")
		anim.connect("finished", self, "_on_anim_finished", [], CONNECT_ONESHOT)
	
	func _on_anim_finished():
		player.set_state(player.STATE.WAIT, null)

# Wait State class ------------------------------------------------------------

class WaitState extends PlayerState:
	
	func _init(player):
		self.player = player
		pass
	
	func input(event):
		var dir = check_dir(event)
		
		# If there was an action pressed, rotate the raycast node in that direction
		# and change the state to move
		if dir != null:
			player.set_state(STATE.MOVING, dir)
			return
		pass

# Moving State class ----------------------------------------------------------

class MovingState extends PlayerState:
	const STRETCH_THRESH = 4
	
	var move_to
	var dir
	var coll
	var v_dir = Vector2(0,0)
	var stretch_sprite = false
	var angle_bounce = false
	
	var is_stationary = true
	
	func _init(player, dir):
		self.dir = dir
		self.player = player
		player.ray.set_dir(dir)
		player.cntr_anim.set_sprite_dir(dir)
		set_vector_dir()
		set_move_to()
		set_stretch_sprite()
		
		# When goal becomes active update move_to in case player was already
		# moving towards goal
		var goal_controller = utils.get_main_node().get_node("goal_controller")
		goal_controller.connect("all_keys_collected", self, "set_move_to")
		
		pass
	
	func process(delta):
		# Check if this is a move
		if is_stationary and (move_to - player.get_pos()).length_squared() >= utils.EPS:
			# Change the flag value and emit signal
			is_stationary = false
			player.emit_signal("player_move")
		
		var move_update = v_dir*player.speed*delta
		var new_pos = player.get_pos() + move_update

		# Check if destination has been reached
		if (move_to - new_pos).dot(v_dir) <= 0:
			# Next movement vector would not be going in correct direction, so stop
			player.set_pos(move_to)
			
			# Check if angle collision occurred
			if coll.is_in_group(game.GROUP_WALL_ANGLE):
				# If an angle bounce starts, return early
				if wall_angle_bounce_start(coll):
					return
			
			# Change state to finish movement
			if coll.is_in_group(game.GROUP_BOUNDARY):
				player.set_state(player.STATE.OUT_OF_BOUNDS)
			elif coll.is_in_group(game.GROUP_GOAL):
				player.set_state(player.GOAL)
			else:
				# Play sound effect
				if is_stationary:
					audio_manager.no_impact_squash()
				else:
					audio_manager.move_squash()
				player.set_state(player.STATE.SQUASH)
			return
		else:
			# Destination has not been reached, so move to next position
			player.set_pos(new_pos)
			if stretch_sprite:
				# Set the moving sprite
				player.cntr_anim.set_active_sprite("spr_stretch")
				# Change flag value so it is only calculated once
				stretch_sprite = false
		pass
	
	func set_move_to():
		player.ray.force_raycast_update()
		coll = player.ray.get_collider()
		assert(coll != null)
		
		var offset = Vector2(0,0)
		
		if coll.is_in_group(game.GROUP_WALL):
			# Offset is the amount that the player needs to stop earlier
			# before reaching the destination
			offset = -v_dir*player.unit_length
		move_to = coll.get_pos() + offset
		pass
	
	func set_vector_dir():
		v_dir = Vector2(0,0)
		
		if dir == game.DIR.LEFT:
			v_dir.x = -1
		elif dir == game.DIR.RIGHT:
			v_dir.x = 1
		elif dir == game.DIR.UP:
			v_dir.y = -1
		elif dir == game.DIR.DOWN:
			v_dir.y = 1
		pass
	
	func wall_angle_bounce_start(wall_angle):
		# Check if the player is colliding with the angled side
		var out_vars = wall_angle.check_direction(v_dir)
		var coll_type = out_vars[0]
		var out_vec = out_vars[1]
		
		# If only colliding with the flat side don't do anything else
		if coll_type == 0:
			# Return false to indicate no collision
			return false
		
		# -- Angle collision start --
		# Play angle bounce sound
		audio_manager.angle_squash()
		
		# If the player is next to the wall, the wall angle movement will be the first part
		if is_stationary:
			is_stationary =  false
			player.emit_signal("player_move")
		
		# Currently doing an angle collision, so stop process so that the player
		# does not continue with normal game logic	
		player.set_fixed_process(false)
		
		# Rotate spr_angle to match the rotation of wall_angle
		player.cntr_anim.get_node("spr_angle").set_rot(wall_angle.get_rot())
		
		# Set player position to the wall_angle so that the animation plays correctly
		player.cntr_anim.hide_active_sprite()
		player.set_pos(wall_angle.get_pos())
		
		# Play animation and connect finishing function
		player.anim.play("angle"+str(coll_type))
		player.anim.connect("finished", self, "wall_angle_bounce_finish", \
			[wall_angle, out_vec], CONNECT_ONESHOT)
		
		# An angle collision has occurred, so emit signal and return true
		player.emit_signal("angle_collision")
		return true
		pass
	
	func wall_angle_bounce_finish(wall_angle, out_vec):
		# Set new player position
		player.set_pos(wall_angle.get_pos() + player.unit_length*out_vec)
		
		# Set new direction and update move_to
		dir = vec_to_dir(out_vec)
		player.ray.set_dir(dir)
		player.cntr_anim.set_sprite_dir(dir)
		set_vector_dir()
		set_move_to()
		set_stretch_sprite()
		
		# Switch process back on
		player.set_fixed_process(true)
		pass
	
	func calc_move_length():
		return player.get_pos().distance_to(move_to)
	
	func set_stretch_sprite():
		stretch_sprite = false
		if calc_move_length() >= player.unit_length*STRETCH_THRESH:
			stretch_sprite = true
		pass


# Squash State class ----------------------------------------------------------

class SquashState extends PlayerState:
	var last_dir = null
	
	func _init(player):
		self.player = player
		var anim = player.cntr_anim.get_node("anim")
		
		anim.play("squash")
		anim.connect("finished", self, "_on_anim_finished", [], CONNECT_ONESHOT)
		pass
	
	func input(event):
		# Check for directional input and save for later
		var dir = check_dir(event)
		
		if dir != null and dir != player.cntr_anim.get_sprite_dir():
			last_dir = dir
		pass
	
	func _on_anim_finished():
		# No new movement input pressed, go back to waiting
		if last_dir == null:
			player.set_state(STATE.WAIT)
		else:
			player.emit_signal("player_fast_move")
			player.set_state(STATE.MOVING, last_dir)
		
		return

# Out Of Bounds State class ---------------------------------------------------

class OutOfBoundsState extends PlayerState:
	
	func _init(player):
		self.player = player
		
		stage_manager.change_stage(player.get_parent().curr_level_path)
		pass

# Goal State class ------------------------------------------------------------

class GoalState extends PlayerState:
	
	func _init(player):
		self.player = player
		var goal = utils.get_main_node().get_node("goal_controller").get_node("goal")
		var hud = utils.get_main_node().get_node("hud")
		var anim = player.cntr_anim.get_node("anim")
		var score = utils.get_main_node().get_node("hud").score.get_score()
		
		# Save level
		save_manager.save_level(player.get_parent().level_name, score, move_check())
		
		# End of level effects
		player.cntr_anim.set_active_sprite("spr_normal")
		goal.goal_reached(move_check())
		hud.fade_out_hud()
		goal.connect("level_complete", hud, "end_level", [move_check()])
		anim.play("fade_out")
		pass
	
	func move_check():
		var level = utils.get_main_node()
		var score = utils.get_main_node().get_node("hud").score.get_score()
		
		if score <= level.gold:
			return game.LVL.PERFECT
		elif score <= level.silver:
			return game.LVL.GREAT
		else:
			return game.LVL.COMPLETE
		pass