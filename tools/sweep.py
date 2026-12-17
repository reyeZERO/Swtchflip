import sys, os, numpy as np, trimesh, manifold3d as m3
# usage: sweep.py STL_DIR AXIS_Y AXIS_Z [MOCK_DIR]
#   MOCK_DIR (optional) holds ti_mock_housing.stl (moves with the lid) and ti_mock_shaft.stl (stays with the deck)
d=sys.argv[1]; mock=sys.argv[4] if len(sys.argv)>4 else None
def load(n):
    t=trimesh.load(f"{d}/{n}.stl"); 
    print(f"{n:13s} watertight={t.is_watertight} vol={t.volume/1000:7.2f} cm3 bbox={np.round(t.extents,1)}")
    return t
parts={n:load(n) for n in ["deck_top","deck_bottom","lid_back","lid_bezel","dpad","btn_cap","stick_cradle","ti_caps"]}
def M(t): return m3.Manifold(m3.Mesh(vert_properties=np.asarray(t.vertices,np.float32), tri_verts=np.asarray(t.faces,np.uint32)))
deck=M(parts["deck_top"])+M(parts["deck_bottom"])+M(parts["ti_caps"])
lid=M(parts["lid_back"])+M(parts["lid_bezel"])
print("deck_top ∩ ti_caps vol:", round((M(parts["deck_top"])^M(parts["ti_caps"])).volume(),3))
if mock:
    H=M(trimesh.load(f"{mock}/ti_mock_housing.stl")); S=M(trimesh.load(f"{mock}/ti_mock_shaft.stl"))
    print("TI housing ∩ lid (= tab press interference, ~4 mm3 per tab side):", round((H^lid).volume(),3), "| TI shaft ∩ deck (must be 0):", round((S^deck).volume(),3))
    print("TI housing ∩ TI shaft (0.3 gap, must be 0):", round((H^S).volume(),3))
    lid=lid+H; deck=deck+S
print("deck_top ∩ deck_bottom vol:", round((M(parts["deck_top"])^M(parts["deck_bottom"])).volume(),3))
print("lid_back ∩ lid_bezel vol:", round((M(parts["lid_back"])^M(parts["lid_bezel"])).volume(),3))
ay,az=float(sys.argv[2]),float(sys.argv[3])
for a in list(range(0,181,10))+[155,158,160,161,162,163,164,165]:
    th=np.radians(-a); c,s=np.cos(th),np.sin(th)
    T=[[1,0,0,0],[0,c,-s,ay-c*ay+s*az],[0,s,c,az-s*ay-c*az]]
    v=(deck^lid.transform(T)).volume()
    print(f"open {a:3d}°  interference {v:8.3f} mm3")
