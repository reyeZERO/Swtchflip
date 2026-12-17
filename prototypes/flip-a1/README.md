# Flip A1 experimental battery fit

This independent Python design uses a 204 × 110 mm body, a center origin and a separate carrier. Keep all parts together. The main OpenSCAD model has a 178 × 114 mm body, a corner origin and a floor-mounted battery. The two sets of parts are incompatible.

Read [battery assumptions](README.txt) and [the comparison](../../docs/FIT_REVIEW.md) before printing. Use a dummy cell. The board carrier is blank and the fan, port locations, flex routing and cartridge retention need physical dimensions. The two Gauge files represent sticks for checking closure.

From this folder with Python 3.12 and a virtual environment active, run

```sh
python -m pip install -r requirements.txt
python build.py
```

The generator overwrites the 24 files in STL and features.csv. Output meshes use closed assembly coordinates in mm. Print parts individually after orienting them in the slicer. See check.txt for the baseline results. Leave anchors.csv absent to reproduce this build. For a measured variant use headerless rows of X,Y,height above Z7,post diameter,pilot diameter in this model's frame. Confirm pilot depth and support under each post.

The face button and stick opening dimensions reference Neybao's joycon-l-r-v2. See the [project license](../../LICENSE).
