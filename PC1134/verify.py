"""Independent finite diagnostics for the proof. Requires Python 3 and NumPy."""
import numpy as np

rng = np.random.default_rng(1134)
H = np.array([[1.,1.],[1.,-1.]])/np.sqrt(2.)

def coin():
    return rng.choice([-1,1],(2,1))*H*rng.choice([-1,1],(1,2))

def ports(L,W):
    """Finite one-step map from interior + incoming to interior + outgoing."""
    index = {(x,y,s):i for i,(x,y,s) in enumerate(
        (x,y,s) for x in range(1,L) for y in range(x%2,W,2) for s in (1,-1))}
    boundary = [(x,y) for x in (0,L) for y in range(x%2,W,2)]
    N = len(index)
    out = {key:N+i for i,key in enumerate(boundary)}
    U = np.zeros((N+W,N+W))
    for (x,y,s),i in index.items():
        if s == -1:
            continue
        C = coin()
        Y = (y+1)%W
        for row,d in enumerate((1,-1)):
            X = x+d
            dest = out[X,Y] if X in (0,L) else index[X,Y,d]
            U[dest,i:i+2] = C[row]
    for (x,y),j in out.items():
        d = 1 if x==0 else -1
        U[index[x+d,(y+1)%W,d],j]=1
    assert np.allclose(U.T@U,np.eye(N+W))
    return U[:N,:N],U[:N,N:],U[N:,:N],boundary

def scattering(L,W):
    A,B,C,ends = ports(L,W)
    radius = np.max(abs(np.linalg.eigvals(A)))
    assert radius < 1
    n = W//2
    P = B
    coeff = []
    end_y = np.array([y for x,y in ends])
    for d in range(2,5001):
        Sd = C@P
        forbidden = (end_y[:,None]-end_y[None,:]-d)%W!=0
        assert np.max(np.abs(Sd[forbidden])) < 1.e-14
        coeff.append(Sd)
        P=A@P
        if np.linalg.norm(P)<1.e-13:
            break
    assert np.linalg.norm(P)<1.e-12
    assert np.allclose(sum(S.T@S for S in coeff),np.eye(W))
    for k in (.02,.7,1.,2.,3.):
        z=np.exp(1j*k)
        S=z*z*C@np.linalg.solve(np.eye(len(A))-z*A,B)
        series=sum(z**d*C0 for d,C0 in enumerate(coeff,2))
        assert np.linalg.norm(S-series)<1.e-10
        assert np.linalg.norm(S.conj().T@S-np.eye(W))<1.e-11
        lr = np.linalg.norm(S[n:,:n])**2
        rl = np.linalg.norm(S[:n,n:])**2
        assert abs(lr-rl)<1.e-11
    print(f'L={L} W={W}   spectral radius {radius:.6f}  scattering tests passed')

def finite_walk(L):
    # All coefficients live on new layers up to the indicated time.
    N=4*L*L
    paths=4096
    a=np.zeros((paths,L+1,2))
    a[:,1,0]=1.
    transmit=np.zeros(paths)
    reflect=np.zeros(paths)
    for step in range(N):
        # Signs on incoming columns suffice for this forward calculation.
        v=a[:,1:L,:]*(2*rng.integers(2,size=(paths,L-1,2),dtype=np.int8)-1)
        a.fill(0.)
        a[:,2:,0]=(v[:,:,0]+v[:,:,1])/np.sqrt(2.)
        a[:,:L-1,1]=(v[:,:,0]-v[:,:,1])/np.sqrt(2.)
        transmit+=a[:,L,0]**2
        reflect+=a[:,0,1]**2
    survive=(a[:,1:L,:]**2).sum(axis=(1,2))
    assert np.max(abs(survive+reflect+transmit-1))<1.e-11
    print(f'L={L}  empirical L * transmission {L*transmit.mean():.5f} '
          f'  mean surviving fraction {survive.mean():.2e}')
    assert abs(L*transmit.mean()-1)<0.05

def equilibrium():
    nu,K=1.,1.
    g=(np.sqrt(nu**2+4*K)-nu)/(2*np.pi)
    grid=2048
    q=np.pi*(np.arange(grid)+0.5)/grid
    w=np.sqrt(nu**2+4*K*np.sin(q/2)**2)
    v=K*np.sin(q)/w
    F=4*np.cos(q/2)**2
    G=4*np.sin(q/2)**2/w**2
    print(f'band formula {g:.8f}   velocity quadrature {v.mean()/2:.8f}')
    assert abs(g-v.mean()/2)<1.e-7
    for eta in (.1,.025,.00625,.002):
        kern=eta/((w[:,None]-w[None,:])**2+eta**2)
        kern+=eta/((w[:,None]+w[None,:])**2+eta**2)
        val=(K**2/8)*(F@kern@G)/grid**2
        print(f'Abel eta={eta:.5f}   equilibrium quadrature {val:.8f}')
    assert abs(val-g)<.001

def time_evolution():
    # Physical time evolution of the cut Gibbs covariances for finite leads.
    # Measure the hot-ray current directly. K = nu = delta = T = 1.
    L,W,depth=4,4,126
    A,B,C,ends=ports(L,W)
    N=len(A)
    dim=N+2*W*depth
    U=np.zeros((dim,dim))
    U[:N,:N]=A
    U[:N,N:N+W]=B
    U[N+W:N+2*W,:N]=C
    for j in range(depth-1):
        m=N+2*W*j
        for a in range(W):
            U[m+a,m+a+2*W]=1
            U[m+a+3*W,m+a+W]=1
    F=3*np.eye(dim)-U-U.T
    F0=F.copy()
    F0[:N,N:]=0.
    F0[N:,:N]=0.
    temp=np.ones(dim)
    temp[N:]=np.tile(np.repeat([1.5,.5],W//2),2*depth)
    covq=np.linalg.inv(F0)*temp
    vals,V=np.linalg.eigh(F)
    freq=np.sqrt(vals)
    hot=N+np.r_[0:W//2,W:W+W//2]
    p_sum=V[hot]+V[hot+2*W]
    q_diff=V[hot]-V[hot+2*W]
    def flux(t):
        c,s=np.cos(t*freq),np.sin(t*freq)
        pp=(p_sum*c)@V.T
        pq=(p_sum*(-freq*s))@V.T
        qp=(q_diff*(s/freq))@V.T
        qq=(q_diff*c)@V.T
        return -0.5*np.sum(pp*temp*qp+(pq@covq)*qq)/W
    assert abs(flux(0))<1.e-10
    direct=np.mean([flux(t) for t in range(114,155,2)])
    k=np.pi*(np.arange(4096)+.5)/4096
    v=np.sin(k)/np.sqrt(3-2*np.cos(k))
    S=np.array([C@np.linalg.solve(np.eye(N)-z*A,B)*z*z for z in np.exp(1j*k)])
    landauer=np.mean(v*np.sum(abs(S[:,W//2:,:W//2])**2,axis=(1,2)))/W
    print(f'L={L} W={W}   direct finite-ray hot flux {direct:.7f} '
          f'  infinite-ray scattering {landauer:.7f}')
    assert abs(landauer-direct)<0.001

if __name__=="__main__":
    for dims in ((3,8),(4,6),(5,8),(6,10)):
        scattering(*dims)
    for length in (4,8,12):
        finite_walk(length)
    equilibrium()
    time_evolution()
    print('Local diagnostics only. No official verdict.')
