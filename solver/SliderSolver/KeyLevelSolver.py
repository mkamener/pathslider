import networkx as nx
from matplotlib import pyplot as plt
from PythonScripts.SliderSolver.CreateGraph_v3 import get_level_graph

def move_to_next_key(G, key_moves_list, moves_through_goal, keys_remaining=[], current_pos='player', \
                     current_path=[]):

    # Final move
    if len(keys_remaining) == 0 and nx.has_path(G, source=current_pos, target='goal'):
        path = nx.shortest_path(G, source=current_pos, target='goal')
        current_path = current_path + path
        if current_path not in paths:
            paths.append(current_path)
        return

    # Pick up next key
    for key in keys_remaining:

        # Now are looking for k_x

        # Build lists of moves we are interested in, and edges we cannot cross
        remove_edges = []
        next_moves = []
        for key_move in key_moves_list:
            # This move contains the key we are after
            if (key_move[1]+key_move[2]).count(key):
                next_moves.append(key_move)
                continue

            # This move does not contain the move we are after.
            # If it has uncollected keys, remove edge from graph
            k_remain = [(key_move[1]+key_move[2]).count(k) for k in keys_remaining]
            if sum(k_remain) != 0:
                remove_edges.append(key_move[0])

        for move in next_moves:

            # Remove all other next moves except for this one
            G_star = G.copy()
            remove_all_other_key_moves = remove_edges.copy() + [x[0] for x in next_moves if x not in move]
            G_star.remove_edges_from(remove_all_other_key_moves)

            target = move[0][0]

            # If path is not possible, continue
            if not nx.has_path(G_star, source=current_pos, target=target):
                continue

            # Move to start of key move
            path = nx.shortest_path(G_star, source=current_pos, target=target)
            new_path = current_path + path

            # Start next movement from end of this key move
            new_pos = move[0][1]

            # Remove keys that have been collected before the goal
            new_keys_remaining = keys_remaining.copy()
            for collected_key in move[1]:
                if collected_key in new_keys_remaining:
                    new_keys_remaining.remove(collected_key)

            # If all the keys have been collected before the goal, and this is a move through goal, it is not a valid
            # move
            if len(new_keys_remaining) == 0 and move[0] in moves_through_goal:
                continue

            # Remove keys that have been collected after the goal
            for collected_key in move[2]:
                if collected_key in new_keys_remaining:
                    new_keys_remaining.remove(collected_key)

            move_to_next_key(G, key_moves_list, moves_through_goal, new_keys_remaining, new_pos, new_path)


level = 'l_sk_11.tscn'
level_pack = 'level_pool'


G, key_moves_list, moves_through_goal, n_keys = get_level_graph(level_pack, level)

# for key_move in key_moves_list:
#     print(key_move)
#
# for through_goal in moves_through_goal:
#     print(through_goal)

paths = []
keys_remaining = [key for key in range(n_keys)]

move_to_next_key(G, key_moves_list, moves_through_goal, keys_remaining)

def sortKey(item):
    return len(item)

sorted_paths = sorted(paths, key=sortKey)

for path in sorted_paths:
    print(len(path) - 1, path)
