"""Write the scale-test grid: every combination of the supplied analysis settings.

Each grid point is one full workflow. Each point also names one setting to change
(rotating through the settings) and the grid point that change leads to, so the
selective rerun of every point can be compared with a fresh run of its neighbour.

    python3 scale/grid.py > scale/grid.json
"""
import itertools
import json

# The choices R/workflow.R (workflow_configure) accepts for the public data.
# A choice it refuses makes the grid run fail, so this list cannot drift unnoticed.
CHOICES = {
    "last_year": [2021, 2022],
    "min_hooks_a": [0, 1000000],
    "effort_creep_b": [0, 0.005, 0.01, 0.02],
    "growth_rate_2": [0.25, 0.3, 0.35],
    "mse_buffer": [0.6, 0.8, 1],
}
FIXED = {"mse": True}


def point_id(values):
    return "p" + "".join(str(CHOICES[name].index(value)) for name, value in values.items())


def main():
    names = list(CHOICES)
    points = []
    for index, combination in enumerate(itertools.product(*CHOICES.values())):
        values = dict(zip(names, combination))
        changed = names[index % len(names)]
        options = CHOICES[changed]
        neighbour = dict(values, **{changed: options[(options.index(values[changed]) + 1) % len(options)]})
        points.append({
            "id": point_id(values),
            "settings": dict(values, **FIXED),
            "change": {"setting": changed, "to": neighbour[changed]},
            "neighbour": point_id(neighbour),
        })
    print(json.dumps({"choices": CHOICES, "fixed": FIXED, "points": points}, indent=1))


if __name__ == "__main__":
    main()
