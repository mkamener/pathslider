# Scales the position of each level element by a factor
import re

factor = 2

# fname = '../Slider1/stages/levels/level5.tscn'
for level_num in range(1, 14):
    fname = '../Slider1/stages/levels/level' + str(level_num) + '.tscn'
    lines = []
    with open(fname) as infile:
        for line in infile:
            if 'transform/pos' in line:
                nums = re.findall(r"\b\d+\b", line)
                str_original = '( ' + nums[0] + ', ' + nums[1] + ' )'
                str_final    = '( ' + str(int(int(nums[0]) * factor)) +\
                               ', ' + str(int(int(nums[1]) * factor)) + ' )'

                line = line.replace(str_original, str_final)
            lines.append(line)
        infile.close()
    with open(fname, 'w') as outfile:
        for line in lines:
            outfile.write(line)
        outfile.close()