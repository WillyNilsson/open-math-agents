#!/usr/bin/env python3
"""Illustrate the exact proven formulas; the plot is not verification evidence."""
from pathlib import Path
import json
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parent
plt.rcParams.update({'font.size':11,'axes.spines.top':False,'axes.spines.right':False,
                     'savefig.dpi':180,'figure.dpi':140})
fig,ax=plt.subplots(1,2,figsize=(11.8,4.4),layout='constrained')
M=4.0
ratio=np.linspace(1,12,400)
lower=1/np.cosh(np.sqrt(M)/2)
upper=1-(1-1/np.cosh(np.sqrt(M*ratio)/2))/ratio
ax[0].fill_between(ratio,lower,upper,color='#75b5d4',alpha=.38,label='Attainable values')
ax[0].plot(ratio,upper,color='#14648c',lw=2.2,label='Attained upper endpoint')
ax[0].axhline(lower,color='#4b4b4b',ls='--',lw=1.6,label='Unattained infimum for ratio > 1')
ax[0].plot(1,lower,'o',color='#14648c',ms=6)
ax[0].set(xlabel=r'Fourth-moment ratio $J_4/M^2$',ylabel=r'Affinity $A$',
          title='Exact affinity range at M = 4',xlim=(1,12),ylim=(.62,1))
ax[0].legend(loc='lower right',fontsize=8.5,frameon=False)
h=np.linspace(0,12,400)
new=np.logaddexp(h/4,-h/4)-np.log(2)
ax[1].plot(h,h/2,color='#8c8c8c',ls='--',lw=1.6,label=r'RKW Proposition 20: $h/2$')
ax[1].plot(h,new,color='#14648c',lw=2.2,label=r'Proved bound: $\log\cosh(h/4)$')
ax[1].set(xlabel='Hilbert projective distance h',ylabel=r'Upper bound on Chernoff exponent $\xi$',
          title='Sharp all-orders Chernoff bound',xlim=(0,12),ylim=(0,6.2))
ax[1].legend(loc='upper left',fontsize=8.5,frameon=False)
for a in ax:a.grid(alpha=.15)
fig.savefig(root/'affinity_chernoff_bounds.png')
fig.savefig(root/'affinity_chernoff_bounds.pdf')
np.savetxt(root/'affinity_range.csv',np.c_[ratio,np.full_like(ratio,lower),upper],delimiter=',',header='J4_over_M_squared,lower_infimum,upper_endpoint',comments='')
np.savetxt(root/'chernoff_exponent.csv',np.c_[h,h/2,new],delimiter=',',header='hilbert_distance,RKW_Proposition20,sharp_bound',comments='')
(root/'plot_parameters.json').write_text(json.dumps({'M':M,'points':400,'diagnostic_only':True,'caption':'Left: exact feasible range; all allowed data have commuting faithful four-dimensional realizations. Right: sharp proved Chernoff exponent bound, compared with Proposition20 of RKW2011. No literature-priority conclusion is inferred.'},indent=2)+'\n')
