# Reads the level file and creates a representation that is easier to process
import re
import networkx as nx

def get_level_graph(level_pack, level):
    fname = '../../Slider1/stages/' + level_pack + '/' + level
    unit_length = 64

    parse_dict = {
        r'name="player"': 'player',
        r'name="goal"':   'goal',
        r'name="wall\d+': 'wall',
        r'name="wall_angle\d*" parent="walls"': 'angle',
        r'name="g1_wall\d*" parent="walls_switch/group1"': 'blue_wall',
        r'name="g2_wall\d*" parent="walls_switch/group2"': 'green_wall',
        r'name="g_wall_angle\d*" parent="walls_switch/group1"': 'blue_angle',
        r'name="g_wall_angle\d*" parent="walls_switch/group2"': 'green_angle',
        r'name="key': 'key',
    }
    angles = ['angle', 'blue_angle', 'green_angle']

    level = {}
    game_object_list = []
    angle_dict = {}

    n_keys = 0
    key_dict = {}

    game_object = ''
    search_for = 'game_object'

    # Extact all game objects into a list
    with open(fname) as infile:
        for line in infile:
            if search_for == 'game_object':
                # Check if line contains any of the parse keys
                for key in parse_dict.keys():
                    if bool(re.search(key, line)):
                        game_object = parse_dict[key]
                        search_for = 'pos'

            elif search_for == 'pos':
                # Look for the transform/pos values
                if 'transform/pos' in line:
                    nums = re.findall(r"[-+]?\b\d+\b", line)

                    game_object_list.append(
                        (game_object, (int(int(nums[0]) / unit_length), int(int(nums[1]) / unit_length))))

                    if game_object == 'key':
                        key_dict[(int(int(nums[0]) / unit_length), int(int(nums[1]) / unit_length))] = n_keys
                        n_keys += 1

                    if game_object in angles:
                        search_for = 'angle'
                    else:
                        search_for = 'game_object'

            elif search_for == 'angle':
                # If there is no rotation line, then use default
                if not bool(re.search('transform/rot', line)):
                    if game_object == 'angle':
                        rot = 'NE'
                    else:
                        rot = 'SE'
                # Find the direction from rotation
                else:
                    rot_dict = {0: 'SE', 90: 'NE', 180: 'NW', 270: 'SW'}
                    x = int(round(float(re.findall(r'[-+]?\d*\.\d+|\d+', line)[0]))) % 360
                    rot = rot_dict[x]
                angle_dict[game_object_list[-1][1]] = rot
                search_for = 'game_object'

        infile.close()



    # Shift by the min x and y values
    min_x = game_object_list[0][1][0]
    min_y = game_object_list[0][1][1]
    max_x = game_object_list[0][1][0]
    max_y = game_object_list[0][1][1]

    for obj in game_object_list:
        min_x = min(min_x, obj[1][0])
        min_y = min(min_y, obj[1][1])
        max_x = max(max_x, obj[1][0])
        max_y = max(max_y, obj[1][1])

    # Place all game objects into level dict
    for obj in game_object_list:
        # Record player location to start recursion
        if obj[0] == 'player':
            level['player'] = (obj[1][0] - min_x, obj[1][1] - min_y)
        if obj[0] == 'goal':
            level['goal'] = (obj[1][0] - min_x, obj[1][1] - min_y)
        # Save the location as the key, with the value being the object type
        level[(obj[1][0] - min_x, obj[1][1] - min_y)] = obj[0]
    level['max'] = (max_x - min_x, max_y - min_y)

    # Adjust position of angle dict
    tmp_dict = {}
    for key in angle_dict.keys():
        new_key = (key[0] - min_x, key[1] - min_y)
        tmp_dict[new_key] = angle_dict[key]
    angle_dict = tmp_dict.copy()

    # Adjust position of key dict
    tmp_dict = {}
    for key in key_dict.keys():
        new_key = (key[0] - min_x, key[1] - min_y)
        tmp_dict[new_key] = key_dict[key]
    key_dict = tmp_dict.copy()

    # Make a level map for when the blue blocks are active, and when the green ones are
    level_blue_active = level.copy()  # Blue
    level_blue_inactive = level.copy()  # Green

    # Rename the blue and green objects to what they are when active
    is_phase = False
    for obj in game_object_list:
        if obj[0] == 'blue_wall':
            level_blue_active[(obj[1][0] - min_x, obj[1][1] - min_y)] = 'wall'
            is_phase = True
        if obj[0] == 'blue_angle':
            level_blue_active[(obj[1][0] - min_x, obj[1][1] - min_y)] = 'angle'
            is_phase = True
        if obj[0] == 'green_wall':
            level_blue_inactive[(obj[1][0] - min_x, obj[1][1] - min_y)] = 'wall'
            is_phase = True
        if obj[0] == 'green_angle':
            level_blue_inactive[(obj[1][0] - min_x, obj[1][1] - min_y)] = 'angle'
            is_phase = True

    move_list = []
    moves_through_goal = []
    key_move_list = []

    def pos_i(dir, pos, i):
        if dir == 'up' or dir == 'down':
            return (pos[0], i)
        if dir == 'left' or dir == 'right':
            return (i, pos[1])
        return

    def is_new_move(pos1, pos2, keys, goal_passed):
        # The first position or the second position could both be where the player started from
        if pos1 == (level['player'], True):
            pos1 = 'player'
        if pos2 == (level['player'], True):
            pos2 = 'player'
        # Only the second position could be where the goal is
        if pos2[0] == level['goal']:
            pos2 = 'goal'

        # If move is through goal, add it to moves through goal list
        if goal_passed:
            move_through_goal = (pos1, pos2)
            if move_through_goal not in moves_through_goal:
                moves_through_goal.append(move_through_goal)

        # If move collects keys, add it to key move list
        if keys[0]:
            key_move = ((pos1, pos2), keys[1], keys[2])
            if key_move not in key_move_list:
                key_move_list.append(key_move)

        if (pos1, pos2) in move_list:
            return False
        else:
            move_list.append((pos1, pos2))
            return True

    def angle_check(d, pos):
        compare = {
            'up': {'SE': True, 'NE': False, 'NW': False, 'SW': True},
            'down': {'SE': False, 'NE': True, 'NW': True, 'SW': False},
            'left': {'SE': True, 'NE': True, 'NW': False, 'SW': False},
            'right': {'SE': False, 'NE': False, 'NW': True, 'SW': True},
        }
        if pos not in angle_dict:
            print("Position doesn't have angle block")
            return
        # Return true of player hits angle side
        return compare[d][angle_dict[pos]]

    def angle_dir(d, pos):
        compare = {
            'up': {'SE': 'right', 'NE': False, 'NW': False, 'SW': 'left'},
            'down': {'SE': False, 'NE': 'right', 'NW': 'left', 'SW': False},
            'left': {'SE': 'down', 'NE': 'up', 'NW': False, 'SW': False},
            'right': {'SE': False, 'NE': False, 'NW': 'up', 'SW': 'down'},
        }
        if pos not in angle_dict:
            print("Position doesn't have angle block")
            return
        # Return true of player hits angle side
        return compare[d][angle_dict[pos]]

    def move(d, pos, pos1, lvl, phase, is_phase, keys='Empty', goal_passed=False):
        xy_map = {'up': 1, 'down': 1, 'left': 0, 'right': 0}
        sign_map = {'up': -1, 'down': 1, 'left': -1, 'right': 1}
        max_r_map = {'up': -1, 'down': level['max'][1]+1, 'left': -1, 'right': level['max'][0]+1}

        xy = xy_map[d]
        s = sign_map[d]
        max_r = max_r_map[d]
        p1 = phase
        p2 = phase

        has_keys = []
        keys_before_goal = []
        keys_after_goal = []
        if keys != 'Empty':
            has_keys = keys[0]
            keys_before_goal = keys[1]
            keys_after_goal = keys[2]

        if is_phase:
            p2 = not p1

        for i in range(pos[xy] + s, max_r, s):
            # Add key to array if it is collected
            if pos_i(d, pos, i) in lvl.keys() and lvl[pos_i(d, pos, i)] == 'key':
                has_keys = True
                if goal_passed:
                    # Goal has been passed
                    keys_after_goal.append(key_dict[pos_i(d, pos, i)])
                else:
                    # Goal has not been passed
                    keys_before_goal.append(key_dict[pos_i(d, pos, i)])
            keys = (has_keys, keys_before_goal, keys_after_goal)

            # Check for goal
            if pos_i(d, pos, i) in lvl.keys() and lvl[pos_i(d, pos, i)] == 'goal' and \
                    is_new_move((pos1, p1), (pos_i(d, pos, i), p2), keys, goal_passed):
                if n_keys == 0:
                    break
                else:
                    goal_passed = True

            # Stop if next to wall
            if pos_i(d, pos, i) in lvl.keys() and lvl[pos_i(d, pos, i)] == 'wall':
                break
            # Stop if next to wall side of angle
            if pos_i(d, pos, i) in lvl.keys() and lvl[pos_i(d, pos, i)] == 'angle' \
                    and not angle_check(d, pos_i(d, pos, i)):
                break
            # Continue looking for moves if angle is met
            if pos_i(d, pos, i) in lvl.keys() and lvl[pos_i(d, pos, i)] == 'angle' \
                    and angle_check(d, pos_i(d, pos, i)):
                move(angle_dir(d, pos_i(d, pos, i)), pos_i(d, pos, i), pos1, lvl, phase, is_phase, keys, goal_passed)
                break
            # Check for wall with free space in between
            if pos_i(d, pos, i+s) in lvl.keys() and lvl[pos_i(d, pos, i+s)] == 'wall' and \
                    is_new_move((pos1, p1), (pos_i(d, pos, i), p2), keys, goal_passed):
                recursive_search(pos_i(d, pos, i), p2, is_phase)
                break
            # Check for wall side of angle with free space in between
            if pos_i(d, pos, i+s) in lvl.keys() and lvl[pos_i(d, pos, i+s)] == 'angle' \
                    and not angle_check(d, pos_i(d, pos, i+s)) and \
                    is_new_move((pos1, p1), (pos_i(d, pos, i), p2), keys, goal_passed):
                recursive_search(pos_i(d, pos, i), p2, is_phase)
                break

    # Recursively search through the level to find all paths
    def recursive_search(pos, is_blue_active, is_phase):

        lvl = level
        if is_phase and is_blue_active:
            lvl = level_blue_active
        if is_phase and not is_blue_active:
            lvl = level_blue_inactive

        # Print message
        if pos in lvl.keys() and lvl[pos] == 'goal':
            return

        # Look in all directions
        move('up', pos, pos, lvl, is_blue_active, is_phase)
        move('down', pos, pos, lvl, is_blue_active, is_phase)
        move('left', pos, pos, lvl, is_blue_active, is_phase)
        move('right', pos, pos, lvl, is_blue_active, is_phase)

    # Search for all possible moves recursively starting from the player
    recursive_search(level['player'], True, is_phase)

    # Create graph from edges
    G = nx.DiGraph()
    G.add_edges_from(move_list)

    return G, key_move_list, moves_through_goal, n_keys
