"""Draw the exact verified route as SVG and PNG; no generated imagery."""
from pathlib import Path
import math
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon, Circle, FancyArrowPatch, FancyBboxPatch
from verify_route import ENDPOINTS, BOARD, path

HERE=Path(__file__).resolve().parent
plt.rcParams.update({'font.family':'DejaVu Sans','svg.fonttype':'none'})
fig=plt.figure(figsize=(11.2,12.0),facecolor='#faf8f3')
ax=fig.add_axes((0,0,1,1))
ax.set(xlim=(0,1120),ylim=(1200,0),aspect='equal')
ax.axis('off')

INK='#182c3f'; MUTED='#566574'; BLUE='#17659c'; PALE='#f1eddf'; BORDER='#c5beaa'
PITCH=100
def screen(p):
    x,y=p
    return 560+(x-y)*PITCH/2, 220+(x+y)*PITCH*math.sqrt(3)/2

ax.text(60,55,'SAM LOYD’S SPELLING BEE',fontsize=12,weight='bold',color=MUTED,va='center')
ax.text(60,101,'A route with nine turns',fontsize=30,weight='bold',color=INK,va='center')
ax.text(60,140,'45 cell centres  ·  Every centre visited exactly once',fontsize=14,color=MUTED,va='center')

radius=PITCH/math.sqrt(3)
for p in sorted(BOARD,key=lambda t:(sum(t),t)):
    cx,cy=screen(p)
    hexagon=[(cx+radius*math.cos(math.radians(30+60*k)),cy+radius*math.sin(math.radians(30+60*k))) for k in range(6)]
    ax.add_patch(Polygon(hexagon,facecolor=PALE,edgecolor=BORDER,lw=0.85,zorder=1))

for p,q in zip(ENDPOINTS,ENDPOINTS[1:]):
    x,y=screen(p); xx,yy=screen(q)
    ax.plot([x,xx],[y,yy],color=BLUE,lw=3.0,zorder=3,solid_capstyle='round')
    # One short arrow in the middle of every straight run.
    length=math.hypot(xx-x,yy-y)
    ux,uy=(xx-x)/length,(yy-y)/length
    mx,my=(x+xx)/2,(y+yy)/2
    ax.add_patch(FancyArrowPatch((mx-8*ux,my-8*uy),(mx+8*ux,my+8*uy),
                                arrowstyle='-|>',mutation_scale=17,lw=1.6,
                                color=BLUE,zorder=4))

for p in path:
    cx,cy=screen(p)
    ax.add_patch(Circle((cx,cy),4.5,facecolor=BLUE,edgecolor='#faf8f3',lw=0.7,zorder=5))

for i,p in enumerate(ENDPOINTS[1:-1],start=1):
    cx,cy=screen(p)
    ax.add_patch(Circle((cx,cy),18,facecolor=BLUE,edgecolor='#faf8f3',lw=2,zorder=6))
    ax.text(cx,cy,str(i),ha='center',va='center',color='white',fontsize=13,weight='bold',zorder=7)

for p,label,color in [(ENDPOINTS[0],'S','#24764a'),(ENDPOINTS[-1],'F','#a74835')]:
    cx,cy=screen(p)
    ax.add_patch(Circle((cx,cy),20,facecolor=color,edgecolor='#faf8f3',lw=2,zorder=6))
    ax.text(cx,cy,label,ha='center',va='center',color='white',fontsize=14,weight='bold',zorder=7)

sx,sy=screen(ENDPOINTS[0])
ax.text(sx,sy+76,'START',ha='center',va='center',fontsize=11,weight='bold',color='#24764a')
ex,ey=screen(ENDPOINTS[-1])
ax.text(ex+83,ey,'FINISH',ha='left',va='center',fontsize=11,weight='bold',color='#a74835')

ax.add_patch(FancyBboxPatch((60,1028),1000,111,boxstyle='round,pad=0,rounding_size=12',
                          facecolor='#eaf0f3',edgecolor='none'))
ax.text(84,1057,'Follow the arrows from S to F.',fontsize=14,weight='bold',color=INK,va='center')
ax.text(84,1087,'Numbered blue discs mark the nine direction changes.',fontsize=12,color=INK,va='center')
ax.text(84,1116,'Optimal in the stated model: straight travel through centres; turns at centres.',fontsize=10.6,color=MUTED,va='center')
ax.text(60,1170,'AI research: GPT-6 Astra Pro (root and bee_solver), directed by Willy.',fontsize=9.4,color=MUTED,va='center')

fig.savefig(HERE/'nine-turn-route.svg',format='svg',metadata={'Title':'Sam Loyd spelling bee: nine-turn centre route',
                'Description':'An exact mathematical diagram of a verified45-centre route. Nine internal turning points are numbered. No claim of historical priority.'})
fig.savefig(HERE/'nine-turn-route.png',dpi=180)
print('Saved nine-turn-route.svg and nine-turn-route.png')
