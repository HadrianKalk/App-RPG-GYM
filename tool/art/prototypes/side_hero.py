"""Prototype: 50x62 side-3/4 hero, thick outline, 5-tone ramps, checker dithering.

AWAITING USER APPROVAL - not used by the app.
Usage: python3 side_hero.py out.png
"""
from PIL import Image, ImageDraw
import math, sys
W,H=50,62
K=(8,7,10)
def hx(*a): return [tuple(int(c[i:i+2],16) for i in (0,2,4)) for c in a]
# ramps go dark -> light, hue shifted (cold shadows, warm lights)
HAIR=hx("1c100f","38201a","5c3522","85522f","b07a45")
SKIN=hx('7a3f2c','b8693f','e09a62','f7c98f')
CAPE=hx('1f0a18','3f0f20','6b1826','962a2b','c04a34')
IRON=hx("14151d","272a38","414759","69738a","9aa7b6","d5dfe2")
CLOTH=hx('15131a','24212b','383440','524c57')
LEATH=hx('1f110c','3b2114','5f371d','8a5628','b87d3c')
GOLD=hx('5a3408','96600f','d79a26','f8d766')
STEEL=hx('20232f','3d4454','667084','98a5b3','cfdadd','ffffff')
img={}
def pip(pts,x,y):
    r=False;n=len(pts)
    for i in range(n):
        x1,y1=pts[i];x2,y2=pts[i-1]
        if (y1>y)!=(y2>y) and x<(x2-x1)*(y-y1)/(y2-y1)+x1: r=not r
    return r
def poly(pts): return {(x,y) for x in range(W) for y in range(H) if pip(pts,x+.5,y+.5)}
def ell(cx,cy,rx,ry): return {(x,y) for x in range(W) for y in range(H) if ((x+.5-cx)/rx)**2+((y+.5-cy)/ry)**2<=1}
def paint(mask,ramp,fn,dith=.5,outline=True):
    """fn(x,y)->0..1 light; ordered checker dithering between neighbouring tones."""
    if outline:
        for x,y in mask:
            for d in((1,0),(-1,0),(0,1),(0,-1)):
                q=(x+d[0],y+d[1])
                if q not in mask and 0<=q[0]<W and 0<=q[1]<H: img[q]=K
    n=len(ramp)
    for x,y in mask:
        v=max(0,min(.999,fn(x+.5,y+.5)))*n
        t=int(v);f=v-t
        if f>1-dith/2 and (x+y)%2==0: t+=1
        elif f<dith/2 and (x+y)%2==1: t-=1
        img[(x,y)]=ramp[max(0,min(n-1,t))]
def px(c,*ps):
    for p in ps: img[p]=c
def line(c,x0,y0,x1,y1):
    n=max(abs(x1-x0),abs(y1-y0),1)
    for i in range(n+1): img[(round(x0+(x1-x0)*i/n),round(y0+(y1-y0)*i/n))]=c
def folds(*ls):
    """Dark crease lines, only where they land on already painted pixels."""
    for c,*p in ls: line(c,*p)
# --- cape
cape=poly([(17,22),(25,22),(24,42),(21,51),(18,48),(16,54),(13,50),(11,56),(8,51),(5,55),(4,49),(1,49),(5,41),(8,32),(11,25)])
def capeL(x,y):
    t=(y-22)/32; u=(x-(17-14*t))/(6+6*t)
    return .6-.42*u+.26*math.sin(u*9+t*2.0)-.16*t
paint(cape,CAPE,capeL,.6)
folds((K,14,33,11,44),(K,11,44,10,51),(K,19,38,17,48))
# --- far leg: trousers, greave, sabaton
paint(poly([(25,38),(32,38),(33,48),(27,49)]),CLOTH,lambda x,y:(x-25)/9-.1)
paint(poly([(27,47),(33,47),(33,55),(27,55)]),IRON,lambda x,y:(x-26)/11-.05,.5)
paint(poly([(27,55),(34,55),(38,57),(38,59),(27,59)]),IRON,lambda x,y:.05+(x-27)/15-(y-55)/14,.5)
# --- near leg
paint(poly([(16,38),(25,38),(24,49),(16,49)]),CLOTH,lambda x,y:(x-14)/11,.6)
folds((CLOTH[0],18,45,22,43))
paint(poly([(16,48),(24,48),(23,55),(17,55)]),IRON,lambda x,y:.02+(x-15)/10,.5)
paint(poly([(15,55),(24,55),(29,57),(29,59),(15,59)]),IRON,lambda x,y:.12+(x-15)/18-(y-55)/12,.5)
paint(ell(20.5,47.5,4,2.7),IRON,lambda x,y:.6+(x-20)/10-(y-47)/6,.4)
px(IRON[5],(22,46)); px(GOLD[2],(20,48)); 
line(IRON[0],16,57,22,57); line(IRON[4],21,51,21,53)
# --- torso, V shape
paint(poly([(15,22),(31,22),(33,26),(31,31),(29,37),(18,37),(16,31),(14,26)]),IRON,lambda x,y:.1+(x-15)/25-(y-22)/50,.6)
folds((IRON[0],27,23,27,34),(IRON[4],28,24,28,27),(IRON[0],24,29,31,29))
px(IRON[5],(30,24),(31,25),(30,25))
# --- faulds (cloth strips)
paint(poly([(17,37),(30,37),(33,45),(30,43),(28,47),(25,43),(22,48),(19,44),(14,46)]),CAPE,lambda x,y:.2+(x-15)/28-(y-37)/26+.16*math.sin(x*1.3),.5)
folds((K,20,39,19,43),(K,25,39,25,42),(K,29,39,30,42))
# --- belt + buckle + pouch
paint(poly([(17,35),(30,35),(30,38),(17,38)]),LEATH,lambda x,y:.8-(y-35)/4+(x-17)/50,.3)
paint(poly([(25,34),(29,34),(29,39),(25,39)]),GOLD,lambda x,y:.98-(y-34)/6,.3)
px(LEATH[0],(26,36),(27,36),(26,35+2),(27,37))
paint(poly([(17,37),(22,37),(22,42),(17,42)]),LEATH,lambda x,y:.75-(y-37)/7+(x-17)/14,.5)
line(LEATH[0],17,39,21,39); px(GOLD[3],(20,39))
# --- sword
blade=poly([(37,27),(37,6),(40,1),(43,6),(43,27)])
paint(blade,STEEL,lambda x,y:.42 if x<40 else .74+(8-y)/70,.0)
for y in range(8,27):
    img[(39,y)]=STEEL[1]; img[(40,y)]=STEEL[2] if y>10 else STEEL[3]
    img[(42,y)]=STEEL[5] if 9<y<16 or y in(18,19) else STEEL[4]
    if (y+37)%2==0 and y>17: img[(37,y)]=STEEL[1]
px(STEEL[1],(38,22),(38,24),(38,26)); px(K,(43,14),(42,14)); px(STEEL[3],(42,13),(42,15)) # nick on the edge
paint(poly([(34,27),(46,27),(46,29),(34,29)]),GOLD,lambda x,y:.9-(y-27)/2.6,0)
px(GOLD[0],(34,28),(45,28)); 
paint(poly([(39,29),(42,29),(42,41),(39,41)]),LEATH,lambda x,y:.3 if int(y)%2 else .7,0)
paint(ell(40.5,41.5,2.2,2),GOLD,lambda x,y:.9-(y-40)/4,.3); px(CAPE[4],(40,41))
paint(poly([(39,26),(42,26),(42,30),(39,30)]),GOLD,lambda x,y:.9-(y-26)/6,0); px(CAPE[3],(40,28)); px(CAPE[4],(40,27))
# --- near arm
paint(poly([(16,26),(22,26),(25,31),(24,35),(20,35)]),CLOTH,lambda x,y:.95-(y-26)/11,.6)
paint(poly([(21,31),(26,30.5),(37,31.5),(37,36),(27,36),(21,35)]),IRON,lambda x,y:.95-(y-30.5)/6,.45)
line(K,34,32,34,35); line(IRON[1],29,31,29,35); px(IRON[5],(31,31),(32,31))
paint(ell(22.5,33,2.6,2.6),IRON,lambda x,y:.8-(y-31)/6+(x-22)/14,.4)
paint(poly([(37,31),(43,31),(44,33),(43,37),(38,37)]),IRON,lambda x,y:.9-(y-31)/8,.3)
line(K,40,33,43,33); line(K,40,35,42,35)
# --- pauldron: two lames, gold rim
def pl(x,y): return .58+(x-18)/16-(y-25)/9
paint(ell(18,28,5.4,3.4),IRON,lambda x,y:pl(x,y-1)-.1,.5)
paint(ell(18,25,6,4.4),IRON,pl,.5)
for x in range(12,24):
    y=max([q for q in range(22,31) if (x,q) in ell(18,25,6,4.4)] or [0])
    if y: img[(x,y)]=GOLD[3 if 18<x<22 else 2 if x>15 else 1]
px(IRON[5],(20,22),(21,22),(21,23))
# --- scarf
paint(poly([(15,19),(29,19),(30,22),(25,24.5),(15,22.5)]),CAPE,lambda x,y:.35+(x-15)/22-(y-19)/10,.5)
folds((CAPE[0],18,21,24,22))
# --- face (profile 3/4)
paint(poly([(21,8),(31,8),(31,13),(32,13),(33,15.6),(31,16),(31,19),(29,21),(24,21),(21,17)]),SKIN,lambda x,y:.42+(x-21)/16-(y-9)/60,.0)
px(SKIN[1],*[(x,y) for x in(21,22,23,24) for y in range(10,21) if (x,y) in img and (x<23 or y%2==x%2)])
line(K,28,13,28,15); line(HAIR[0],26,11,30,11); px(hx('f3efe2')[0],(27,14)); px(SKIN[2],(27,13),(27,15)); px(SKIN[3],(29,14),(30,14))
px(SKIN[1],(31,15),(30,16)); px(SKIN[0],(26,12),(27,12))
# beard: jaw shadow growing from the sideburn
beard=poly([(22,14),(25,14),(26,17),(29,17),(32,17),(32,20),(30,22.5),(27,23),(23,21)])
paint(beard,HAIR,lambda x,y:.3+(x-22)/18-(y-17)/22,.5,False)
for x,y in beard:
    for d in((1,0),(0,1),(-1,0)):
        q=(x+d[0],y+d[1])
        if q not in beard and (q[1]>20 or q[0]>30): img[q]=K
px(SKIN[0],(29,18),(30,18)); px(SKIN[3],(30,19))
px(SKIN[3],(24,13),(24,12)); px(SKIN[1],(23,13))  # ear
# --- hair as separate locks, back to front
def lock(pts,a,b,base=.5):
    """One tapered lock: light runs from its root b to its tip a."""
    (ax,ay),(bx,by)=a,b; L=(ax-bx)**2+(ay-by)**2
    def f(x,y):
        t=((x-bx)*(ax-bx)+(y-by)*(ay-by))/L
        s=((x-bx)*(ay-by)-(y-by)*(ax-bx))/L**.5
        return base-.34*t+s*-.09
    paint(poly(pts),HAIR,f,.5)
lock([(23,10),(24,17),(21,20),(19,18),(14,21),(16,15)],(15,20),(22,10),.34)
lock([(21,8),(19,17),(14,16.5),(8,17),(13,11)],(9,17),(21,9),.42)
lock([(22,4),(20,13),(13,12.5),(6,9.5),(14,6)],(7,10),(21,7),.54)
lock([(26,5),(21,11),(16,7),(12,1.5),(21,3)],(13,2),(24,7),.62)
lock([(29,6),(24,11),(20,5),(22,0.6),(27,3)],(22,1),(26,8),.72)
lock([(31,10),(27,10.5),(26,13),(24.5,11),(22.5,15),(21,11),(22,6),(28,2),(29,4.5),(34,5.5),(32,8)],(22,14),(29,5),.8)
# --- strand creases breaking up the fringe, plus lit tips
folds((HAIR[1],24,5,22,10),(HAIR[1],28,5,24,9),(HAIR[1],32,6,27,9),(HAIR[0],25,9,24,10))
line(HAIR[4],27,3,25,5); line(HAIR[4],30,5,28,6); px(HAIR[4],(23,7),(22,8))
folds((HAIR[0],10,10,17,9),(HAIR[3],12,8,16,7),(HAIR[0],15,4,18,6),(HAIR[2],12,14,17,12),(HAIR[1],16,16,20,13))
# --- cleanup
px(IRON[3],(23,47),(24,47)); px(IRON[4],(23,46)); px(K,(25,47),(33,29),(25,46))
line(IRON[1],17,31,19,31); line(CLOTH[2],17,32,18,34); line(CLOTH[3],19,31,20,31)
def render(s,bg=(110,108,108)):
    im=Image.new('RGB',(W,H),bg)
    for (x,y),c in img.items():
        if 0<=x<W and 0<=y<H: im.putpixel((x,y),c)
    return im.resize((W*s,H*s),0)
# Presentation sheet: big view + in-game sizes on the app's own background
bg=(15,15,18); im=Image.new('RGB',(1300,1060),(24,26,32))
im.paste(render(16,(74,76,84)),(30,34))
im.paste(render(8,bg),(870,34)); im.paste(render(4,bg),(870,560)); im.paste(render(2,bg),(1110,560))
im.save(sys.argv[1])
