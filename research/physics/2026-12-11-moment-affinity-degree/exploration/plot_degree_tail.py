#!/usr/bin/env python3
"""Illustrate the written theorem; floating-point data, not a certificate."""
from pathlib import Path
import json

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.colors import LogNorm
import numpy as np
from scipy.linalg import eigh_tridiagonal


def main():
    root=Path(__file__).resolve().parent
    n=64
    g=1.0
    times=np.linspace(0,32,1281)
    values,phi=eigh_tridiagonal(np.zeros(n),2*g*np.ones(n-1))
    probability=np.abs(phi@(phi[0,:,None]*np.exp(1j*values[:,None]*times)))**2
    degree_probability=probability.reshape(n//2,2,-1).sum(axis=1)
    degrees=np.array([2*(r//2)+2 for r in range(n)])
    tail=probability[degrees>n//2].sum(axis=0)
    distance=np.sqrt(tail)
    counts=np.array([2*((r+1)//2) for r in range(n)])
    response=(counts@probability)/n
    midpoint_mass=probability[n//2:].sum(axis=0)
    entropy=np.zeros_like(midpoint_mass)
    for mass in (midpoint_mass,1-midpoint_mass):
        mask=mass>0
        entropy[mask]-=mass[mask]*np.log2(mass[mask])
    assert np.max(np.abs(tail-midpoint_mass))<1e-12
    assert np.max(np.abs(probability.sum(axis=0)-1))<1e-12
    assert entropy.max()<=1+1e-12
    data=np.column_stack([times,distance,response,entropy,tail])
    np.savetxt(root/'degree_tail_profile.csv',data,delimiter=',',
               header='time,operator_norm_distance_to_degree_le_32,S0_over_4N,midpoint_operator_entropy_bits,degree_tail_probability',comments='')

    plt.rcParams.update({'font.size':11,'axes.spines.top':False,'axes.spines.right':False})
    fig,axes=plt.subplots(2,1,figsize=(11,8),sharex=True,
                          gridspec_kw={'height_ratios':[1.2,1]},constrained_layout=True)
    image=axes[0].imshow(np.maximum(degree_probability,1e-10),aspect='auto',origin='lower',
                         extent=[times[0],times[-1],1,n+1],cmap='magma',norm=LogNorm(vmin=1e-6,vmax=1))
    axes[0].axhline(n//2+1,color='#78dbe8',linestyle='--',linewidth=1.5)
    axes[0].set_ylabel('Original Majorana degree')
    axes[0].set_yticks([2,16,32,48,64])
    axes[0].set_title('A uniform local chain: large original degree with operator Schmidt rank at most two',loc='left',pad=12,fontweight='bold')
    bar=fig.colorbar(image,ax=axes[0],pad=.015,fraction=.04)
    bar.set_label('Probability in degree sector (log scale)')
    axes[0].text(.02,.95,'64 sites · constant bond strength g = 1 · source Z at the right endpoint',
                 transform=axes[0].transAxes,color='white',va='top',fontsize=10)
    axes[1].plot(times,distance,color='#185b9d',linewidth=2,
                 label='Exact operator-norm distance from degree ≤ 32')
    axes[1].plot(times,response,color='#26856b',linewidth=2,
                 label='Infinite-temperature response S₀ / (4N)')
    axes[1].plot(times,entropy,color='#9c4a97',linewidth=1.8,
                 label='Midpoint operator entropy / ln 2')
    axes[1].axhline(.5,color='0.5',linewidth=.8,linestyle=':')
    axes[1].set_ylim(-.025,1.05)
    axes[1].set_ylabel('Dimensionless value')
    axes[1].set_xlabel('Time (ℏ = 1, g = 1)')
    axes[1].grid(alpha=.16)
    axes[1].legend(loc='lower right',frameon=True,fontsize=9)
    fig.savefig(root/'degree_tail_profile.png',dpi=180)
    fig.savefig(root/'degree_tail_profile.pdf')
    (root/'degree_tail_plot_metadata.json').write_text(json.dumps({
        'N':n,'g':g,'time_interval':[float(times[0]),float(times[-1])],'points':len(times),
        'source':'Z at right endpoint','Hamiltonian':'alternating XX/ZZ, every bond coefficient 1',
        'method':'spectral evolution of the proved invariant Jacobi chain',
        'status':'numerical illustration of written exact identities, not a formal certificate',
        'degree_cutoff':n//2,'maximum_probability_normalization_error':float(np.max(np.abs(probability.sum(axis=0)-1)))
    },indent=2)+'\n')


if __name__=='__main__':
    main()
