"""World map: the background used by the app (assets/map/realm.png) and the
annotated sketch of docs/design/mapa-do-mundo.md.

The app draws roads, Furnaces, light and the Night on top, because they change
with the story. Their positions are repeated in
lib/features/story/presentation/map/realm_map_layout.dart: change both."""
from pathlib import Path
import numpy as np, math, random
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parents[2]
W,H,K=420,320,4
rng=np.random.default_rng(7); random.seed(7)
def noise(f):
    g=rng.random((int(H/f)+3,int(W/f)+3)); y,x=np.mgrid[0:H,0:W]/f
    i,j=y.astype(int),x.astype(int); u,v=y-i,x-j; u=u*u*(3-2*u); v=v*v*(3-2*v)
    return (g[i,j]*(1-u)+g[i+1,j]*u)*(1-v)+(g[i,j+1]*(1-u)+g[i+1,j+1]*u)*v
n=.5*noise(48)+.3*noise(20)+.2*noise(8)
Y,X=np.mgrid[0:H,0:W]
P=dict(altar=(212,132),gate=(212,268),camp=(92,232),bridge=(330,216),crypt=(84,104),sanctum=(322,84))
d=lambda p:np.hypot(X-p[0],Y-p[1])
bay=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16
B=bay[Y%4,X%4]
hexc=lambda h:np.array([int(h[i:i+2],16) for i in (0,2,4)],float)
def ramp(v,cols):
    c=np.array([hexc(h) for h in cols]); t=np.clip(v,0,.999)*(len(cols)-1); i=(t+B*.9).astype(int).clip(0,len(cols)-1)
    return c[i]
img=ramp(n,['1b1a20','26242a','312d31','3d3738'])
sw=np.clip(1.25-d(P['crypt'])/78+(n-.5)*1.1,0,1); m=sw>.42
img[m]=ramp(np.clip(n*1.1,0,1),['0f1d25','14282f','1b353a','25474a'])[m]
lake=np.hypot((X-P['crypt'][0])/1.5,Y-P['crypt'][1]-10)+(n-.5)*26<19
img[lake]=ramp(n,['0a1219','0e1a24','14242f'])[lake]
ashy=np.clip(1.2-d(P['camp'])/70+(n-.5),0,1)>.5
img[ashy]=ramp(n,['2d2a2c','3d3838','4f4846','655b55'])[ashy]
# central mountain and scattered peaks
def peak(px,py,h,w,cols):
    for k in range(h):
        hw=int(w*k/h)
        for x in range(-hw,hw+1):
            xx,yy=px+x,py+k
            if 0<=xx<W and 0<=yy<H:
                light=(-x/(hw+1)+random.random()*.7)
                img[yy,xx]=hexc(cols[3] if light>.75 else cols[2] if light>.2 else cols[1] if light>-.4 else cols[0])
M=['14141b','23222c','37353f','55515c']; SN=['2a2831','47434d','706a72','a29a98']
ps=[(random.gauss(212,42),random.gauss(112,17)) for _ in range(46)]+[(random.gauss(345,30),random.gauss(52,9)) for _ in range(16)]
for x,y in sorted(ps,key=lambda p:p[1]):
    if abs(x-322)<22 and abs(y-74)<20: continue
    h=random.randint(9,18); peak(int(x),int(y),h,h*.75,M)
peak(212,66,58,40,M); peak(212,66,20,13,SN)
# cold metal river
pts=[(224,122),(246,150),(262,172),(290,186),(312,206),(330,222),(352,244),(368,276),(396,322)]
def curve(ps,s=26):
    o=[]; q=[ps[0]]+ps+[ps[-1]]
    for i in range(1,len(q)-2):
        for t in np.linspace(0,1,s,endpoint=False):
            a,b,c,e=map(np.array,q[i-1:i+3]); o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-a-3*c+e)*t**3))
    return o+[np.array(ps[-1])]
def stamp(p,r,col):
    x0,y0=p
    for yy in range(int(y0-r),int(y0+r)+1):
        for xx in range(int(x0-r),int(x0+r)+1):
            if 0<=xx<W and 0<=yy<H and math.hypot(xx-x0,yy-y0)<=r: img[yy,xx]=hexc(col)
R=curve(pts)
for i,p in enumerate(R): stamp(p,2.2+3.4*i/len(R),'2a3340')
for i,p in enumerate(R): stamp(p,1+2.2*i/len(R),'56677a')
for i,p in enumerate(R):
    if i%9<4: stamp((p[0]-1,p[1]-1),.6,'a9bac6')
# southern wall
for x in range(60,392):
    y=int(280+4*math.sin(x/23)); 
    if abs(x-212)<13 or x>366: continue
    for k in range(6): img[y+k,x]=hexc('0b0b10' if k==5 else ('4a4552' if (x//3+k//2)%2 else '37333f'))
    if x%6<3: img[y-1,x]=hexc('4a4552')
# roads
def road(ps,kind):
    q=curve(ps,40); acc=0; last=q[0]; col={'coroa':'c98f55','trilha':'9a8f80','fechado':'b3453f'}[kind]
    for p in q:
        acc+=np.hypot(*(p-last)); last=p
        on={'coroa':acc%7<5,'trilha':acc%6<2.4,'fechado':acc%6<2.4}[kind]
        if on: stamp(p,1.0 if kind=='coroa' else .8,col)
# (points, kind, scenes, where the number goes)
T=dict(lenha=(212,212),bigorna=(290,152),pena=(252,72),sino=(146,150),brasao=(150,200),vigia=(284,268))
ROADS=[([(212,262),(208,240),(212,218)],'coroa',1,(200,236)),
 ([(218,210),(240,190),(262,168),(284,154)],'coroa',1,(238,178)),
 ([(296,156),(312,178),(324,208)],'coroa',1,(322,184)),
 ([(222,268),(250,274),(276,270)],'coroa',1,(248,284)),
 ([(290,264),(312,250),(326,226)],'coroa',1,(300,238)),
 ([(334,208),(356,170),(350,126),(328,96)],'coroa',2,(364,152)),
 ([(312,80),(288,82),(260,74)],'coroa',1,(284,92)),
 ([(204,264),(164,272),(128,254),(100,238)],'trilha',1,(150,258)),
 ([(204,212),(180,210),(158,202)],'trilha',1,(181,220)),
 ([(142,202),(122,212),(100,228)],'trilha',1,(122,196)),
 ([(150,194),(154,176),(148,158)],'trilha',1,(166,176)),
 ([(138,146),(120,130),(98,112)],'trilha',1,(126,118)),
 ([(84,224),(62,190),(74,152),(82,128)],'trilha',2,(50,182)),
 ([(246,78),(240,100),(222,126)],'fechado',2,(252,104)),
 ([(154,146),(178,142),(202,136)],'fechado',3,(178,126))]
base=img.copy()
for r in ROADS: road(r[0],r[1])
# furnaces: (x, y, lit)
F=dict(gate=[(190,254,1),(172,248,0),(252,266,0)],bridge=[(350,206,1),(262,232,0),(380,226,0)],sanctum=[(340,72,1),(300,56,0),(372,104,0)],
 camp=[(96,204,0),(58,240,0),(120,250,0)],crypt=[(56,84,0),(112,80,0),(46,124,0)],altar=[(192,166,0),(232,164,0),(250,136,0)])
glow=np.zeros((H,W))
for r in F.values():
    for x,y,l in r:
        if l: glow=np.maximum(glow,1-np.hypot(X-x,Y-y)/52)
q=np.floor(np.clip(glow,0,1)*5+B)/5
img=img+q[...,None]*np.array([120,58,16])
# the night eats the edges
e=np.minimum.reduce([X,W-1-X,Y,H-1-Y])+(n-.5)*44; f=np.clip(e/34,0,1); f=np.floor(f*6+B)/6
base=base*np.clip(f,0,1)[...,None]+np.array([9,9,13])*(1-np.clip(f,0,1))[...,None]
img=img*np.clip(f,0,1)[...,None]+np.array([9,9,13])*(1-np.clip(f,0,1))[...,None]
img=np.clip(img,0,255)
def spr(cx,cy,rows,pal):
    h,w=len(rows),len(rows[0])
    for j,r in enumerate(rows):
        for i,ch in enumerate(r):
            if ch!='.': img[cy-h//2+j,cx-w//2+i]=hexc(pal[ch])
pal=dict(k='0b0b10',d='2e2b36',m='514c5a',l='8b8490',o='e0a96d',f='ffcf7a',r='d1493f',b='6f4a2d',c='b9a68a',w='dfe3e6',t='2f6d74')
for r in F.values():
    for x,y,l in r:
        spr(x,y,['..k.k..','.kfkfk.','.koook.','kmmmmmk','kmrfrmk','kmmmmmk','kkkkkkk'] if l else ['.......','..kkk..','.kdddk.','kdmmmdk','kdkkkdk','kdmmmdk','kkkkkkk'],pal)
def places():
    spr(212,266,['kkk.........kkk','kmk.........kmk','kmkkkkkkkkkkkmk','klmmmmmmmmmmmlk','kmmmmkkkkkmmmmk','kmommkdddkmmomk','kmmmkkdddkkmmmk','klmmkkdddkkmmlk','kmmmkkdddkkmmmk','kkkkkkkkkkkkkkk'],pal)
    spr(92,232,['.....k.........','....kck....k...','...kcbck..kck..','..kccbcck.kcbk.','.kccbkbcckcbck.','.kcbkkkbckbkbck','kkkkkkkkkkkkkkk'],pal)
    spr(328,218,['.kk.........kk.','kmmk..kkk..kmmk','kmlkkkmmmkkkmlk','kmmmmmlllmmmmmk','kommmmmmmmmmmok','kkkkk.....kkkkk','.kmk.......kmk.','.kkk.......kkk.'],pal)
    spr(84,106,['......k......','.....kmk.....','.....klk.....','..k.kmmmk.k..','.kmkkmtmkkmk.','.kmmmmtmmmmk.','.kmtmmmmmtmk.','ttttttttttttt','.t.ttt.ttt.t.'],pal)
    spr(322,84,['...kkkkkkk...','..kmmmmmmmk..','.klllllllllk.','.kkkkkkkkkkk.','..kmkmkmkmk..','..klkokokmk..','..kmkmkmkmk..','..klklklklk..','.kmmmmmmmmmk.','.kkkkkkkkkkk.'],pal)
    spr(212,132,['..k.......k..','.kmk.....kmk.','.klk.kkk.klk.','.kmkkdddkkmk.','.kmmdkkkdmmk.','.kmmdkkkdmmk.','kmmmdkkkdmmmk','kllllllllllk.','kkkkkkkkkkkkk'],pal)
    for x,y in T.values():
        spr(x,y,['......kkk......','.....kbbbk.....','..kkkbbbbbkkk..','.kbbkkkkkkkbbk.','kbbbbkcccckbbbk','kkkkkkcofckkkkk','.kcckkcoockkcck','.kofckcccckcofk','.kcckkckkckkcck','.kkkkkkkkkkkkkk'],pal)
places()
# the app draws the Furnaces itself, so only the places go to its background
base=np.clip(base,0,255)
full,img=img,base
places(); Image.fromarray(img.astype('uint8')).save(ROOT/'assets/map/realm.png',optimize=True)
img=full
im=Image.fromarray(img.astype('uint8')).resize((W*K,H*K),Image.NEAREST)
D=ImageDraw.Draw(im); fp=str(ROOT/'assets/fonts')+'/'
J=lambda s:ImageFont.truetype(fp+'Jersey10-Regular.ttf',s)
def txt(x,y,s,size,col,a='mm'): D.text((x*K,y*K),s,font=J(size),fill=col,anchor=a,stroke_width=5,stroke_fill='#0b0b10')
for k,(x,y),name,who in [('altar',(212,151),'Altar dos Soberanos','sem dono'),('gate',(212,287),'Portão de Obsidiana','Coroa de Ferro'),('camp',(92,277),'Acampamento dos Cinzentos','Cinzentos'),('bridge',(330,238),'Ponte de Escória','Casa do Sal'),('crypt',(84,137),'Cripta Submersa','Vigília Muda'),('sanctum',(322,108),'Santuário das Runas','Coroa de Ferro')]:
    if k=='altar': y=147
    txt(x,y,name,46,'#F1DFAE'); txt(x,y+9,who,32,'#A9A3AE')
for k,name,dy in [('lenha','Última Lenha',12),('bigorna','Bigorna Fria',12),('pena','Pena Quebrada',-11),('sino','Sino Afundado',12),('brasao','Alto Brasão',12),('vigia','Vigia Torta',-11)]:
    txt(T[k][0],T[k][1]+dy,name,38,'#E0A96D')
for _,_,s,(x,y) in ROADS:
    if s==1: continue
    s=str(s)
    D.rectangle([x*K-15,y*K-17,x*K+15,y*K+15],fill='#181A20',outline='#E0A96D',width=4); D.text((x*K,y*K-2),s,font=J(32),fill='#E0A96D',anchor='mm')
txt(212,30,'GRINDHEIM',84,'#E0A96D'); txt(330,304,'A Noite',40,'#5b5766')
# legend
L=Image.new('RGB',(W*K,190),'#0F0F12'); im2=Image.new('RGB',(W*K,H*K+190)); im2.paste(im,(0,0)); im2.paste(L,(0,H*K)); D=ImageDraw.Draw(im2); y0=H*K+48
def crop(x,y): return im.crop(((x-4)*K,(y-4)*K,(x+4)*K,(y+4)*K)).resize((56,56),Image.NEAREST)
def item(x,y,draw,s): draw(x,y); D.text((x+76,y),s,font=J(38),fill='#dfe3e6',anchor='lm')
item(50,y0,lambda x,y:im2.paste(crop(190,254),(x,y-28)),'Fornalha acesa (3)')
item(50,y0+80,lambda x,y:im2.paste(crop(252,266),(x,y-28)),'Fornalha apagada (15)')
def ln(c,n,w): return lambda x,y:[D.rectangle([x+i*(60//n),y-5,x+i*(60//n)+w,y+5],fill=c) for i in range(n)]
item(500,y0,ln('#c98f55',2,24),'Estrada da Coroa'); item(500,y0+80,ln('#9a8f80',4,8),'Trilha escondida')
item(930,y0,ln('#b3453f',4,8),'Caminho fechado')
def box(x,y): D.rectangle([x+8,y-22,x+48,y+20],fill='#181A20',outline='#E0A96D',width=4); D.text((x+28,y-2),'2',font=J(40),fill='#E0A96D',anchor='mm')
item(930,y0+80,box,'Cenas de viagem (sem número: 1)')
item(1330,y0,lambda x,y:im2.paste(im.crop(((T['lenha'][0]-8)*K,(T['lenha'][1]-6)*K,(T['lenha'][0]+8)*K,(T['lenha'][1]+6)*K)).resize((64,48),Image.NEAREST),(x,y-26)),'Cidade')
im2.save(ROOT/'docs/design/mapa-do-mundo-rascunho.png')
