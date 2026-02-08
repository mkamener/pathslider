import os

# Path constants
level_pool_path = 'C:/Users/misch_000/Documents/Game Development/GodotGames/Slider1/stages/level_pool/'
stages = 'C:/Users/misch_000/Documents/Game Development/GodotGames/Slider1/stages'

all_levels = os.listdir(level_pool_path)
all_levels = [level for level in all_levels if not level.startswith('_')]

sorted_levels = []
for directory in next(os.walk(stages))[1]:
    if directory == 'Unsorted' or directory == 'archive':
        continue

    level_order = stages + '/' + directory + '/' + 'level_order.txt'
    if not os.path.exists(level_order):
        continue

    f = open(level_order)
    for line in f:
        line = line.rstrip('\n')
        if line == '' or line.startswith('_'):
            continue
        sorted_levels.append(line)
    f.close()

unsorted = [level for level in all_levels if level not in sorted_levels]
unsorted.sort()

# Build unsorted list
level_order = stages + '/Unsorted/level_order.txt'
f = open(level_order, 'w')
f.write('\n'.join(unsorted))
