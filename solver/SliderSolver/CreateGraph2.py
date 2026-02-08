# Reads the level file and creates a representation that is easier to process
import re
import networkx as nx
import matplotlib.pyplot as plt

# Find the length of all simple paths
def n_simple_paths(G):
    return len(list(nx.shortest_simple_paths(G, 'player', 'goal')))

# Find the number of simple cycles
def n_simple_cycles(G):
    return len(list(nx.simple_cycles(G)))

# Find the number of nodes with out-degree greater than k
def n_k_degree_nodes(G, k):
    count = 0
    for node in G.nodes():
        if G.out_degree(node) >= k:
            count += 1
    return count

# Calculate the average out-degree of the graph
def mean_degree(G):
    degree_sum = 0
    for node in G.nodes():
        degree_sum += G.out_degree(node)
    # Exclude the goal as it always has degree 0
    return degree_sum/(len(G.nodes())-1)

# Find the shortest path length
def shortest_path(G):
    return nx.shortest_path_length(G, 'player', 'goal')

def get_level_graph(level):
    fname = '../../Slider1/stages/' + level
    unit_length = 64

    parse_dict = {
        'name="player"':    'player',
        'name="goal"':      'goal',
        'parent="walls"':   'wall',
        'parent="walls_switch/group1"': 'blue_wall',
        'parent="walls_switch/group2"': 'green_wall',
    }

    level = {}
    game_object_list = []

    game_object = ''
    search_for_game_object = True

    # Extact all game objects into a list
    with open(fname) as infile:
        for line in infile:
            if search_for_game_object:
                # Check if line contains any of the parse keys
                for key in parse_dict.keys():
                    if key in line:
                        game_object = parse_dict[key]
                        search_for_game_object = False
            else:
                # Look for the transform/pos values
                if 'transform/pos' in line:
                    nums = re.findall(r"\b\d+\b", line)
                    game_object_list.append((game_object, (int(int(nums[0])/unit_length), int(int(nums[1])/unit_length))))
                    search_for_game_object = True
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
        # Skip moving blocks for now
        if obj[0] == 'blue_wall' or obj[0] == 'green_wall':
            continue

        # Record player location to start recursion
        if obj[0] == 'player':
            level['player'] = (obj[1][0] - min_x, obj[1][1] - min_y)
        if obj[0] == 'goal':
            level['goal'] = (obj[1][0] - min_x, obj[1][1] - min_y)
        # Save the location as the key, with the value being the object type
        level[(obj[1][0] - min_x, obj[1][1] - min_y)] = obj[0]
    level['max'] = (max_x - min_x, max_y - min_y)

    # Make a level map for when the blue blocks are active, and when the green ones are
    level_0 = level.copy()  # Blue
    level_1 = level.copy()  # Green

    for obj in game_object_list:
        if obj[0] == 'blue_wall':
            level_0[(obj[1][0] - min_x, obj[1][1] - min_y)] = 'wall'
        if obj[0] == 'green_wall':
            level_1[(obj[1][0] - min_x, obj[1][1] - min_y)] = 'wall'

    move_list = []

    #
    def is_new_move(pos1, pos2):
        # The first position or the second position could both be where the player started from
        if pos1 == (level['player'], 1):
            pos1 = 'player'
        if pos2 == (level['player'], 1):
            pos2 = 'player'
        # Only the second position could be where the goal is
        if pos2[0] == level['goal']:
            pos2 = 'goal'

        if move_list.count((pos1, pos2)) > 0:
            return False
        else:
            move_list.append((pos1, pos2))
            return True

    # Recursively search through the level to find all paths
    def recursive_search(pos, n_moves, phase):

        if phase:
            lvl = level_0
        else:
            lvl = level_1

        # Print message
        if pos in lvl.keys() and lvl[pos] == 'goal':
            return

        # Search left
        for x in range(pos[0]-1, -1, -1):
            # Stop if next to wall
            if (x, pos[1]) in lvl.keys() and lvl[(x, pos[1])] == 'wall':
                break
            # Check for goal
            elif (x, pos[1]) in lvl.keys() and lvl[(x, pos[1])] == 'goal' and \
                    is_new_move((pos, phase), ((x, pos[1]), not phase)):
                recursive_search((x, pos[1]), n_moves + 1, not phase)
                break
            # Check for wall with free space in between
            if (x-1, pos[1]) in lvl.keys() and lvl[(x-1, pos[1])] == 'wall' and \
                    is_new_move((pos, phase), ((x, pos[1]), not phase)):
                recursive_search((x, pos[1]), n_moves+1, not phase)
                break

        # Search up
        for y in range(pos[1] - 1, -1, -1):
            # Stop if next to wall
            if (pos[0], y) in lvl.keys() and lvl[(pos[0], y)] == 'wall':
                break
            # Check for goal
            if (pos[0], y) in lvl.keys() and lvl[(pos[0], y)] == 'goal' and \
                    is_new_move((pos, phase), ((pos[0], y), not phase)):
                recursive_search((pos[0], y), n_moves + 1, not phase)
                break
            # Check for wall with free space in between
            if (pos[0], y - 1) in lvl.keys() and lvl[(pos[0], y - 1)] == 'wall' and \
                    is_new_move((pos, phase), ((pos[0], y), not phase)):
                recursive_search((pos[0], y), n_moves + 1, not phase)
                break

        # Search right
        for x in range(pos[0] + 1, lvl['max'][0]+1, +1):
            # Stop if next to wall
            if (x, pos[1]) in lvl.keys() and lvl[(x, pos[1])] == 'wall':
                break
            # Check for goal
            if (x, pos[1]) in lvl.keys() and lvl[(x, pos[1])] == 'goal' and \
                    is_new_move((pos, phase), ((x, pos[1]), not phase)):
                recursive_search((x, pos[1]), n_moves + 1, not phase)
                break
            # Check for wall with free space in between
            if (x + 1, pos[1]) in lvl.keys() and lvl[(x + 1, pos[1])] == 'wall' and \
                    is_new_move((pos, phase), ((x, pos[1]), not phase)):
                recursive_search((x, pos[1]), n_moves + 1, not phase)
                break

        # Search down
        for y in range(pos[1] + 1, lvl['max'][1]+1, +1):
            # Stop if next to wall
            if (pos[0], y) in lvl.keys() and lvl[(pos[0], y)] == 'wall':
                break
            # Check for goal
            if (pos[0], y) in lvl.keys() and lvl[(pos[0], y)] == 'goal' and \
                    is_new_move((pos, phase), ((pos[0], y), not phase)):
                recursive_search((pos[0], y), n_moves + 1, not phase)
                break
            # Check for wall with free space in between
            if (pos[0], y + 1) in lvl.keys() and lvl[(pos[0], y + 1)] == 'wall' and \
                    is_new_move((pos, phase), ((pos[0], y), not phase)):
                recursive_search((pos[0], y), n_moves + 1, not phase)
                break

    # Search for all possible moves recursively starting from the player
    recursive_search(level['player'], 0, True)

    # Create graph from edges
    G = nx.DiGraph()
    G.add_edges_from(move_list)

    # # Plot graph
    # options = {
    #     'node_color': 'red',
    #     'node_size': 500,
    #     'edge_color': 'black',
    #     'width': 2,
    #     'with_labels': True,
    #     # 'font_weight': 'bold',
    #     'font_size': 8,
    #     'font_color': 'black',
    # }
    #
    # nx.draw_circular(G, **options)
    # plt.show()
    #
    # print('Shortest path:', shortest_path(G))
    # print('Simple paths: ', n_simple_paths(G))
    # print('Simple cycles:', n_simple_cycles(G))
    # print('Mean degree:  ', mean_degree(G))

    return G

get_level_graph('relaxed/l_sbg_02.tscn')
