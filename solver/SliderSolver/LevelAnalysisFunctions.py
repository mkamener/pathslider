import networkx as nx
from itertools import islice

# Find the length of all simple paths
def n_simple_paths(G):
    max_paths = 50
    return len(list(islice(nx.shortest_simple_paths(G, 'player', 'goal'), max_paths)))

# Find the number of simple cycles
def n_simple_cycles(G):
    return len(list(nx.simple_cycles(G)))

# Find the number of simple cycles with length greater than 2
def n_simple_cycles_longer_than_m(G, m):
    n = 0
    max_cycles = 50
    for cycle in list(islice(nx.simple_cycles(G), max_cycles)):
        if len(cycle) > m:
            n += 1
    return n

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

def all_cycles_lead_to_goal(G):
    starting_nodes = []
    cycles = nx.simple_cycles(G)
    for cycle in cycles:
        for node in cycle:
            if node in starting_nodes:
                continue
            starting_nodes.append(node)
            if not nx.has_path(G, node, 'goal'):
                return False
    return True

def has_one_two_switch(G, path):
    for i in range(len(path)):
        # Exclude the last move from last node to goal
        if i >= len(path) - 3:
            break

        # Check if node i has a edge to node i + 2 but in the opposite phase
        if G.has_edge(path[i], (path[i + 2][0], not path[i + 2][1])):
            return True
    return False

def all_shortest_paths_have_one_two_switch(G):
    max_paths = 5
    paths = list(islice(nx.shortest_simple_paths(G, 'player', 'goal'), max_paths))
    min_len = len(paths[0])
    for path in paths:
        if len(path) > min_len:
            break
        if not has_one_two_switch(G, path):
            return False
    return True

def any_shortest_path_has_one_two_switch(G):
    max_paths = 5
    paths = list(islice(nx.shortest_simple_paths(G, 'player', 'goal'), max_paths))
    min_len = len(paths[0])
    for path in paths:
        if len(path) > min_len:
            break
        if has_one_two_switch(G, path):
            return True
    return False

def n_one_two_switch_exists_in_n_paths(G, n):
    paths = list(islice(nx.shortest_simple_paths(G, 'player', 'goal'), n))
    min_len = len(paths[0])
    n_one_two_switch = 0
    n_paths = 0
    for path in paths[1:]:
        if len(path) == min_len:
            continue
        n_paths += 1
        if has_one_two_switch(G, path):
            n_one_two_switch += 1
    return n_one_two_switch, n_paths
