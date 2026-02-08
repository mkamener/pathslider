from PythonScripts.SliderSolver.CreateGraph_v3 import get_level_graph
from PythonScripts.SliderSolver.LevelAnalysisFunctions import *
from matplotlib import pyplot as plt
import networkx as nx

level = 'l_sak_01.tscn'
level_pack = 'level_pool'

G, key_moves_list, moves_through_goal, n_keys = get_level_graph(level_pack, level)

for key_move in key_moves_list:
    print(key_move)

if G.has_node('goal'):
    # Check if all cycles can go back to the goal
    if not all_cycles_lead_to_goal(G):
        print('BAD LEVEL! Not all cycles lead to goal')
    else:
        print('All cycles lead to goal')

    # Check for one two switch
    if all_shortest_paths_have_one_two_switch(G):
        print('All shortest paths have one two switch')
    elif any_shortest_path_has_one_two_switch(G):
        print('A shortest path has one two switch')

    # Check for more one two switch
    [n_one_two_switch, n_paths] = n_one_two_switch_exists_in_n_paths(G, 20)
    print('In', n_paths, 'path(s) after the shortest path, there are', n_one_two_switch, 'path(s) with a one two switch')

    # Check number of cycles greater than 2
    print('Number of cycles greater than two:', n_simple_cycles_longer_than_m(G, 2))

    # Print up to 25 simple paths
    for path in list(islice(nx.shortest_simple_paths(G, 'player', 'goal'), 25)):
        x = has_one_two_switch(G, path)
        one_two = ' '
        if not x:
            one_two = '*'
        path = [x[0] for x in path]
        print(one_two, len(path)-1, '\t', path)
else:
    # Plot graph
    options = {
        'node_color': 'red',
        'node_size': 500,
        'edge_color': 'black',
        'width': 2,
        'with_labels': True,
        # 'font_weight': 'bold',
        'font_size': 8,
        'font_color': 'black',
    }

    nx.draw_circular(G, **options)
    plt.show()
