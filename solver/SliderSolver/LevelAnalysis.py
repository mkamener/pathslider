from PythonScripts.SliderSolver.CreateGraph_v2 import get_level_graph
from matplotlib import pyplot as py
from PythonScripts.SliderSolver.LevelAnalysisFunctions import *
import networkx as nx

level_pack = 'Easy 1'
level_order_path = '../../Slider1/stages/' + level_pack + '/level_order.txt'

simple_paths = []
simple_cycles = []
average_degree = []
degree_2_nodes = []
degree_3_nodes = []
nodes = []
edges = []
moves = []

good_levels = 0
bad_levels = 0

with open(level_order_path) as infile:
    level_num = 1
    for line in infile:
        level = line.rstrip('\n')
        if level == "":
            continue

        G = get_level_graph("level_pool", level)

        nodes.append(len(G.nodes()))
        edges.append(len(G.edges()))
        simple_paths.append(n_simple_paths(G))
        simple_cycles.append(n_simple_cycles(G))
        average_degree.append(mean_degree(G))
        degree_2_nodes.append(n_k_degree_nodes(G, 2))
        degree_3_nodes.append(n_k_degree_nodes(G, 3))
        moves.append(shortest_path(G))

        if all_shortest_paths_have_one_two_switch(G):
            print('Level has one two switch in all shortest paths:', level, '\t', str(level_pack) + ' - ' + str(level_num))

        if all_cycles_lead_to_goal(G):
            good_levels += 1
        else:
            bad_levels += 1
            print(level)

        level_num += 1

print('Good:', good_levels)
print('Bad :', bad_levels)

# py.plot(moves, label='Moves')
# py.plot(nodes, label='Nodes')
# py.plot(edges, label='Edges')
py.plot(simple_paths, label='Paths')
py.plot(simple_cycles, label='Cycles')
py.plot(average_degree, label='Mean degree')
py.plot(degree_2_nodes, label='Degree 2')
py.plot(degree_3_nodes, label='Degree 3')
py.legend()
py.show()
