# Himmel mit Sternen, Nebel, Gasriese mit Ring und Sonne als Panorama
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image
W,H=3072,1536; rng=np.random.default_rng(11)
u=(np.arange(W)+.5)/W*2*np.pi; v=(np.arange(H)+.5)/H*np.pi
U,V=np.meshgrid(u,v); D=np.stack([np.sin(U)*np.sin(V),np.cos(V),-np.cos(U)*np.sin(V)],-1).astype('f4')
vol=rng.normal(size=(32,32,32)).astype('f4')
def noise(s,o): return map_coordinates(vol,[(D[...,k]*s+o[k])%32 for k in range(3)],order=1,mode='grid-wrap')
def fbm(s,o,n=6): return sum(noise(s*2**k,o+k*5.3)/2**k for k in range(n))/1.6
o=np.array([3.,9.,17.]); warp=fbm(1.5,o+4,3)[...,None]*.35
D0=D; D=D+warp; a=fbm(2.2,o); b=fbm(3.1,o+11); D=D0
band=np.exp(-((D@np.array([.35,.88,-.3]))/.42)**2)
neb=np.clip(a*.6+.25,0,1)**2*band; dust=np.clip(b*.7+.1,0,1)*band
img=np.zeros((H,W,3),'f4')+np.array([.0035,.0045,.008])
img+=neb[...,None]*np.array([.10,.055,.045])*1.0+(np.clip(a*b,0,1)*band)[...,None]*np.array([.02,.075,.09])
img*=(1-.75*np.clip(dust,0,1))[...,None]
st=np.zeros((H,W,3),'f4')
for n,lo,hi,sg in((26000,.05,.45,0),(2600,.5,1.6,.55),(170,5,16,.95)):
    z=rng.uniform(-1,1,n); y=np.clip((np.arccos(z)/np.pi*H).astype(int),0,H-1); x=rng.integers(0,W,n)
    t=rng.uniform(0,1,n)[:,None]; c=(1-t)*np.array([1,.8,.62])+t*np.array([.68,.82,1.]); l=np.zeros((H,W,3),'f4')
    np.add.at(l,(y,x),c*rng.uniform(lo,hi,n)[:,None]); st+=gaussian_filter(l,(sg,sg,0)) if sg else l
img+=st
sun=np.array([-.80,.36,.42]); sun/=np.linalg.norm(sun)
# Gasriese
c=np.array([-.72,-.18,-.62]); c/=np.linalg.norm(c); R=.30; cd=D@c; r=np.sqrt(np.clip(1-cd**2,0,1)); m=(cd>0)&(r<R)
e1=np.cross([0.25,1,0.1],c); e1/=np.linalg.norm(e1); e2=np.cross(c,e1)
px=(D@e1)/R; py=(D@e2)/R; pz=np.sqrt(np.clip(1-px**2-py**2,0,1)); N=px[...,None]*e1+py[...,None]*e2-pz[...,None]*c
lat=py*1.0+.06*fbm(5,o+20,4); bands=.5+.5*np.sin(lat*21+1.4*np.sin(lat*7)); turb=fbm(9,o+30,4)*.12
col=(np.array([.55,.40,.29])*(bands+turb)[...,None]+np.array([.30,.33,.36])*(1-bands-turb)[...,None])
lam=np.clip(N@sun+.06,0,1)**.8; edge=np.clip(pz*3,0,1)
pl=col*lam[...,None]*1.0+np.array([.25,.42,.6])*((1-pz)**4*np.clip(N@sun+.25,0,1))[...,None]*.7
aa=np.clip((R-r)/(.0022),0,1)*(cd>0); img=img*(1-aa[...,None])+pl*aa[...,None]
# Ring
rx=px; ry=py/.23; rr=np.hypot(rx,ry); ring=((rr>1.32)&(rr<2.25)&(cd>0)); den=np.clip(.5+.5*np.sin(rr*34)*np.sin(rr*13+1)+.2*np.sin(rr*90),0,1)*np.clip((rr-1.32)*9,0,1)*np.clip((2.25-rr)*7,0,1)
front=(py<0)|(r>R); al=(ring&front)*den*.62; img=img*(1-al[...,None])+np.array([.46,.40,.33])*al[...,None]*.8
s=D@sun; img+=np.clip((s-.99985)/.00005,0,1)[...,None]*np.array([1,.95,.88])*3+np.exp((s-1)*900)[...,None]*np.array([1,.82,.6])*.55+np.exp((s-1)*60)[...,None]*np.array([.5,.33,.2])*.09
out=np.clip(img,0,1)**(1/2.2); out+=rng.uniform(-.5,.5,out.shape)/255
Image.fromarray((np.clip(out,0,1)*255).astype('uint8')).save('assets/sky.png',optimize=False,compress_level=4); print('sky ok')
