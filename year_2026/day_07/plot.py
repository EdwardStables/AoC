labels = []
x = []
y = []
with open("have_coords") as f:
    for line in f:
        label, coord = line.split()
        xs,ys = coord.split(",")
        labels.append(label)
        x.append(int(xs))
        y.append(int(ys))

import matplotlib.pyplot as plt

plt.scatter(x, y, data=labels)
plt.show()