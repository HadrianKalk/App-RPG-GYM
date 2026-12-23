"""Prototype: 50x62 side-3/4 hero, thick outline, 5-tone ramps, checker dithering.

v3: trio (warrior, witch, ghoul) in the approved relaxed pose B. AWAITING USER APPROVAL - not used by the app.
Usage: python3 trio.py out.png
"""
from PIL import Image, ImageDraw
import math, sys
W,H=54,64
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

TROU=hx('17182a','2a2e46','424a66','616b86','8791a4')
BEARD=hx('41180f','6b2a16','964321','c0672f')
SHIRT=hx('2a2a38','4a4a58','74706f','a59c8c','d2c6ac')
def limb(pts,ws):
    """Organic tapered limb through joints; returns mask and per-pixel (across -1..1, along 0..1)."""
    out={};n=len(pts)-1
    for x in range(W):
        for y in range(H):
            best=None
            for i in range(n):
                (ax,ay),(bx,by)=pts[i],pts[i+1]; dx,dy=bx-ax,by-ay; L=dx*dx+dy*dy
                t=max(0,min(1,((x+.5-ax)*dx+(y+.5-ay)*dy)/L)); r=(ws[i]+(ws[i+1]-ws[i])*t)/2
                ox,oy=x+.5-ax-t*dx,y+.5-ay-t*dy; d=math.hypot(ox,oy)/r
                if d<=1 and (best is None or d<best[0]): best=(d,ox/r,oy/r,(i+t)/n)
            if best: out[(x,y)]=best[1:]
    return out
def plimb(pts,ws,ramp,dith=.5,b=.5,fold=0):
    """Paint a limb as a rounded volume lit from the upper right."""
    m=limb(pts,ws)
    paint(set(m),ramp,lambda x,y:b+.3*m[(int(x),int(y))][0]-.24*m[(int(x),int(y))][1]+fold*math.sin(m[(int(x),int(y))][2]*17+m[(int(x),int(y))][0]*2),dith)
def lock(pts,a,b,base=.5):
    (ax,ay),(bx,by)=a,b; L=(ax-bx)**2+(ay-by)**2
    def f(x,y):
        t=((x-bx)*(ax-bx)+(y-by)*(ay-by))/L; s=((x-bx)*(ay-by)-(y-by)*(ax-bx))/L**.5
        return base-.34*t-.08*s
    paint(poly(pts),HAIR,f,.5)
def boot(dx,dy,b):
    """Soft leather boot: slouched shaft with a cuff and a rounded toe."""
    paint(poly([(p+dx,q+dy) for p,q in[(0,5),(6,5),(8,6),(11,7.5),(11.5,10),(0,10)]]),LEATH,lambda x,y:b+(x-dx)/22-(y-dy-5)/14,.5)
    for x in range(12):
        if (x+dx,9+dy) in img and img[(x+dx,9+dy)]!=K: img[(x+dx,9+dy)]=LEATH[0]
def greatsword(px0,py0,dx,dy,length):
    """Sword along a unit direction from the pommel."""
    nx,ny=-dy,dx
    P=lambda a,b:(px0+dx*a+nx*b,py0+dy*a+ny*b)
    side=lambda x,y:(x-px0)*nx+(y-py0)*ny
    al=lambda x,y:(x-px0)*dx+(y-py0)*dy
    g=9
    paint(poly([P(g,-3),P(length-5,-3),P(length,0),P(length-5,3),P(g,3)]),STEEL,
        lambda x,y:(.8 if side(x,y)*(1 if nx+ -ny>0 else -1)>.6 else .2 if abs(side(x,y))<=.6 and al(x,y)<length-7 else .45)+(.1 if 14<al(x,y)<18 else 0),0)
    paint(poly([P(1,-1.4),P(g,-1.4),P(g,1.4),P(1,1.4)]),LEATH,lambda x,y:.35 if int(al(x,y))%2 else .75,0)
    paint(poly([P(g-1,-6),P(g+1.2,-6),P(g+1.2,6),P(g-1,6)]),GOLD,lambda x,y:.75-(y-P(g,0)[1])/9,.3)
    c=P(0,0); paint(ell(c[0],c[1],1.8,1.8),GOLD,lambda x,y:.8-(y-c[1])/4,.3)
def cape(sway):
    m=poly([(15,23),(24,23),(22,40),(20,49),(17,53),(14,51),(11,55),(8,52),(4,54),(3.5,50),(5,44),(8,37),(9.5,30),(12,25)])
    def L(x,y):
        t=(y-23)/30; u=(x-(13.5-9*t+1.5*math.sin(t*5)))/(7+6*t)
        return .56-.4*u+.24*math.sin(u*8+t*3)-.12*t
    paint(m,CAPE,L,.6)
    line(K,13,37,10,47); line(K,10,47,10,51); line(K,17,41,15,49)
def head(ox,oy):
    """Head drawn at origin and offset, chin slightly down, calm look."""
    global img; keep=img; img={}
    paint(poly([(21,8),(31,8),(31.4,12.5),(33,15.6),(31.4,16.4),(31,19),(29,21),(24,21),(21,18)]),SKIN,lambda x,y:.44+(x-21)/16-(y-9)/60,0)
    for x in(21,22,23,24):
        for y in range(9,21):
            if (x,y) in img and (x<23 or (x+y)%2==0): img[(x,y)]=SKIN[1]
    # relaxed eye: heavy lid, pupil below it, brow lifted
    line(HAIR[0],26,11,30,11); line(SKIN[1],26,13,29,13); line(K,28,14,28,15); px(hx('f3efe2')[0],(27,14)); px(SKIN[1],(27,16),(28,16))
    px(SKIN[1],(31,16),(30,16)); 
    beard=poly([(23.5,15),(25,15),(26.5,18),(29,17),(32,17),(32,20),(30.5,24),(27.5,24),(24,21)])
    paint(beard,BEARD,lambda x,y:.55+(x-24)/18-(y-17)/12,.5,False)
    for x,y in beard:
        for d in((1,0),(0,1)):
            q=(x+d[0],y+d[1])
            if q not in beard and (q[1]>20 or q[0]>30): img[q]=K
    # small smirk
    line(BEARD[0],28,19,30,19); px(BEARD[3],(29,18),(30,18),(31,18)); line(BEARD[0],27,21,28,23)
    # loose, medium-length hair falling with gravity
    lock([(20,9),(24,12),(23,18),(21,21),(19.5,25),(17,22.5),(13.5,25),(14.5,21),(11.5,21.5),(14.5,15)],(14,25),(20,10),.38)
    lock([(21,5),(23,11),(20,17),(16.5,18.5),(14.5,20.5),(8.5,20),(12.5,17),(13.5,11)],(9,20),(20,6),.52)
    lock([(23,4),(22,10),(18,13),(14,15.5),(7.5,14),(12,12),(9,8.5),(14,8),(18,3.5)],(8,13),(22,4),.6)
    lock([(26,5),(21,10),(16,8.5),(13,4),(17.5,4.5),(18.5,0.8),(24,2.5)],(14,3),(25,6),.68)
    lock([(23,3),(27.5,0.6),(28,3),(33,4),(32,6),(35,9.5),(32.5,9.5),(32.5,12.5),(30,10),(28.5,12),(27,10),(25.5,12),(24.5,17),(22.5,18.5),(21,12),(20.5,7)],(23,18),(28,4),.8)
    line(HAIR[1],25,4,23,8); line(HAIR[1],23,8,23,14); line(HAIR[1],28,4,26,8); line(HAIR[2],31,5,29,9); line(HAIR[4],26,3,24,6); line(HAIR[4],30,4,28,7)
    line(HAIR[1],20,5,17,7); line(HAIR[1],19,11,13,13); line(HAIR[3],17,9,13,10); line(HAIR[1],19,15,14,19); line(HAIR[2],18,14,15,16); line(HAIR[0],19,18,18,22)
    h=img; img=keep
    for (x,y),c in h.items(): img[(x+ox,y+oy)]=c
def hero(pose):
    global img; img={}
    if pose=='B': greatsword(7,11.5,.454,.891,34)
    cape(0)
    # far leg: bent, resting forward
    plimb([(26,38),(32,46.5),(30.5,55)],[8.5,6.4,5],TROU,b=.36,fold=.06)
    plimb([(30.8,53.5),(30.5,58)],[6.6,5.6],LEATH,b=.38); boot(28,51,.3)
    # near leg: carries the weight
    plimb([(20.5,37),(20.8,46),(18,55)],[10,7.6,5.8],TROU,b=.6,fold=.1)
    line(TROU[0],18,46,22,45)
    plimb([(18.6,53.5),(18,58)],[7.6,6.2],LEATH,b=.5); boot(15,51,.45)
    line(LEATH[4],16,53,21,53)
    if pose=='B':  # far hand hidden behind the hip
        pass
    # torso: shirt under an open leather vest, shoulders dropped back
    t=poly([(15,24),(20,22),(27,22),(30.5,24.5),(32,28),(31,32),(29,36),(28.5,39),(17.5,39),(17,34),(14.5,29)])
    paint(t,LEATH,lambda x,y:.08+(x-15)/27-(y-23)/50,.6)
    paint(poly([(24,22.5),(29.5,24),(31,28),(29,34),(27,35),(27,28)]),SHIRT,lambda x,y:.62+(x-27)/14-(y-23)/26,.5,False)
    line(LEATH[0],23,23,26,29); line(LEATH[0],26,29,26,35); line(SHIRT[1],28,27,29,30); line(SHIRT[0],28,33,29,32)
    px(SKIN[2],(27,24),(28,24),(28,25)); px(SKIN[1],(27,25))
    # tunic hem, soft folds
    paint(poly([(17,38),(28.5,38),(31,42),(28,43),(25,42.5),(21,44.5),(18,43),(14.5,44.5),(15.5,41)]),CAPE,lambda x,y:.5+(x-15)/34-(y-38)/16+.17*math.sin(x*.95-y*.25),.5)
    line(CAPE[0],21,41,21,43); line(CAPE[0],25,40,25,41)
    # slung belt, tilted with the hip
    b=limb([(17,37),(23,39),(29,37.6)],[2.6,2.6,2.6]); paint(set(b),LEATH,lambda x,y:.75-(b[(int(x),int(y))][1])*.3,.3)
    paint(poly([(24,36.5),(28,36.5),(28,40.5),(24,40.5)]),GOLD,lambda x,y:.95-(y-37)/5,.3); px(K,(25,38),(26,38))
    paint(poly([(16,39),(20.5,40),(20.5,43.5),(16,43)]),LEATH,lambda x,y:.9-(y-39)/7,.5); line(LEATH[0],16,41,19,41); px(GOLD[3],(18,42))
    if pose=='A':
        greatsword(39,30,0,1,29.5)
        plimb([(18.5,27),(21,35)],[8.6,7],SHIRT,b=.55,fold=.1)
        plimb([(21.3,35),(28,33.8),(32,32)],[7,6,5.6],SHIRT,b=.62,fold=.12)
        plimb([(31,32.5),(35.5,30.3)],[5,4.4],LEATH,b=.55)
        paint(poly([(34.5,28.5),(38,27.2),(41.5,28),(42,31),(40.5,32),(36.5,32),(35,33)]),SKIN,lambda x,y:.98-(y-27)/7,.3)
        px(SKIN[0],(38,30),(38,31),(40,30),(40,31))
    else:
        plimb([(18,27),(16.2,34.5),(19,39)],[8.6,7,6],SHIRT,b=.6,fold=.11)
        plimb([(18.4,38),(20.3,41.5)],[5.4,4.6],LEATH,b=.55)
        paint(poly([(18.5,42),(22.5,41),(24,43.5),(23,47),(20,46.5)]),SKIN,lambda x,y:.98-(y-41)/8+(x-21)/12,.3); px(SKIN[0],(22,45),(21,45),(22,44))
        # strap that carries the sword
        s=limb([(20,23),(28,34)],[2.2,2.2]); s={q:v for q,v in s.items() if q in t}; paint(set(s),LEATH,lambda x,y:.5,0)
    # one dented pauldron, sitting low on the shoulder
    m=ell(17.5,26,5.4,4); paint(m,IRON,lambda x,y:.6+(x-17.5)/15-(y-26)/8,.5)
    for x in range(12,23):
        ys=[q for q in range(20,32) if (x,q) in m]
        if ys: img[(x,max(ys))]=GOLD[2 if x>15 else 1]
    px(IRON[5],(19,23),(20,24)); px(IRON[1],(16,26),(17,27))
    # loose scarf with a hanging end
    paint(poly([(14.5,21),(20,20),(29,20.5),(30,23),(25,25.5),(18,24.5),(14.5,23.5)]),CAPE,lambda x,y:.5+(x-15)/30-(y-20)/11+.1*math.sin(x),.5)
    head(1,1)
def render(s,bg):
    im=Image.new('RGB',(W,H),bg)
    for (x,y),c in img.items():
        if 0<=x<W and 0<=y<H: im.putpixel((x,y),c)
    return im.resize((W*s,H*s),0)

ROBE=hx('0d1a26','142f3d','1d4a55','2f6f70','58a08e')
SILVER=hx('3a3d58','666c8c','9aa3ba','d3dae2')
GHOUL=hx('1c2420','33443a','55694f','82936a','b3ba8b')
RUST=hx('24181a','4a2c26','7a4630','8f8078','b9b2a6')
BONE=hx('6d5a44','a8946c','e2d6ac')
def witch():
    """Relaxed witch: wide hat, silver hair, robe, leaning on a crooked staff."""
    global img; img={}
    # boots peeking under the hem
    boot(28,51,.3); boot(17,51,.5)
    # robe: narrow shoulders flowing to a wide trailing hem
    r=poly([(16,27),(28,26),(31,30),(30,38),(32,46),(35,55),(35,58),(29,57),(25,59),(19,58),(13,60),(8,58),(11,49),(15,40),(16,34)])
    paint(r,ROBE,lambda x,y:.42+(x-20+(y-38)*.12)/26-(y-26)/90+.17*math.sin((x-20)/(1.1+(y-26)*.045)),.6)
    for f in((16,44,13,57),(21,43,21,56),(26,42,28,55)): line(ROBE[0],*f)
    for x in range(W):   # gold hem follows the cloth
        ys=[y for y in range(44,H) if (x,y) in r]
        if ys: img[(x,max(ys))]=GOLD[1+(x%3>0)+(x>24 and x%4==0)]
    line(GOLD[2],29,29,28,37); line(GOLD[2],29,40,33,56); line(GOLD[1],28,40,32,56)
    # sash, hanging tail and spell book
    b=limb([(16,37.5),(23,39.5),(30,38)],[3,3,3]); paint(set(b),CAPE,lambda x,y:.75-b[(int(x),int(y))][1]*.3+(x-23)/40,.4)
    paint(poly([(26,40),(29,40),(30,48),(28,50),(26,47)]),CAPE,lambda x,y:.75-(y-40)/18,.5)
    paint(poly([(16,41),(22,42),(22,49),(16,48)]),LEATH,lambda x,y:.8-(y-41)/12,.4); line(BONE[2],22,43,22,48); px(GOLD[3],(19,45),(18,45),(19,44),(19,46),(20,45))
    # staff: crooked wood holding an ember crystal
    plimb([(41,60),(40,44),(41,30),(40,19)],[3,3,3.2,3.4],LEATH,b=.5)
    plimb([(40,20),(36.5,15),(37.5,9.5)],[3.4,3,2],LEATH,b=.45); plimb([(40.5,20),(45,15.5),(44,9)],[3.4,3,2],LEATH,b=.65)
    paint(poly([(41,6),(43.5,11),(41,17),(38.5,11)]),CAPE[2:]+GOLD[2:],lambda x,y:.55+(x-41)/6-(y-11)/14,.4); px((255,246,214),(41,9),(41,10))
    line(LEATH[0],40,46,41,50); px(LEATH[4],(41,34),(40,40))
    # hair down the back, behind the arm
    lock([(18,16),(25,17),(24,25),(22,33),(19,39),(16,41),(17,36),(13,38),(14,31),(12,32),(15,24)],(16,40),(22,17),.62)
    for q,c in list(img.items()):
        if c in HAIR: img[q]=SILVER[min(3,HAIR.index(c)-(HAIR.index(c)>3))]
    line(SILVER[0],20,22,17,34); line(SILVER[3],22,20,20,30); line(SILVER[1],16,27,15,35); line(SILVER[0],22,26,20,35)
    # near arm: wide sleeve sliding down the wrist
    paint(poly([(17,28),(22,27.5),(25,31),(29,33),(35,32.5),(35.5,38),(32,43),(28,42),(22,39),(18,34)]),ROBE,lambda x,y:.98-(y-28)/17+(x-24)/60+.08*math.sin(x*.9+y*.5),.6)
    line(GOLD[2],34,33,35,37); line(GOLD[1],34,38,32,42); line(ROBE[1],21,33,28,37); line(ROBE[1],26,35,30,40)
    paint(poly([(36,32),(39,31),(43,31.5),(43,36),(39,37),(36,36)]),SKIN,lambda x,y:.98-(y-31)/8,.3); line(SKIN[0],40,33,42,33); line(SKIN[0],40,35,42,35)
    # collar
    paint(poly([(17,24),(28,24),(30,27),(24,29.5),(17,28)]),ROBE,lambda x,y:.5+(x-17)/22-(y-24)/12,.5); px(GOLD[3],(27,27)); px(GOLD[2],(26,28),(27,28))
    # face
    paint(poly([(22,13),(32,13),(32,16.5),(33.6,18.6),(32,19.4),(31.4,22),(29,24),(26,24),(23,21)]),SKIN,lambda x,y:.5+(x-22)/15-(y-13)/60,0)
    line(SKIN[1],24,15,32,15); line(SKIN[2],24,16,32,16); line(K,28,17,30,17); px(K,(29,18),(29,19)); px(hx('f3efe2')[0],(28,18),(28,19))
    px(CAPE[3],(30,21),(31,21)); px(SKIN[1],(27,20),(26,22),(27,23),(28,23)); px(SKIN[3],(30,19),(30,20))
    side=len(img)
    before=dict(img)
    lock([(20,13),(26,13),(26,16),(25,20),(25.5,25),(23.5,28),(22,23),(20,19)],(24,27),(24,13),.84)
    for q,c in list(img.items()):
        if c in HAIR: img[q]=SILVER[min(3,HAIR.index(c)-(HAIR.index(c)>3))]
    # hat: slouched cone then the brim
    paint(poly([(18,13),(19,7),(16,5.5),(11,7.5),(7,11),(8,6),(13,2),(20,0.8),(26,2),(30,6),(33,12)]),ROBE,lambda x,y:.38+(x-17)/24-(y-7)/34+.1*math.sin(x*.8+y),.6)
    line(ROBE[0],20,7,24,5); line(ROBE[0],19,9,22,9)
    paint(poly([(18,10),(32,9),(33,13),(18,13.6)]),CAPE,lambda x,y:.4+(x-18)/24-(y-10)/9,.4); paint(poly([(28,9),(31,9),(31,13),(28,13)]),GOLD,lambda x,y:.95-(y-9)/5,.3)
    b=limb([(12.5,17),(20,14.3),(29,13.6),(35.5,14.8)],[2,3.6,3.8,2.2]); paint(set(b),ROBE,lambda x,y:.5-b[(int(x),int(y))][1]*.3+(x-25)/60,.5)
def ghoul():
    """Slouching ghoul: hunched back, dangling arms, ember eye, broken shackle."""
    global img; img={}
    # far arm dangling
    plimb([(33,31),(40,40),(41,49)],[6.5,5,4],GHOUL,b=.28); plimb([(41,49),(42.5,54)],[4.4,2],GHOUL,b=.3)
    for a in((40,51,39,56),(43,52,45,56)): line(K,*a)
    px(BONE[1],(42,54),(39,55),(44,55))
    # legs, knees bent
    plimb([(25,43),(33,48.5),(29,57)],[9,6,4.2],GHOUL,b=.3); paint(poly([(27,57),(33,57.5),(38,60),(38,61),(27,61)]),GHOUL,lambda x,y:.25+(x-27)/26,.4)
    plimb([(18,43),(24.5,50),(17,57.5)],[11,7,4.6],GHOUL,b=.55); paint(poly([(14.5,57),(20,57),(26.5,60),(26.5,61),(14.5,61)]),GHOUL,lambda x,y:.4+(x-15)/22,.4)
    px(BONE[2],(25,60),(23,60)); px(BONE[1],(37,60),(35,60))
    # rags
    # hunched torso, ribs and spine
    t=poly([(12,45),(11,37),(13,29),(18,22.5),(25,20),(32,22),(36,28),(34,34),(29,39),(27,46),(19,48)])
    paint(t,GHOUL,lambda x,y:.5+(x-22)/40-(y-31)/34+.08*math.sin(x*.7-y*.6),.6)
    for k in range(4): line(GHOUL[1],24+k//2,34+k*2-(k>2),31-k,32+k*2)
    for x,y in((11,34),(12,28),(16,23),(21,20)):  # vertebrae
        paint(ell(x+.5,y+.5,1.8,1.7),BONE,lambda a,b:.75-(b-y)/4,.2)
    paint(poly([(13,43),(28,41),(30,45),(28,52),(25,48),(22,54),(19,49),(16,53),(13,49)]),LEATH,lambda x,y:.42+(x-14)/36-(y-42)/26+.14*math.sin(x*1.2),.5)
    b=limb([(12.5,42.5),(20,44),(28.5,41.5)],[2.4,2.4,2.4]); paint(set(b),RUST,lambda x,y:.5+.2*(int(x)%3==0),0)
    # near arm, long and loose
    plimb([(23,27),(20,38),(26,48.5)],[11,6.6,5],GHOUL,b=.62,fold=.05)
    plimb([(24.2,45.3),(25.6,48)],[6.4,6.2],RUST,b=.45); line(RUST[4],23,46,27,45)
    paint(poly([(24.5,49),(29,48),(32,51),(31.5,54.5),(28,55),(25,53)]),GHOUL,lambda x,y:.85-(y-48)/10,.4); line(GHOUL[0],28,52,30,54); line(GHOUL[0],27,51,28,54); px(BONE[2],(31,54),(29,55))
    px(CAPE[2],(21,31),(22,32),(23,33),(21,33)); px(CAPE[3],(22,33),(22,31))
    # claws and the broken chain still hanging from the shackle
    for x,y in((26,55),(29,56),(32,55)): line(BONE[2],x,y,x+1,y+1); px(K,(x-1,y),(x-1,y+1),(x+2,y+1),(x+1,y+2),(x,y+2),(x+2,y))
    for x,y in((22,48),(21,51),(22,54)): px(RUST[3],(x,y),(x,y+1)); px(RUST[4],(x,y)); px(K,(x-1,y),(x+1,y),(x-1,y+1),(x+1,y+1),(x,y+2))
    # head thrust forward, jaw hanging
    paint(poly([(32,28),(44,30),(43,34.5),(38,36),(33,33)]),GHOUL,lambda x,y:.4+(x-33)/30-(y-29)/20,.4)
    paint(poly([(34,28.5),(45,28.5),(43,32),(36,31.5)]),CAPE[:2],lambda x,y:.4,0,False)
    paint(poly([(28,24),(30,18.5),(35,16.5),(41,17.5),(45,21.5),(45.5,26),(46.5,28.5),(40,29.5),(33,30),(29,28)]),GHOUL,lambda x,y:.55+(x-36)/26-(y-22)/18,.6)
    for x in(37,39,41,43,45): px(BONE[2],(x,29)); 
    px(BONE[2],(41,28),(44,30)); px(BONE[1],(38,32),(41,32),(43,31))
    paint(ell(41,23.5,2.2,1.9),[K],lambda x,y:0,0,False); px(GOLD[3],(41,23)); px(CAPE[4],(42,23),(40,23)); px(CAPE[3],(41,24)); line(GHOUL[0],38,21,43,21)
    px(K,(45,26),(44,26)); line(GHOUL[1],36,26,39,27)
    paint(poly([(31,21),(26,17.5),(21,17),(27,24),(31,25)]),GHOUL,lambda x,y:.3+(x-21)/18,.4); line(GHOUL[0],26,20,30,22)
BG=(74,76,84); DK=(15,15,18)
out=Image.new('RGB',(1700,1080),(24,26,32))
def shot(k,flip):
    a,b=render(10,BG),render(5,DK)
    if flip: a,b=a.transpose(0),b.transpose(0)
    out.paste(a,(20+k*560,20)); 
    return b
fs=[]
for k,(f,fl) in enumerate(((lambda:hero('B'),0),(witch,0),(ghoul,1))): f(); fs.append(shot(k,fl))
# duel strip at a size close to the game's stage
stage=Image.new('RGB',(1660,360),DK); 
for b,x in zip(fs,(640,380,1010)): stage.paste(b,(x,20))
out.paste(stage,(20,700)); out.save(sys.argv[1])
