#!/usr/bin/env python3
"""Plot the local finite_swap_numerics.json; requires matplotlib and numpy."""
import json
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parent
rows=json.loads((root/'finite_swap_numerics.json').read_text())['cases']
plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,
                     'svg.fonttype':'none'})
fig,axes=plt.subplots(1,2,figsize=(12,4.7),constrained_layout=True)
colors=['#2c7fb8','#41ab5d','#c46b24','#7655a5']
for color,(label,choose) in zip(colors,[
        (r'$\epsilon=c^2$',lambda row:np.isclose(row['epsilon'],row['c']**2)),
        (r'$\epsilon=c$',lambda row:np.isclose(row['epsilon'],row['c'])),
        (r'$\epsilon=1$',lambda row:np.isclose(row['epsilon'],1)),
        (r'$\epsilon=1/c$',lambda row:np.isclose(row['epsilon'],1/row['c']))]):
    selected=sorted([row for row in rows if row['N']==8 and choose(row)],key=lambda row:row['c'])
    axes[0].loglog([row['c'] for row in selected],[row['count_IAT'] for row in selected],
                   'o-',color=color,label=label,markersize=4)
c=np.geomspace(.003,.3,150)
axes[0].loglog(c,-np.expm1(8*np.log1p(-c))/c,'--',color='#333333',label='Infinite-swap limit')
axes[0].axhline(25.5,color='#c46b24',ls=':',label=r'Fixed $N=8$, $\epsilon=1$ dilute limit')
axes[0].set(xlabel='Excitation density c',ylabel='Count integrated autocorrelation time',
            title='Eight sites: different swap-rate regimes')
axes[0].legend(fontsize=8,frameon=False)
axes[0].grid(alpha=.16,which='both')

selected=sorted([row for row in rows if np.isclose(row['c'],.1) and np.isclose(row['epsilon'],1)],
                key=lambda row:row['N'])
n=[row['N'] for row in selected]
axes[1].plot(n,[row['gap'] for row in selected],'o-',color='#2c7fb8',label='Numerical gap')
axes[1].plot(n,[row['exact_witness_gap_upper'] for row in selected],'s--',color='#c46b24',
             label='Finite-N empty-interval upper bound',markersize=4)
bulk=.1**3+2*.9*.1**2/1.9
axes[1].axhline(bulk,color='#333333',ls=':',label='Thermodynamic upper bound (not finite N)')
axes[1].set(xlabel='Number of sites N',ylabel='Spectral gap',yscale='log',
            title=r'Finite-size approach at $c=0.1$, $\epsilon=1$',xticks=n)
axes[1].legend(fontsize=8,frameon=False)
axes[1].grid(alpha=.16,which='both')
fig.suptitle('Finite-rate East plus adjacent swaps: numerical diagnostics and analytic bounds',fontsize=12)
fig.savefig(root/'finite_swap_diagnostics.svg')
fig.savefig(root/'finite_swap_diagnostics.png',dpi=180)
print('Created finite_swap_diagnostics.svg and finite_swap_diagnostics.png')
