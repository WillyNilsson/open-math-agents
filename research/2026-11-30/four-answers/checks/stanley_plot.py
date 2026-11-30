from itertools import combinations
from math import acos, pi, sqrt, prod
import numpy as np
from scipy.integrate import cumulative_trapezoid, quad
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from pathlib import Path
out=Path(__file__).resolve().parent
p=12
def density(x,alpha):
    if alpha>0.5:
        return density(2-x,1-alpha)
    if alpha<=0.125:
        q=sqrt(1+1/alpha)
        A,B=1-q*q,0.
    else:
        q=(5-4*alpha)/(1+4*alpha)
        A,B=-(3*q-1)**2/8,(q-3)**2/8
    x=np.clip(np.asarray(x),1e-13,2-1e-13)
    with np.errstate(divide='ignore',invalid='ignore'):
        h=1+q*q+A/x+(B/(x-2) if B else 0.)
    return np.arccos(np.clip(h/(2*q),-1,1))/pi
alphas=[1/16,1/8,1/4,1/2]
areas=[int(np.floor(a*p*p+0.5)) for a in alphas]
best={a:(0,None) for a in areas}
for sites in combinations(range(2*p),p):
    area=sum(sites)-p*(p-1)//2
    if area not in best:continue
    v=prod(sites[j]-sites[i] for j in range(p) for i in range(j))
    if v>best[area][0]:best[area]=(v,sites)
fig,axs=plt.subplots(1,4,figsize=(8.9,2.55),layout='constrained')
for ax,alpha,area,lab in zip(axs,alphas,areas,['1/16','1/8','1/4','1/2']):
    x=np.linspace(0,2,20001); f=cumulative_trapezoid(density(x,alpha),x,initial=0)
    xx=np.arange(2*p+1)/p
    sites=best[area][1]; ff=np.r_[0,np.cumsum(np.isin(np.arange(2*p),sites))/p]
    ax.fill_between(x-f,0*x,1-f,color='#def1eb')
    def draw_boundary(x_coord, y_coord, **style):
        # Omit the square's two axis extensions past the last nonempty row.
        first = max(0, np.flatnonzero(x_coord > 1e-5)[0] - 1)
        last = min(len(y_coord), np.flatnonzero(y_coord > 1e-5)[-1] + 2)
        ax.plot(x_coord[first:last], y_coord[first:last], **style)
    draw_boundary(xx-ff, 1-ff, color='#8698a7', linewidth=1.1)
    draw_boundary(x-f, 1-f, color='#08695c', linewidth=2)
    ax.set(xlim=(0,1),ylim=(1,0),aspect='equal',title=r'$\alpha=\frac{'+lab.split('/')[0]+'}{'+lab.split('/')[1]+'}$',xticks=(0,1),yticks=(0,1))
    ax.tick_params(labelsize=8,pad=1,length=2)
    for s in ax.spines.values():s.set_color('#bdc8cb')
    print(f'alpha={alpha:.4f} finite area={area} maximizer sites={sites} limit mass={f[-1]:.8f} limit area={np.trapezoid(x*density(x,alpha),x)-0.5:.8f}')
    assert abs(f[-1]-1)<2e-5
for a in [0.001,.02,.124,.125,.126,.25,.49,.5,.6,.87,.999]:
    x=np.linspace(0,2,30001);y=density(x,a)
    assert abs(np.trapezoid(y,x)-1)<1e-4 and abs(np.trapezoid(x*y,x)-.5-a)<1e-4
fig.savefig(out/'tableau-curves.pdf',bbox_inches='tight')
fig.savefig(out/'tableau-curves.png',dpi=160,bbox_inches='tight')
