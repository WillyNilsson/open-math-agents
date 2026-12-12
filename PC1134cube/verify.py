"""Diagnostics for the cubic conductor. Python 3, NumPy, SciPy, assertions on."""
import numpy as np
from scipy.linalg import block_diag, solve_discrete_lyapunov

rng = np.random.default_rng(113412)
def parts(n):
    b = max(1,int(np.log(n)))
    return np.array_split(np.arange(n),b)

def haar(n):
    q,r = np.linalg.qr(rng.standard_normal((n,n)))
    return q*np.sign(np.diag(r))

def seam(n):
    return block_diag(*(haar(len(p)) for p in parts(n)))

def haar_layer_test(n):
    # Apply parallel left rotations to triangularize an orthogonal matrix.
    target = haar(n)
    X = target.copy()
    layers = []
    for t in range(2*n):
        G = np.eye(n)
        used = set()
        for j in range(n-1):
            i = n-1+2*j-t
            if j<i<n:
                assert not used.intersection((i-1,i))
                used.update((i-1,i))
                a,b = X[i-1:i+1,j]
                d = np.hypot(a,b)
                if d:
                    G[i-1:i+1,i-1:i+1]=np.array([[a,b],[-b,a]])/d
        X = G@X
        layers.append(G)
    Y = np.diag(np.sign(np.diag(X)))
    assert np.linalg.norm(X-Y)<1.e-11
    for G in reversed(layers):
        Y=G.T@Y
    assert np.linalg.norm(target-Y)<1.e-11

def test_derivative():
    # Check the infinitesimal identities before expectation.
    n=10
    R=seam(n)
    A=haar(n)*.85
    V=haar(n)
    G=(V*np.linspace(0,1,n))@V.T
    def series(D):
        Us=[D@G@D.T]
        for j in range(3):
            Us.append((D@A)@Us[-1]@(D@A).T)
        return Us
    Us=series(R)
    for indices in parts(n):
        P=np.diag(np.isin(np.arange(n),indices).astype(float))
        X=rng.standard_normal((n,n))
        lhs=np.zeros_like(X)
        for i in indices:
            for j in indices:
                if i>=j:
                    continue
                E=np.zeros_like(X)
                E[i,j],E[j,i]=1.,-1.
                lhs+=E@X@E
                rhs=np.zeros_like(X)
                for k,U in enumerate(reversed(Us)):
                    B=np.linalg.matrix_power(R@A,k)
                    rhs+=B@(E@U-U@E)@B.T
                h=1.e-5
                d=(series(R+h*E@R)[-1]-series(R-h*E@R)[-1])/(2*h)
                assert np.linalg.norm(d-rhs)<1.e-8
        assert np.allclose(lhs,P@X.T@P-np.trace(P@X)*P)

def twirl(X):
    Z=np.zeros_like(X)
    for p in parts(len(Z)):
        Z[p,p]=np.diag(X)[p].mean()
    return Z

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
    period=W+2*max(map(len,parts(n)))+2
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

if __name__=="__main__":
    for n in range(2,27):
        haar_layer_test(n)
    test_derivative()
    print('Parallel local rotations, skew-generator and derivative checks passed.')
    for L in (8,16,24,32,48,64):
        A,G,Q,C,records=cut_sample(L)
        R=seam(len(A))
        T=transmission(A,G,Q,C,R)
        if L==8:
            check_frequency(L,R,records,T)
        if L<=32:
            visits(L,records,A,G,R)
        Y=fresh(A,G,Q,C)
        print(f'L={L:2d}  2T/L  frozen {2*T/L:.6f}  twirled {2*Y/L:.6f}'
              f'  first pass {2*C/L:.6f}')
    print('Finite examples only. No official verdict.')
