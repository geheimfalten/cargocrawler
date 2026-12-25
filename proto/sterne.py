# Sternenhimmel ohne Planet und Sonne: beide stehen im Orbit-Prototyp als eigene Koerper davor (nach tools/make_sky.py)
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image
W,H=3072,1536; rng=np.random.default_rng(23)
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
out=np.clip(img,0,1)**(1/2.2); out+=rng.uniform(-.5,.5,out.shape)/255
Image.fromarray((np.clip(out,0,1)*255).astype('uint8')).save('proto/sterne.png',optimize=False,compress_level=4); print('sky ok')
