import sys, trimesh, numpy as np, re
from shapely.geometry import Polygon
d=sys.argv[1]
sh=trimesh.boolean.union([trimesh.load(f"{d}/deck_top.stl"),trimesh.load(f"{d}/deck_bottom.stl")],engine="manifold")
src=open(sys.argv[2]).read()
pts=eval("["+re.search(r"board_poly\s*=\s*\[(.*?)\];",src,re.S).group(1).replace("[","(").replace("]",")")+"]")
poly=Polygon(pts)
def chk(name,m):
    i=trimesh.boolean.intersection([sh,m],engine="manifold")
    v=i.volume if not i.is_empty else 0
    print(f"{name:28s} {v:8.2f} mm3", "" if v<0.01 else np.round(i.bounds,1).tolist())
box=lambda x,y,z,a,b,c: trimesh.creation.box([a,b,c],transform=trimesh.transformations.translation_matrix([x+a/2,y+b/2,z+c/2]))
chk("battery",box(7,18.8,1.8,75.5,76,6.6))
chk("io_module (shifted)",box(129,74,2.8,36,35,4.5))
chk("PCB slab Z9.4-10.4",trimesh.creation.extrude_polygon(poly,1.0).apply_translation([0,0,9.4]))
chk("Side-B Z4.4-9.4",trimesh.creation.extrude_polygon(poly.buffer(-0.01),5.0).apply_translation([0,0,4.4]))
