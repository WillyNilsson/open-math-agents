#!/usr/bin/env python3
"""Numerically construct, then quantize, positive spectral certificates.

Floating point is used only to find candidates. Acceptance is determined
separately by integer Collatz--Wielandt bounds in the independent verifier.
"""
import os
os.environ.setdefault('OMP_NUM_THREADS','3')
os.environ.setdefault('OPENBLAS_NUM_THREADS','1')
os.environ.setdefault('MKL_NUM_THREADS','1')
import argparse, ctypes, hashlib, json, subprocess, time
from pathlib import Path
import numpy as np
from scipy.sparse.linalg import LinearOperator, eigsh

HERE=Path(__file__).resolve().parent
N=1<<22

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--output',type=Path,default=HERE/'submission')
    ap.add_argument('--tol',type=float,default=2e-12)
    ap.add_argument('--polish',type=int,default=40)
    args=ap.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    libpath=HERE/'sector_operator.so'
    subprocess.run(['g++','-O3','-march=native','-fopenmp','-fPIC','-shared',
                    str(HERE/'sector_operator.cpp'),'-o',str(libpath)],check=True)
    lib=ctypes.CDLL(str(libpath))
    ptr=np.ctypeslib.ndpointer(dtype=np.float64,ndim=1,flags='C_CONTIGUOUS')
    uptr=np.ctypeslib.ndpointer(dtype=np.uint32,ndim=1,flags='C_CONTIGUOUS')
    lib.cube_diagonal.argtypes=[ctypes.c_uint,ptr]
    lib.cube_flips.argtypes=[uptr]
    lib.cube_apply.argtypes=[ptr,uptr,ptr,ptr]
    flips=np.empty(36,dtype=np.uint32);lib.cube_flips(flips)
    stats={'states_per_sector':N,'sector_order':[0,1],
           'floating_point_role':'candidate search only',
           'source_sha256':sha(HERE/'sector_operator.cpp'),'sectors':[]}
    vectors=[]
    for sector in (0,1):
        start=time.monotonic();diagonal=np.empty(N);lib.cube_diagonal(sector,diagonal)
        calls=0
        def mv(v):
            nonlocal calls
            out=np.empty(N);lib.cube_apply(diagonal,flips,np.ascontiguousarray(v),out)
            calls+=1
            if calls%25==0: print(json.dumps({'sector':sector,'matvecs':calls,'seconds':round(time.monotonic()-start,2)}),flush=True)
            return out
        op=LinearOperator((N,N),matvec=mv,dtype=np.float64)
        val,vec=eigsh(op,k=1,which='LA',v0=np.full(N,1/np.sqrt(N)),tol=args.tol,ncv=20,maxiter=300)
        v=vec[:,0].copy()
        if v.sum()<0: v=-v
        initial_min=float(v.min())
        # A is nonnegative. Polishing also improves small coordinates that
        # may be poorly controlled by the normwise eigensolver tolerance.
        if initial_min<=0: v=np.abs(v)
        for _ in range(args.polish):
            v=mv(v);v/=v.max()
        assert np.isfinite(v).all() and (v>0).all()
        scaled=np.rint(v*((1<<32)-1)/v.max())
        assert scaled.max()<=(1<<32)-1
        q=np.maximum(scaled,1).astype('<u4')
        q.tofile(args.output/f'sector{sector}.u32le')
        vectors.append(q)
        image=mv(v)
        item={'sector':sector,'ritz_value':float(val[0]),'energy_over_J':float(36-val[0]),
              'initial_min_component':initial_min,'max_min_ratio':float(v.max()/v.min()),
              'float_ratio_min':float((image/v).min()),'float_ratio_max':float((image/v).max()),
              'quantized_min':int(q.min()),'quantized_max':int(q.max()),'matvecs':calls,
              'seconds':time.monotonic()-start}
        stats['sectors'].append(item);print(json.dumps(item),flush=True)
        (HERE/'candidate_search.json').write_text(json.dumps(stats,indent=2)+'\n')
    with (args.output/'vectors.u32le').open('wb') as f:
        for v in vectors:f.write(v.tobytes())
    (args.output/'certificate.json').write_text('{"method":"sector_vectors","path":[0,1,3,7]}\n')
    stats['certificate_sha256']=sha(args.output/'certificate.json')
    stats['vectors_sha256']=sha(args.output/'vectors.u32le')
    stats['vectors_bytes']=(args.output/'vectors.u32le').stat().st_size
    (HERE/'candidate_search.json').write_text(json.dumps(stats,indent=2)+'\n')
    print(json.dumps({'done':True,'vectors_sha256':stats['vectors_sha256']}),flush=True)

if __name__=='__main__':main()
