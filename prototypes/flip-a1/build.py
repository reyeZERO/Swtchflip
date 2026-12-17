"""Flip A1 • mm • execute from this directory. Parts exported in closed assembly coordinates."""
import manifold3d as m, trimesh as tr, numpy as np, csv, itertools, os
from pathlib import Path
M=m.Manifold
W,D,R=204,110,13
wall=2
fit=.2
gap=.3
pilot=3.2
pitch=7.69
ax=63
stop=160
hingeOD=8
parts={}
rows=[]
def mark(label,x,y,z,size): rows.append([label,x,y,z,size])
def box(x,y,z,w,d,h,r=0):
 c=m.CrossSection.square((w-2*r,d-2*r),True)
 if r:c=c.offset(r,m.JoinType.Round,2,48)
 return c.extrude(h).translate((x,y,z))
def cyl(x,y,z,d,h,d2=None):
 return M.cylinder(h,d/2,(d2 or d)/2,64).translate((x,y,z))
def barrel(x,l,d):
 return cyl(0,0,0,d,l).rotate((0,90,0)).translate((x,ax,32))
def frame(z,h,t):
 return box(0,0,z,W,D,h,R)-box(0,0,z-1,W-2*t,D-2*t,h+2,R-t)
def cross(x,y,z,h,g):
 return box(x,y,z,21+2*g,7+2*g,h,1)+box(x,y,z,7+2*g,21+2*g,h,1)
def part(name,a):parts[name]=a
base=box(0,0,0,W,D,22,R)-box(0,0,wall,W-2*wall,D-2*wall,22,R-wall)
top=frame(22,8,2)+box(0,0,28,W,D,2,R)+frame(30,2,4)
inner=box(0,0,32,W,D,2,R)-box(0,0,31,160,92,4,2)
outer=box(0,0,34,W,D,9,R)-box(0,0,33,W-4,D-4,8,R-2)
for s in [-1,1]:
 for y in [-44,0,44]:
  x=95*s
  mark('Deck M2',x,y,0,'OD 7.6 / through 2.4 / counterbore 4.6 x 2')
  base=(base+cyl(x,y,1,7.6,21))-cyl(x,y,-1,2.4,24)-cyl(x,y,-1,4.6,3)
  top=(top+cyl(x,y,22,7.6,7))-cyl(x,y,21, pilot,5.6)
  x=92*s
  mark('Lid M2',x,y,41,'OD 7.6 / through 2.4')
  inner=(inner+cyl(x,y,33,7.6,8))-cyl(x,y,36.4,pilot,6)
  outer-=cyl(x,y,40,2.4,4)
 for y in [-48,48]:
  x=61*s
  mark('Carrier M2',x,y,5,'OD 7.6')
  base=(base+cyl(x,y,1,7.6,4))-cyl(x,y,.6,pilot,5)
 x=92*s
 mark('Magnetic catch',x,-30,32,'5.4 x 2.15 each')
 top=(top+cyl(x,-30,26,9,6))-cyl(x,-30,29.85,5.4,3)
 inner=(inner+cyl(x,-30,32,9,4))-cyl(x,-30,31,5.4,3.15)
 # hinge sockets
 for body,a,b in [('fixed',66,82),('moving',47.6,65.6)]:
  x=a if s==1 else -b
  l=b-a
  mark(body+' hinge start',x,ax,32,f'length {l:.1f} / OD 13 / bore {hingeOD+.4}')
  k=barrel(x,l,13)
  bore=barrel(x-1,l+2,hingeOD+.4)
  if body=='fixed':
   top=(top+k+box(x+l/2,57.5,23,l,13,6)+box(x+l/2,54,25,l,4,5))-bore
  else:
   outer=(outer+k+box(x+l/2,58,35,l,14,6))-bore
 # controls
 x=75*s
 y=-15*s
 mark('Stick',x,y,20,'15.5 throat / 31 mouth')
 top=(top+cyl(x,y,20,21,2)+cyl(x,y,22,21,7,35))-cyl(x,y,19,15.5,4)-cyl(x,y,22,18,8,31)
 y=-y
 if s<0:
  mark('D-pad',x,y,28,'21 x 7 cross')
  top-=cross(x,y,27,5,gap)
  part('Dpad',cross(x,y,27.8,3.4,0)+cross(x,y,26.2,1.6,1.4)+cyl(x,y,25,3,1.3))
 else:
  for name,dx,dy in [('A',1,0),('B',0,-1),('X',0,1),('Y',-1,0)]:
   u,v=x+dx*pitch,y+dy*pitch
   mark(name,u,v,28,'7.86 bore')
   top-=cyl(u,v,27,7.86,5)
   part(name,cyl(u,v,26.2,1.6+7.86,1.6)+cyl(u,v,27.8,7.86-2*gap,3.4))
 for name,v in [(('Plus' if s>0 else 'Minus'),33),(('Home' if s>0 else 'Capture'),-33)]:
  u=53*s
  mark(name,u,v,28,'6.6 bore')
  top-=cyl(u,v,27,6.6,5)
  part(name,cyl(u,v,26.2,8.4,1.6)+cyl(u,v,27.8,6,3.4))
 for prefix,z in [('Z',5),('',14)]:
  name=prefix+('R' if s>0 else 'L')
  mark(name,85*s,54,z,'19 x 7 rear')
  base-=box(85*s,54,z,19,8,7)
  part(name,box(85*s,50.1,z-.7,21,1.8,8.4,.6)+box(85*s,54.3,z+.3,18.4,6.8,6.4,1.6))
 # speaker slots
 for j in range(-2,3):base-=box(82*s+3.6*j,-38,-1,1.8,12,4,.85)
# service ports at wall midplanes
ports=[('USB-C',0,-54,8,15,8),('microSD',43,-54,7,19,6),('Game',-45,54,7,31,10),('Audio',-68,54,7,10,10),('Power',65,54,9,8,6),('Vol',49,54,9,18,6),('Outlet',18,54,6,36,12)]
for n,x,y,z,w,h in ports:
 mark(n,x,y,z,f'{w} x {h} wall')
 base-=box(x,y,z,w,6,h)
for i in range(-5,6):base-=box(19+4*i,22,-1,2.2,32,4,1)
# removable drill blank
carrier=box(0,0,5,132,104,2,6)-box(19,22,4,47,36,4,3)
for s in [-1,1]:
 for t in [-1,1]:carrier-=cyl(s*61,t*48,4,2.4,4)
# User-supplied HAC-003 envelope. Set dimensions from measured uncompressed pack.
bx,by=-46.5,0
pw,pd,ph=74.5,70.8,6.0
side=1.0
w,d=pw+2*side,pd+2*side
carrier+=box(-9,0,5,158,86,2,5)
carrier-=box(19,22,4,47,36,4,3)
for t in [-1,1]:
 carrier+=box(bx,by+t*(d/2+1),6,w+4,2,6,.95)
 for u in [-1,1]:
  carrier+=box(bx+t*(w/2+1),by+u*(d/2-13),6,2,26,6,.95)
mark('Battery fence',bx,by,7,f'inside {w} x {d} / 5 high')
# bottom datum at carrier upper face. optional measured x,y,spacer height,OD,thread pilot
if Path('anchors.csv').exists():
 for x,y,h,d,b in np.loadtxt('anchors.csv',delimiter=',',ndmin=2):
  carrier=(carrier+cyl(x,y,6,d,h+1))-cyl(x,y,4,b,h+4)
  mark('Measured anchor',x,y,7,f'h={h} OD={d} bore={b}')
# exhaust sleeve, rest on carrier, foam transition to fin pack
duct=box(18,46.5,7,40,12.6,11,1.6)-box(18,46.5,8.6,36,16,7.8)
part('Outlet_duct',duct)
# Spacers under optional custom button PCBs. Adhesive mount to inner deck.
for s in [-1,1]:
 x=s*75
 for j in [-1,1]:
  y=s*15+j*15
  top+=box(x,y,23,23,3.2,6,1.5)
  mark('Button PCB land',x,y,23,'23 x 3.2')
# optional stand-in stick gauges for closure evaluation only
for s in [-1,1]:
 x,y=s*75,-s*15
 part('Gauge_'+str(s),cyl(x,y,18,6,10)+cyl(x,y,28,17,3,16))
part('Carrier',carrier)
# cable loop, split sleeve, opening into both shells
top-=box(0,54,22,38,10,12)
inner-=box(0,51,31,38,12,5)
outer-=box(0,54,33,38,6,7)
tube=(barrel(-22,44,15)-barrel(-23,46,11))-box(0,55,26,38,14,12)
# lower feet attach to rear wall outside flex path
for s in [-1,1]:tube+=box(20.5*s,57,23,3,10,4)
top+=tube^box(0,61,20,50,24,12)
part('Loop_cover',tube^box(0,61,32,50,24,10))
# stock film adhesive under feet of independent channel and bridge
channel=box(-25,0,20,36,12,1.6,2)
for s in [-1,1]:channel+=box(-25,5*s,21,36,2,2.4,.95)
part('Flex_trough',channel)
part('Flex_retainer',box(-25,0,23.4,12,12,1.6,1))
part('Deck_bottom',base)
part('Deck_top',top)
part('Lid_inner',inner)
part('Lid_outer',outer)
# 0.3 adhesive trial. Reserve 9 mm total above the support face.
for label,sample in [('HAC-003',box(bx,by,7.3,pw,pd,ph)),('clear space',box(bx,by,7,w,d,9))]:
 for name,solid in parts.items():
  assert (sample^solid).volume()<1e-5,(label,name)
 print('PASS',label,'against all printed parts')
assert abs((carrier^box(bx,by,5,pw,pd,2)).volume()-pw*pd*2)<.001
print('PASS: nominal pack footprint fully supported')
for n,a in parts.items():
 b=a.to_mesh()
 mesh=tr.Trimesh(b.vert_properties[:,:3],b.tri_verts)
 mesh.export('STL/'+n+'.stl')
 check=tr.load('STL/'+n+'.stl')
 assert check.is_volume and len(a.decompose())==1,n
 print(n,len(a.decompose()),check.is_volume,round(a.volume()/1000,2))
for (n,a),(k,b) in itertools.combinations(parts.items(),2):
 v=(a^b).volume()
 assert v<=.00001,(n,k,v)
for t in range(0,stop+1,5):
 for k in ['Lid_inner','Lid_outer']:
  b=parts[k].translate((0,-ax,-32)).rotate((-t,0,0)).translate((0,ax,32))
  for n in ['Deck_top','Loop_cover','Deck_bottom']:
   v=(parts[n]^b).volume()
   assert v<=.00001,(t,k,n,v)
with open('features.csv','w') as f:csv.writer(f,lineterminator=chr(10)).writerows([['feature','x','y','z','mm']]+rows)
print('PASS: single solid and volume checks, all closed pairs and sampled lid sweep')
