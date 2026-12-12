"""Checks for frozen signs in the ordinary cube. Adapted from PC1134cube/verify.py."""
from itertools import product
import numpy as np
from scipy.linalg import solve_discrete_lyapunov

rng = np.random.default_rng(413174)

def twirl(X):
    return np.diag(np.diag(X))

def seam(n):
    # A sign on each input slot. This is absorbed by the signs of row zero.
    return np.diag(rng.choice([-1.,1.],size=n))

def signed_coins(n):
    H=np.array([[1.,-1.],[1.,1.]])/np.sqrt(2.)
    return (rng.choice([-1.,1.],size=(n,2,1))*H*
            rng.choice([-1.,1.],size=(n,1,2)))

def step(coins,V):
    # Inputs in (+,-) order, outputs in (-,+) order.
    return (coins@V.reshape(len(coins),2,-1)).reshape(2*len(coins),-1)

def cut_sample(L):
    n=L-2
    W=L*L
    A=np.eye(n)
    G=np.zeros((n,n))
    Q=np.zeros_like(G)
    C=0.
    records=[]
    for y in range(W):
        coins=signed_coins(len(A)//2)
        records.append(coins)
        A=step(coins,A)
        G=step(coins,step(coins,G).T).T
        if y%2==0:
            A=np.pad(A,((1,1),(0,0)))
            G=np.pad(G,1)
            G[0,0]=1.
        else:
            Q+=np.outer(A[-1],A[-1])
            C+=G[-1,-1]
            A=A[1:-1]
            G=G[1:-1,1:-1]
    assert np.linalg.norm(A,2)<1
    assert np.linalg.eigvalsh(np.eye(n)-A@A.T-G).min()>-1.e-10
    assert np.linalg.eigvalsh(np.eye(n)-A.T@A-Q).min()>-1.e-10
    return A,G,Q,C,records

def transmission(A,G,Q,C,R):
    # Sum all visits with exactly the same return matrix each time.
    X=solve_discrete_lyapunov(R@A,R@G@R.T)
    assert np.linalg.norm(X-R@(A@X@A.T+G)@R.T)<1.e-8
    return C+np.trace(Q@X)

def fresh(A,G,Q,C):
    Y=twirl(G)
    for k in range(1000):
        Z=twirl(A@Y@A.T+G)
        if np.linalg.norm(Z-Y)<1.e-12:
            return C+np.trace(Q@Z)
        Y=Z
    raise AssertionError("twirled sum did not converge")

def check_frequency(L,R,records,T):
    # Produce every entrance and exit amplitude in the first traversal.
    W=L*L
    n=L-2
    X=np.eye(n+W)[:n]
    outputs=[]
    for y,coins in enumerate(records):
        X=step(coins,X)
        if y%2==0:
            X=np.pad(X,((1,1),(0,0)))
            X[0,n+y]=1
            X[-1,n+y+1]=1
        else:
            outputs.extend([X[0],X[-1]])
            X=X[1:-1]
    M=np.vstack([X,*outputs])
    assert np.linalg.norm(M.T@M-np.eye(n+W))<1.e-10
    A,B=M[:n,:n],M[:n,n:]
    C,D=M[n:,:n],M[n:,n:]
    period=W
    k=(np.arange(4096)+.5)*np.pi/4096
    v=np.sin(k)/np.sqrt(3-2*np.cos(k))
    rates=[]
    for z in np.exp(1j*period*k):
        # Input/output time offsets produce only diagonal unitary factors.
        S=D+z*C@np.linalg.solve(np.eye(n)-z*R@A,R@B)
        assert np.linalg.norm(S.conj().T@S-np.eye(W))<1.e-10
        rates.append(np.linalg.norm(S[1::2,::2])**2)
    assert abs(np.mean(rates)-T)<1.e-9
    g=(np.sqrt(5)-1)/(2*np.pi)
    actual=np.mean(v*rates)/W
    ratio=actual/(2*g*T/W)
    print(f'L={L}  weighted current / diagonal prediction  {ratio:.7f}')
    assert abs(ratio-1)<.01

def visits(L,records,A,G,R):
    """Test actual occupation identities with forward and reversed propagation."""
    n=L-2
    W=L*L
    # Propagate at the level of covariances so that all input pulses are included.
    def sweep(X,hot,cold,rev):
        count=np.zeros(L-1)
        for y in (range(W-1,-1,-1) if rev else range(W)):
            M=records[y]
            if not rev:
                count[1-y%2::2] += np.diag(X).reshape(-1,2).sum(axis=1)
                X=step(M,step(M,X).T).T
            if (not rev and y%2==0) or (rev and y%2==1):
                X=np.pad(X,1)
                X[0,0],X[-1,-1]=hot,cold
            else:
                X=X[1:-1,1:-1]
            if rev:
                M=M.transpose(0,2,1)
                X=step(M,step(M,X).T).T
                count[1-y%2::2] += np.diag(X).reshape(-1,2).sum(axis=1)
        return X,count
    total=np.zeros(L-1)
    for rev in (False,True):
        D,H=(R.T,A.T) if rev else (R,A)
        Z,C=sweep(np.eye(n),1.,1.,rev)
        assert np.allclose(Z,np.eye(n)) and np.allclose(C,W)
        for hot in (0.,1.):
            Ghere,_=sweep(np.zeros((n,n)),hot,1-hot,rev)
            if hot and not rev:
                assert np.allclose(Ghere,G)
            V=solve_discrete_lyapunov(D@H,D@Ghere@D.T)
            F,P=sweep(V,hot,1-hot,rev)
            assert np.allclose(V,D@F@D.T)
            if hot:
                assert np.allclose(P+Pc,W)
                total+=P/(2*W)
            else:
                Pc=P
    deviation=np.max(np.abs(total-(1-np.arange(1,L)/L)))
    print(f'L={L:2d}  maximum profile deviation {deviation:.6f}  '
          'full forward and reverse mass checks passed')

def collision_check():
    """Enumerate all signs in one transition and compare with the collision recurrence."""
    n=6
    v=rng.normal(size=(n,2))
    v/=np.linalg.norm(v)
    def corr(m):
        return np.correlate(m,m,mode='full')
    p=corr((v*v).sum(axis=1))
    e=np.sum(v[:,0]**2*v[:,1]**2)
    want=np.convolve(p,[.25,.5,.25])
    want[n-1:n+2]+=e*np.array([-1.,2.,-1.])
    got=0
    cross=0
    for bits in product([-1.,1.],repeat=n):
        a,b=v.T
        left=(a-b*bits)**2/2
        right=(a+b*bits)**2/2
        m=np.r_[left,0]+np.r_[0,right]
        got+=corr(m)/2**n
        cross+=right[:-1]@left[1:]/2**n
    assert np.max(abs(got-want))<1e-14
    assert abs(cross-p[n]/4)<1e-14
    print('Collision recursion and next-step cross term: all 64 splits passed')


def flip_check():
    """Test telescoping, sign-flip identities and the mean recursions."""
    n=6
    A=rng.normal(size=(n,n))
    A/=np.linalg.norm(A,2)
    Y=rng.normal(size=(n,n))
    G=Y@Y.T
    G/=np.linalg.norm(G,2)
    def power(x,k):
        return np.linalg.matrix_power(x,k)
    def word(R,a,b):
        return power(A@R,a)@G@power(A@R,b).T
    for a,b in [(1,0),(2,2),(3,2),(2,4)]:
        m=0.
        derivative=0.
        for signs in product([-1.,1.],repeat=n):
            R=np.diag(signs)
            B=A@R
            V=word(R,a,b)
            D=np.zeros((n,n))
            for i in range(n):
                S=R.copy()
                S[i,i]*=-1
                w=np.zeros(n)
                for l in range(1,a+1):
                    w+=power(B,l)[i,i]*word(S,a-l,b)[i]
                for j in range(1,b+1):
                    w+=word(R,a,b-j)[i,i]*(R@A.T@power((A@S).T,j-1))[i]
                assert np.allclose(2*w,V[i]-word(S,a,b)[i],atol=1.e-13,rtol=0.)
                D[i]=w
            m+=R@V@R/2**n
            derivative+=R@D@R/2**n
        assert np.allclose(m-twirl(m),derivative-twirl(derivative))
    print('All 1536 word/row flips and four off-diagonal expectations passed')
    # Fresh and reused signs give different answers in general.
    means=[]
    for j in range(4):
        means.append(sum(np.diag(e)@word(np.diag(e),j,j)@np.diag(e)
                         for e in product([-1.,1.],repeat=n))/2**n)
    fresh_value=twirl(G)
    differences=[]
    for j in range(4):
        differences.append(np.linalg.norm(means[j]-fresh_value)/np.sqrt(n))
        fresh_value=twirl(A@fresh_value@A.T)
    assert differences[0]<1.e-13 and differences[1]>1.e-4
    print('Exact sign enumeration, normalized differences at j=0..3:',
          ' '.join(f'{x:.7f}' for x in differences))


if __name__=="__main__":
    collision_check()
    flip_check()
    for L in (8,16,24,32,48,64):
        A,G,Q,C,records=cut_sample(L)
        R=seam(len(A))
        T=transmission(A,G,Q,C,R)
        if L==8:
            check_frequency(L,R,records,T)
        if L<=32:
            visits(L,records,A,G,R)
        Y=fresh(A,G,Q,C)
        print(f'L={L:2d}  2T/L  frozen {2*T/L:.6f}  fresh {2*Y/L:.6f}'
              f'  first pass {2*C/L:.6f}')
    print('Finite checks passed. These tests do not establish convergence.')
