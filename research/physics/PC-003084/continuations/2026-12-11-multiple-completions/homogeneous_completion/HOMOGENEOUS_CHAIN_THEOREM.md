# A complete bulk-density construction in the homogeneous open XX chain

**Written mathematical completion, 11 December 2026.**

This note proves an asymptotic theorem for the actual finite-chain Gibbs
correlator, with every nearest-neighbor bond fixed and nonzero. All model
reductions and uniform estimates used in the assembly are proved below.
The theorem is a human-checkable mathematical result, not a Lean theorem
or an official Physics Commons acceptance. Numerical tests are supporting
diagnostics, not assumptions of the proof.

A separate continuation in the same project already gives a homogeneous
chain construction using a boundary Pauli-X source and a Pauli-X target.
The present proof is an independent bulk Pauli-Z construction, with an
explicit limiting thermal coefficient and an explicit prefactor. Section
10 compares their scopes. No novelty or priority claim is made.

Throughout, the units are $\hbar=k_B=1$. All logarithms are natural.
The symbol $\|\cdot\|$ denotes the Hilbert-space operator norm.

## 1. Fully specified theorem

Fix **arbitrary constants**

\[
g>0,\qquad T>0,\qquad \lambda>0.
\]

Put

\[
\beta=T^{-1},\qquad
\alpha=\operatorname{arsinh}\frac{\lambda}{4g},\qquad
v=\operatorname{sech}\alpha,\qquad b=\tanh\alpha.
\tag{1}
\]

Thus $0<v<1$, $0<b<1$, $b=\sqrt{1-v^2}$, and
$\lambda=4gb/v$.

For every integer $N\ge2$, use the same open-chain interaction:

\[
H_N=\frac g2\sum_{r=1}^{N-1}(X_rX_{r+1}+Y_rY_{r+1}),\qquad
\rho_N=\frac{e^{-\beta H_N}}{\operatorname{Tr}e^{-\beta H_N}}.
\tag{2}
\]

The Gibbs trace is over the full $2^N$-dimensional spin Hilbert space.
For $N\ge12$ define

\[
L_N=\log N,\qquad
d_N=\min\left\{\left\lfloor\frac N{12}\right\rfloor,\,
 \max\left\{1,\left\lfloor\frac{L_N-\log L_N}{2\alpha}\right\rfloor\right\}
 \right\},\qquad
i_N=\lfloor N/3\rfloor,\quad j_N=i_N+d_N.
\tag{3}
\]

For $2\le N<12$, use $d_N=1,\ i_N=1,\ j_N=2$.
These are valid distinct probes at every size. Eventually both clamps
in (3) are inactive.

Let

\[
A_N=Z_{i_N},\qquad B_N=Z_{j_N},\qquad
D_N(t)=[e^{itH_N}A_Ne^{-itH_N},B_N],
\]

\[
C_N(t)=\operatorname{Tr}
 \left(\rho_N^{1/2}D_N(t)^\dagger\rho_N^{1/2}D_N(t)\right).
\tag{4}
\]

Define the positive constant

\[
s_0=\frac1{2\pi}\int_{-\pi}^{\pi}
       \frac{dk}{2\cosh(\beta g\cos k)},\qquad
A_0=\frac{16s_0^2}{\pi b},
\tag{5}
\]

and the sequences

\[
t_N=\frac{v d_N}{2g},\qquad
w_N=\min\left\{\frac{d_N^{1/4}}{4g},\,\frac{t_N}{2}\right\},
\qquad
a_N=\frac{A_0}{d_N}e^{-2\alpha d_N}.
\tag{6}
\]

### Theorem

The Hamiltonian family (2), probes (3), and explicit prefactor (6) satisfy:

1. **Fixed microscopic bounds and extensive energy.**
   Every nearest-neighbor bond has operator norm $g$, and every site is
   incident to a nonzero bond. For all $N\ge2$,
   \[
   g\lfloor N/2\rfloor\le\|H_N\|\le g(N-1),\qquad
   \sup_{\|O_i\|\le1}\|[H_N,O_i]\|\le4g.
   \tag{7}
   \]
   The spectral width is at least $2g\lfloor N/2\rfloor$.

2. **Inverse-size prefactor.** Eventually,
   \[
   \frac{2\alpha A_0}{N}
     \le a_N
     \le\frac{4\alpha A_0e^{2\alpha}}{N}.
   \tag{8}
   \]
   In particular $a_N=\Theta(N^{-1})$. It is positive at every size.

3. **Uniform exponential fit on a divergent interval.**
   \[
   \sup_{|s|\le w_N}
   \left|\frac{C_N(t_N+s)}{a_Ne^{\lambda(t_N+s)}}-1\right|
   =O_{g,T,\lambda}(d_N^{-1/2})\longrightarrow0.
   \tag{9}
   \]
   Every interval $[t_N-w_N,t_N+w_N]$ lies in positive time,
   its left endpoint tends to infinity, and $2w_N\to\infty$.

4. **Uniformly small signal.** With
   \[
   \gamma=1-\frac{\tanh\alpha}{\alpha}\in(0,1),
   \tag{10}
   \]
   one has
   \[
   \sup_{|s|\le w_N}
   \left|\frac{\log C_N(t_N+s)}{\log N}+\gamma\right|
   \longrightarrow0.
   \tag{11}
   \]
   Thus the maximum correlator on the interval tends to zero.
   The logarithm in (11) is defined for all sufficiently large $N$.

The constants $g,T$ and the Hamiltonian family are fixed before choosing
the desired positive rate. Changing $\lambda$ changes the selected
separation and observation interval, not the interaction or temperature.
Choosing $\lambda>2\pi T$ is therefore possible at fixed microscopic
scales. This is a selected-pair transport statement, not an assertion of
chaotic or extensive scrambling.

The same theorem holds with the minus sign in front of (2). Conjugation
by the product of $Z$ matrices on alternating sites changes every bond's
sign while leaving the density probes invariant.

## 2. Microscopic realization and the finite thermal identity

Use the conventional occupation-qubit Jordan–Wigner fields

\[
c_r=\left(\prod_{\ell<r}Z_\ell\right)
       \frac{X_r+iY_r}{2}.
\]

Then $c_r^\dagger c_r=(I-Z_r)/2$, the canonical anticommutation
relations hold, and

\[
H_N=d\Gamma(h_N)=\sum_{r,s}(h_N)_{rs}c_r^\dagger c_s,
\]

where $h_N$ has $g$ on both adjacent off-diagonals and zero elsewhere.
Each bond in (2) acts on its one-excitation subspace as
$\begin{pmatrix}0&g\\g&0\end{pmatrix}$ and is zero on its other two
basis states. Its norm is $g$.

At most two bonds meet a given site. The inequality
$\|[P,Q]\|\le2\|P\|\|Q\|$ proves the local bound in (7).
The triangle inequality proves the upper energy bound. A product of
Bell states $(|01\rangle+|10\rangle)/\sqrt2$ on disjoint adjacent pairs,
with an unpaired final qubit if needed, has energy expectation
$g\lfloor N/2\rfloor$. Every intervening bond has zero expectation
because each Bell-state one-site $X,Y$ expectation is zero. Using the
minus Bell state gives the negative expectation. This proves both
lower energy and width bounds.

For completeness, the finite thermal calculation needed here is as
follows. For any finite Hermitian $h$, let $H=d\Gamma(h)$,
$\rho=e^{-\beta H}/\operatorname{Tr}e^{-\beta H}$, and

\[
F=(I+e^{\beta h})^{-1},\qquad
S=(2\cosh(\beta h/2))^{-1}.
\]

For every complex matrix $K$,

\[
\operatorname{Tr}
 (\rho^{1/2}d\Gamma(K)^\dagger\rho^{1/2}d\Gamma(K))
=|\operatorname{tr}(FK)|^2+\operatorname{tr}(SK^\dagger SK).
\tag{12}
\]

To prove (12), diagonalize $h$, with energies $\epsilon_a$.
The occupation-basis probabilities factor with
$f_a=(1+e^{\beta\epsilon_a})^{-1}$ and
$s_a=\sqrt{f_a(1-f_a)}$.
For $E_{ab}=c_a^\dagger c_b$, direct occupation transitions give

\[
\operatorname{Tr}(\rho^{1/2}E_{ab}^\dagger
                         \rho^{1/2}E_{cd})
=\delta_{ab}\delta_{cd}f_af_c
 +\delta_{ac}\delta_{bd}s_as_b.
\]

Distinct off-diagonal transitions have disjoint matrix support; for a
matching transition the two fermionic signs multiply to one and its
thermal weight is $s_as_b$. Diagonal terms are independent occupation
probabilities, with $f_a^2+s_a^2=f_a$ at equal indices.
Summing against $\overline{K_{ab}}K_{cd}$ proves (12).
Changing the one-particle eigenbasis lifts to a unitary on the full
exterior Fock space, so the formula is basis independent.
This proves the finite statement even with degeneracies.
It is also a differentiated consequence of Klich's established
finite-dimensional determinant trace formula [1].

The CAR imply
$[d\Gamma(K),d\Gamma(L)]=d\Gamma([K,L])$; solving the resulting linear
ODE gives the actual matrix-exponential evolution.
Write

\[
U=e^{-ith_N},\quad u=U^\dagger e_i,\quad e=e_j,\quad
z=\langle u,e\rangle=U_{ij},\quad p=|z|^2.
\]

The inner product is conjugate-linear in its first argument.
The exact commutator is

\[
D_{ij}=4d\Gamma(K),\qquad
K=z|u\rangle\langle e|-\bar z|e\rangle\langle u|.
\]

With $q=\langle e,Fu\rangle$ and $r=\langle e,Su\rangle$, equation
(12) expands to

\[
C_{ij}(t)=16\left[
 4(\operatorname{Im}(zq))^2
 +2p\,S_{ii}S_{jj}-2\operatorname{Re}(z^2r^2)\right].
\tag{13}
\]

Here $\langle u,Su\rangle=S_{ii}$ because $S$ commutes with $h_N$.
All factors in (13) therefore refer to the actual finite Gibbs state.
At $\beta=0$ it reduces to $8p(1-p)$, fixing its normalization.
No replacement of the finite-temperature state by the identity is used.

## 3. Exact finite-path image formula

Put $L=N+1$ and $\theta_\ell=\pi\ell/L$.
The vectors
$\sqrt{2/L}\sin(i\theta_\ell)$, $1\le\ell\le N$,
are an orthonormal eigenbasis of $h_N$, with eigenvalues
$2g\cos\theta_\ell$.
The eigenvalue equation follows from the sine addition formula and the
zero boundary values at sites $0,L$; orthonormality follows from the
finite geometric sum for the corresponding exponentials.

Let $a(k)=\varphi(2g\cos k)$ be even and $2\pi$-periodic, with an
absolutely convergent Fourier series. Define

\[
\widehat a_r=\frac1{2\pi}\int_{-\pi}^{\pi}a(k)e^{irk}\,dk.
\]

Then

\[
\varphi(h_N)_{ij}
 =\sum_{m\in\mathbb Z}
  \left(\widehat a_{i-j+2mL}-\widehat a_{i+j+2mL}\right).
\tag{14}
\]

Indeed, Fourier expansion and the finite geometric sum give

\[
\sum_m\widehat a_{r+2mL}
 =\frac1{2L}\sum_{\ell=0}^{2L-1}
   a(\theta_\ell)e^{ir\theta_\ell}.
\]

Subtract this identity at $r=i-j$ and $r=i+j$.
The $\ell=0,L$ terms cancel. Pairing $\ell$ and $2L-\ell$ and using
evenness gives

\[
\frac1L\sum_{\ell=1}^{N}a(\theta_\ell)
 \left(\cos((i-j)\theta_\ell)-\cos((i+j)\theta_\ell)\right),
\]

which is exactly the sine-spectral formula for $\varphi(h_N)$.
The argument checks the sign and normalization in (14) directly.

We use (14) for the propagator and for
$F_Ne^{ith_N}$, $S_Ne^{ith_N}$, and $S_N$.
Their Fourier series converge absolutely by the strip estimate proved
next. No distributional Poisson summation is needed.

## 4. Explicit boundary estimates and thermal kernel decay

Choose

\[
\kappa=\min\left\{1,\operatorname{arsinh}\frac{\pi}{4\beta g}\right\},
\qquad \nu=2g\sinh\kappa.
\tag{15}
\]

For $|\operatorname{Im}k|\le\kappa$,
$|\operatorname{Im}(2\beta g\cos k)|\le\pi/2$.
Consequently

\[
\left|\frac1{1+e^{2\beta g\cos k}}\right|\le1.
\]

Indeed, the exponential has nonnegative real part, so the denominator
has modulus at least one.
Also $|\operatorname{Im}(\beta g\cos k)|\le\pi/4$ and
$|\cosh(x+iy)|^2=\sinh^2x+\cos^2y$, giving

\[
\left|\frac1{2\cosh(\beta g\cos k)}\right|\le\frac1{\sqrt2}\le1.
\]

Both functions are holomorphic on a neighborhood of the closed strip:
their possible poles require the corresponding imaginary arguments to
reach $\pi$ or $\pi/2$, respectively, strictly outside these bounds.
For either time sign,
$|e^{\pm i2gt\cos k}|\le e^{\nu|t|}$ on the strip.
The same bound holds for the unweighted propagator symbol.
Shifting a Fourier integral to the upper or lower strip edge, with
vertical sides canceling by periodicity, therefore proves

\[
|\widehat a_r(t)|\le e^{\nu|t|-\kappa|r|}.
\tag{16}
\]

For $N\ge12$, the choices (3) put both probes in $[N/4,N/2]$.
For any $i,j$ in this interval, summing the geometric series of all
non-main images in (14) gives

\[
|\varphi(h_N)_{ij}-\widehat a_{i-j}|
\le E_N(t):=
\frac{4e^{\nu|t|-\kappa N/2}}{1-e^{-2\kappa(N+1)}}.
\tag{17}
\]

For clarity, if $r=i-j$ and $s=i+j$, then $|r|\le N/4$ and
$N/2\le s\le N$. The two relevant sums are bounded by

\[
\sum_{m\ne0}e^{-\kappa|r+2mL|}
\le\frac{2e^{-\kappa(2L-|r|)}}{1-e^{-2\kappa L}},
\quad
\sum_me^{-\kappa|s+2mL|}
=\frac{e^{-\kappa s}+e^{-\kappa(2L-s)}}{1-e^{-2\kappa L}}.
\]

Each numerator is at most $2e^{-\kappa N/2}$.
This proves (17), including diagonal entries.

Set

\[
v_-=\frac v2,\qquad v_+=\frac{1+v}{2},\qquad
K_0=\frac{\beta g}{2(1-v_+)}
       +\frac{v_+}{(1-v_+)^2}.
\tag{18}
\]

Whenever $2g|t|/d\le v_+$, either infinite-volume thermal cross kernel
has the bound $K_0/d$.
To see this, write it as

\[
I_d(t)=\frac1{2\pi}\int_{-\pi}^{\pi}
 a(k)e^{i(dk+2gt\cos k)}\,dk,
\]

where $a(k)$ is either thermal symbol above. On the real line
$\|a\|_\infty\le1$ and $\|a'\|_\infty\le\beta g/2$.
The latter follows by differentiating the Fermi and hyperbolic-cosine
functions, whose energy derivatives have modulus at most $\beta/4$.
The phase satisfies

\[
|\Phi'|\ge d(1-v_+),\qquad |\Phi''|\le dv_+.
\]

Integration by parts has no boundary term: $d$ is an integer and the
amplitude and phase derivative are periodic.
It gives

\[
|I_d(t)|
\le\frac{\|a'\|_\infty}{d(1-v_+)}
 +\frac{\|a\|_\infty v_+}{d(1-v_+)^2}
\le\frac{K_0}{d}.
\tag{19}
\]

This is a uniform finite inequality, not a stationary-phase heuristic.
Combining it with (17) gives, for the finite-chain quantities in (13),

\[
|q|,|r|\le K_0/d+E_N(t),\qquad
|S_{ii}-s_0|,\ |S_{jj}-s_0|\le E_N(0).
\tag{20}
\]

Moreover
$[2\cosh(\beta g)]^{-1}\le s_0\le1/2$ and
$0\le S_{ii},S_{jj}\le1/2$, because $\|h_N\|\le2g$.
In particular $|S_{ii}S_{jj}-s_0^2|\le E_N(0)$.
Equation (13) now gives the useful relative estimate

\[
\left|\frac{C_{ij}(t)}{32s_0^2|U_{ij}(t)|^2}-1\right|
\le
\frac{E_N(0)+3(K_0/d+E_N(t))^2}{s_0^2},
\tag{21}
\]

whenever $U_{ij}(t)\ne0$.
Before division, the same inequality multiplied by
$32s_0^2|U_{ij}|^2$ is valid even at a zero.
Only absolute decay of the thermal cross kernels is required.

## 5. A self-contained uniform Debye estimate

The infinite-chain propagator coefficient is

\[
\frac1{2\pi}\int_{-\pi}^{\pi}
 e^{-i2gt\cos k}e^{idk}\,dk=(-i)^dJ_d(2gt).
\tag{22}
\]

This is the integer-order Bessel integral [2, equation 10.9.2].
The following proof establishes the uniform remainder needed here,
instead of importing a fixed-argument asymptotic.

For $0<w<1$ define

\[
b(w)=\sqrt{1-w^2},\qquad
\alpha(w)=\operatorname{arcosh}(1/w),\qquad
\psi(w)=b(w)-\alpha(w).
\]

Consider $w\in[v_-,v_+]$. Put

\[
b_*=\sqrt{1-v_+^2},\qquad c=\frac{2b_*}{\pi^2},
\]

\[
C_D=\frac1{\sqrt2}\left[
\frac1{32c^{5/2}}+
\frac5{192c^{7/2}}+
\frac8{e\pi^2b_*^{3/2}}\right].
\tag{23}
\]

### Uniform lemma

For every positive integer $d$ and every $w\in[v_-,v_+]$,

\[
J_d(dw)=
\frac{e^{d\psi(w)}}{\sqrt{2\pi d\,b(w)}}(1+\varepsilon_d(w)),
\qquad |\varepsilon_d(w)|\le C_D/d.
\tag{24}
\]

The displayed constant is deliberately nonoptimal but fully explicit.

### Proof

Start with

\[
J_d(dw)=\frac1{2\pi}\int_{-\pi}^{\pi}
       e^{i(dz-dw\sin z)}\,dz.
\]

Its integrand is entire and $2\pi$-periodic because $d$ is an integer.
Move the contour upward by $i\alpha(w)$; the two vertical integrals
cancel. The result is

\[
J_d(dw)=\frac{e^{d\psi(w)}}{2\pi}
\int_{-\pi}^{\pi}
 e^{db(w)(\cos x-1)} e^{id(x-\sin x)}\,dx.
\tag{25}
\]

The imaginary part of the last integrand is odd, so it integrates to
zero. Write the real integral as $I$ and compare it with
$G=\int_{\mathbb R}e^{-db(w)x^2/2}\,dx=\sqrt{2\pi/(db(w))}$.

For $|x|\le\pi$ the elementary Taylor inequalities give

\[
1-\cos x\ge2x^2/\pi^2,\quad
0\le\cos x-1+x^2/2\le x^4/24,\quad
|x-\sin x|\le |x|^3/6.
\]

Thus the common decaying envelope is $e^{-cdx^2}$.
The difference between the real exponential and its Gaussian is at most
$d x^4e^{-cdx^2}/24$; this uses
$e^q-1\le qe^q$ for $q\ge0$.
The oscillatory cosine differs from one by at most
$d^2x^6/72$.
Integrating these errors over the larger domain $\mathbb R$ gives

\[
\sqrt\pi\,d^{-3/2}
\left(\frac1{32c^{5/2}}+\frac5{192c^{7/2}}\right).
\tag{26}
\]

Here the Gaussian fourth and sixth moments are
$3\sqrt\pi/(4(cd)^{5/2})$ and
$15\sqrt\pi/(8(cd)^{7/2})$, respectively.
For the omitted Gaussian tail, splitting its exponent in two gives

\[
\int_{|x|>\pi}e^{-db(w)x^2/2}\,dx
\le2\sqrt{\frac{\pi}{b_*d}}\,
 e^{-b_*\pi^2d/4}
\le\frac{8\sqrt\pi}{e\pi^2b_*^{3/2}}d^{-3/2}.
\tag{27}
\]

The final inequality is $d e^{-ad}\le1/(ae)$ for $a>0$.
Combining (26)–(27) and dividing by $G$, using $b(w)\le1$,
proves (24) with exactly (23). ∎

This is the classical Debye leading term [3, equation 10.19.3].
The proof supplies its compact-interval uniformity and a concrete
remainder without invoking a derivative of an uncontrolled asymptotic.
For $d\ge2C_D$, it also proves positivity of $J_d(dw)$ throughout
the chosen compact interval.

## 6. Combining the actual finite-chain errors

Write $d=d_N$ and eventually $w_N=d^{1/4}/(4g)$.
For $|s|\le w_N$, put $t=t_N+s$ and

\[
w(t)=2gt/d=v+2gs/d.
\]

For all sufficiently large $d$, $w(t)\in[v_-,v_+]$.
One explicit sufficient condition is

\[
d\ge
D_0:=\max\{1,\,2C_D,\,v^{-4/3},\,(1-v)^{-4/3}\}.
\tag{28}
\]

It also makes the width clamp in (6) inactive.
Let

\[
I_-=\alpha(v_-)-b(v_-)>0,\qquad
m_d=\frac{e^{-dI_-}}{2\sqrt{2\pi d}},\qquad
E_N^*=E_N(t_N+w_N),
\]

\[
\eta_N=\frac{E_N^*}{m_d},\qquad
\vartheta_N=
\frac{E_N(0)+3(K_0/d+E_N^*)^2}{s_0^2}.
\tag{29}
\]

Since $\psi$ is increasing on $(0,1)$, (24) implies
$J_d(2gt)\ge m_d$ on the entire window.
Equations (14), (17), and (22) therefore give

\[
\left|\frac{U_{ij}(t)}{(-i)^dJ_d(2gt)}-1\right|\le\eta_N.
\tag{30}
\]

Now $d=O(\log N)$ and $t_N+w_N=O(\log N)$.
The numerator in $\eta_N$ is bounded by an exponential
$e^{-\kappa N/2+O(\log N)}$, whereas
$m_d=e^{-O(\log N)}/O(\sqrt{\log N})$.
Consequently $\eta_N$ is smaller than every inverse power of $N$,
and

\[
\vartheta_N=O(d^{-2})+e^{-\kappa N/2+O(\log N)}.
\tag{31}
\]

This explicitly resolves the relative finite-boundary error at a tiny
propagation amplitude. An absolute approximation alone would not have
been sufficient.

Eventually $\eta_N,\vartheta_N\le1/2$.
Equation (30) then proves $U_{ij}(t)\ne0$, and (21) proves
$C_N(t)>0$ on the complete window. The elementary logarithm bounds
$|\log(1+x)|\le2|x|$ for $|x|\le1/2$ and
$|\log|1+z||\le2|z|$ for $|z|\le1/2$ give

\[
\begin{aligned}
\log C_N(t)
&=2d\psi(w(t))-\log d+B(w(t))+R_N(t),\\
B(w)&=\log\frac{16s_0^2}{\pi b(w)},\\
\sup|R_N(t)|&\le
 \frac{4C_D}{d}+4\eta_N+2\vartheta_N.
\end{aligned}
\tag{32}
\]

Every term in this representation has now been derived from the actual
finite spin Hamiltonian and Gibbs state. None is a profile assumption.

## 7. Tangent fit, exact prefactor, and rounding

Direct differentiation gives

\[
\psi'(w)=\frac{b(w)}w,\qquad
\psi''(w)=-\frac1{b(w)w^2},\qquad
B'(w)=\frac{w}{1-w^2}.
\]

On $[v_-,v_+]$, admissible derivative bounds are

\[
M_2=\frac1{b_*v_-^2},\qquad
M_1=\frac{v_+}{b_*^2}.
\tag{33}
\]

Taylor's theorem and (32) give the explicit finite inequality

\[
\sup_{|s|\le w_N}
\left|\log\frac{C_N(t_N+s)}
                 {a_Ne^{\lambda(t_N+s)}}\right|
\le
\delta_N:=
\frac{4g^2M_2w_N^2}{d}
+\frac{2gM_1w_N}{d}
+\frac{4C_D}{d}
+4\eta_N+2\vartheta_N.
\tag{34}
\]

The factorization in (34) is exact:

\[
\lambda t_N=2db,\qquad
2d\psi(v)+B(v)-\log d
=\log a_N+\lambda t_N.
\]

For the specified width, (34) becomes

\[
\delta_N=
\frac{M_2}{4\sqrt d}
+\frac{M_1}{2d^{3/4}}
+\frac{4C_D}{d}
+4\eta_N+2\vartheta_N
=O(d^{-1/2}).
\tag{35}
\]

Exponentiating gives the actual uniform error bound
$e^{\delta_N}-1$, proving (9). This is the general tangent-window
mechanism with its model-specific uniform remainder fully discharged.

For rounding, eventually

\[
d=\left\lfloor\frac{L_N-\log L_N}{2\alpha}\right\rfloor,\qquad
q_N=L_N-\log L_N-2\alpha d\in[0,2\alpha).
\]

The exact identity

\[
Na_N=A_0\frac{L_N}{d}e^{q_N}
\tag{36}
\]

shows why the $-\log\log N$ correction is necessary.
Eventually
$L_N/(4\alpha)\le d\le L_N/(2\alpha)$:
the lower inequality follows from
$L_N-\log L_N-2\alpha\ge L_N/2$, true for all sufficiently large $N$,
and the upper follows from $L_N\ge1$.
Equation (36) proves (8).
Without the log-log correction one obtains an extra factor
$1/\log N$ in the prefactor.

Also $d/L_N\to1/(2\alpha)$, $d\to\infty$, and
$w_N/d\to0$, proving the interval assertions. Equations (32) or (34)
give, uniformly,

\[
\log C_N(t_N+s)
=2d(b-\alpha)-\log d+\log A_0+\lambda s+o(1).
\]

Division by $L_N$ proves (11). The inequalities
$0<\tanh\alpha<\alpha$ prove $0<\gamma<1$.
More precisely the center value has scale
$C_N(t_N)=\Theta(N^{-\gamma}(\log N)^{\gamma-1})$;
the window changes this by a subpower factor in $N$.
This completes the proof of every assertion of the theorem.

All “eventually” statements above have discharged hypotheses. For
example a finite cutoff may be chosen so that the clamps in (3) are
inactive, (28) holds, $\eta_N,\vartheta_N\le1/2$, and the displayed
rounding lower bound holds. Each condition follows from the proved
$d\sim(\log N)/(2\alpha)$ and the explicit bounds (29)–(31).
No lower bound on $T$ or on the desired rate, other than strict
positivity and being fixed as $N$ grows, is hidden in this cutoff.

## 8. The sharp width restriction for this construction

The concrete quarter-power width is not essential.
The same prefactor and fit hold for any $W_N\to\infty$ with
$gW_N=o(\sqrt{d_N})$. Replace $w_N$ by $W_N$ in (29) and (34);
the terms still tend to zero.

There is a matching necessity for this fixed-ray profile.
Consider any centered windows that remain in
$2gt/d\in[v_-,v_+]$, and suppose an arbitrary affine function of time
approximates $\log C_N(t)$ there with uniform error tending to zero.
The representation (32) is uniform on the whole compact ray interval:
use $t\le dv_+/(2g)$ in (29), and its remainder still tends to zero.

The second difference between the two endpoints and the center
annihilates every affine function. The second derivative of $\psi$ is
negative and bounded away from zero on this compact interval, whereas
$B''$ is bounded. Its main contribution has magnitude bounded below
by a positive constant times $g^2W_N^2/d$, while the contribution
of $B$ is $O(g^2W_N^2/d^2)$ and that of the uniform remainder is $o(1)$.
More explicitly, if $m_2=\min_{[v_-,v_+]}(-\psi'')>0$ and
$M_B=\max_{[v_-,v_+]}|B''|$, the magnitude is at least

\[
\left(\frac{8g^2m_2}{d}-\frac{4g^2M_B}{d^2}\right)W_N^2-o(1).
\]

A vanishing affine-fit error therefore forces

\[
g^2W_N^2/d_N\longrightarrow0.
\tag{37}
\]

In particular this construction does not provide a vanishing-relative-
error exponential fit on a fixed fraction of a logarithmic time.
The restriction follows from the proved uniform profile, without
differentiating its remainder. It is not a no-go theorem for arbitrary
Hamiltonians.

## 9. Why this is not extensive density scrambling

For any number-conserving quadratic dynamics, put
$p_{ij}=|U_{ij}|^2$. The rank-two matrix $K$ in Section 2 has only
two nonzero eigenvalues, $\pm i\sqrt{p_{ij}(1-p_{ij})}$.
Second quantization has eigenvalues obtained by occupations; occupying
both modes cancels them. Therefore

\[
\|D_{ij}\|^2=16p_{ij}(1-p_{ij}).
\]

For every positive semidefinite trace-one matrix $\sigma$,
Hilbert–Schmidt Cauchy–Schwarz gives

\[
0\le\operatorname{Tr}(\sqrt\sigma D^\dagger\sqrt\sigma D)
\le\|D\|^2.
\]

Positivity follows from the identity of this trace with
$\|\sigma^{1/4}D\sigma^{1/4}\|_{\rm HS}^2$.
For example, write the trace as
$\langle D\sqrt\sigma,\sqrt\sigma D\rangle_{\rm HS}$
and bound each Hilbert–Schmidt norm by $\|D\|$.
Unitarity then implies

\[
\sum_j C_{ij}(t)
\le16\left(1-\sum_jp_{ij}^2\right)\le16.
\tag{38}
\]

The spatial average for the selected Pauli-Z density probes is at most
$16/N$ at every time. The separate collective-density Lean development
already proves the weaker pointwise bound $C_{ij}\le16p_{ij}$ and
the same total-16 conclusion for arbitrary density matrices.
Neither (38) nor the present theorem asserts a bound over arbitrary
transverse spin probes, which have different Jordan–Wigner strings.

## 10. Provenance, comparison, and verification status

The finite Gaussian trace calculation is established free-fermion
machinery [1]. The Bessel integral and Debye profile are classical [2–3].
Prior work already analyzes integrable OTOC fronts and distinguishes
selected channels from collective operator growth [4–6].
The present purpose is to complete the specific simultaneous conditions:
fixed homogeneous interaction, actual positive-temperature Gibbs state,
logarithmic probe separation, inverse-$N$ absolute-time prefactor,
divergent but relatively narrow interval, and uniformly vanishing fit
error. It does not revise the MSS theorem under its own assumptions.

An earlier same-project written continuation [7] already proves a
homogeneous open-chain result by another probe choice:

| Feature | Boundary-X continuation [7] | Present bulk-Z proof |
|---|---|---|
| Source and target | Boundary $X_1$, even-index $X_m$ | Two bulk $Z$ probes, no parity restriction |
| Propagation quantity | Half-line Bessel-tail mass | One endpoint amplitude $J_d(2gt)^2$ |
| Gibbs treatment | Bounded thermal-unitary overlap with slow variation | Exact Gaussian trace and explicit limiting coefficient $32s_0^2$ |
| Prefactor | Defined from the exact center correlator | Explicit formula $A_0d^{-1}e^{-2\alpha d}$ |
| Finite boundaries | Duhamel tail estimate | Exact sine-spectrum image formula and strip bound |
| Analytic uniformity | Standard uniform Debye expansion plus tail analysis | Direct uniform Laplace remainder with constant (23) |

These are independent methods for closely related statements, not two
independent discoveries of a new general principle. The homogeneous
existence claim was already stated in [7] before this completion.
The present theorem and its full analytic assembly have not been
formalized in Lean or independently certified externally.

The accompanying numerical program checks the finite spectral/image
identities, actual small-system Gibbs correlators, the uniform Laplace
bound, and sampled convergence of the full finite-chain fit. Its
receipt distinguishes direct finite-matrix checks from analytic-profile
diagnostics. The theorem's proof does not depend on these tests.

### Primary sources

1. I. Klich, [Full Counting Statistics: An elementary derivation of
   Levitov's formula](https://arxiv.org/abs/cond-mat/0209642), finite
   trace identity (8) and the multi-exponential extension after (12).
   The present full-Fock hypotheses match that finite-dimensional setting.
2. NIST DLMF, [§10.9, equation 10.9.2](https://dlmf.nist.gov/10.9.E2).
   Its integer-order Bessel integral is used with positive integer $d$
   and real $2gt$; the contour argument in Section 5 supplies the
   additional uniform estimate.
3. NIST DLMF, [§10.19, equation 10.19.3](https://dlmf.nist.gov/10.19.E3),
   and [§10.20](https://dlmf.nist.gov/10.20). These identify the
   classical Debye and uniform large-order formulas. The proof here
   does not treat the fixed-$\alpha$ statement alone as a uniform theorem.
4. A. Lucas, [Operator size at finite temperature and Planckian bounds
   on quantum dynamics](https://arxiv.org/abs/1809.07769), Phys. Rev.
   Lett. 122, 216601 (2019), particularly the discussion of free
   theories and individual versus summed responses.
5. C.-J. Lin and O. I. Motrunich, [Out-of-time-ordered correlators in
   quantum Ising chain](https://arxiv.org/abs/1801.01636), Phys. Rev.
   B 97, 144304 (2018). Their distinction between fermion-local and
   fermion-nonlocal spin probes is relevant; a narrow fit ahead of the
   cone is not a broad Lyapunov-growth regime around the front.
6. V. Khemani, D. A. Huse, and A. Nahum,
   [Velocity-dependent Lyapunov exponents in many-body quantum,
   semiclassical, and classical chaos](https://arxiv.org/abs/1803.05902),
   Phys. Rev. B 98, 144304 (2018). Their moving-ray exponents and the
   fixed-distance time derivative here are different derivatives.
7. Same-project continuation,
   [A uniform XX chain with arbitrarily large selected-pair fitted
   rates](https://github.com/WillyNilsson/open-math-agents/blob/12bf658d843adbfbb728099a785c6bcf03f35841/physics/PC3084/extensions/2026-12-11/UNIFORM_CHAIN_THEOREM.md),
   commit 12bf658d843adbfbb728099a785c6bcf03f35841, read in full.
   This is a related written proof, not an external certification.
