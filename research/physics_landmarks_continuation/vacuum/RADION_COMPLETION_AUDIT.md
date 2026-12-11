# PC109: conventional-radion completion and a global finite-density obstruction

**Date:** 11 December 2026. **Status:** new, conditional diagnostics of the supplied potential; the cosmological-constant problem remains open. **External submission:** none. **Novelty:** not established. **Verification:** analytic derivations and numerical interval arithmetic with explicit winding-tail bounds; no proof assistant.

This note closes several concrete gaps in the earlier two-threshold exploration. A healthy conventional five-dimensional reduction does give the assumed Einstein-frame powers and fixes the radion kinetic term. An explicit free matter sector gives the two winding thresholds. Those successes also expose three substantial problems: an extremely light, gravitationally coupled radion; loss of every homogeneous density-dependent local minimum above a small, precisely bounded density ratio; and unprotected local vacuum counterterms. The projectable-lapse proposal is a distinct constrained theory, so these conventional-radion results cannot be combined with its cancellation rule without deriving a common action.

## 1. Exact potential being audited

Let the physical circle circumference be \(L>0\), the reference circumference \(L_{\rm ref}>0\), and \(m>0\). Define

\[
C(x)=\sum_{n\ge1}\frac{e^{-nx}}{n^5}
\left(1+nx+\frac{n^2x^2}{3}\right),\qquad x=mL.
\]

The earlier exploration assumed the Jordan-frame vacuum energy

\[
U_J(L)=\frac{A}{L^7}+\frac{B}{L^4}[2C(rmL)-C(mL)],\qquad A,B>0,
\]

and hence

\[
V_E=Fv(x),\quad F=B L_{\rm ref}^2m^6>0,\qquad
v(x)=\frac{a}{x^9}+\frac{2C(rx)-C(x)}{x^6},\qquad a=\frac{Am^3}{B}.
\]

The exact decimal inputs are

\[
a=10^{-40},\qquad
r=1.00649800458406713214808965898563177187581488.
\]

The accompanying checker certifies exactly one stationary point within the following bracket; that point is a positive local minimum:

\[
109.69660929507235604539<x_0<109.69660929507235604540.
\]

Point estimates, evaluated independently with eight windings, are

\[
v_0=6.3601243494822431322\ldots\times10^{-60},\qquad
v''_0=3.3035584520933019856\ldots\times10^{-59}.
\]

All statements below about this numerical model use precisely these inputs. The potential is an assumption about the low-energy theory, including its omitted counterterms, rather than a prediction of a complete quantum-gravity model.

## 2. What a conventional five-dimensional EFT really derives

Consider ordinary Einstein gravity and positive-kinetic matter on a circle. In the scalar zero-mode sector, take a dimensionless coordinate \(y\sim y+1\) and

\[
ds_5^2=g^J_{\mu\nu}(x)dx^\mu dx^\nu+L(x)^2dy^2.
\]

The graviphoton is set to zero for this reduction. With

\[
S_5\supset\frac{M_5^3}{2}\int d^4x\,dy\sqrt{-G}\,R_5,
\qquad b=\frac{L}{L_{\rm ref}},\qquad M_4^2=M_5^3L_{\rm ref},
\]

the curvature identity \(R_5=R_J-2L^{-1}\Box_J L\) leaves, after the boundary term,

\[
S_J\supset\frac{M_4^2}{2}\int\sqrt{-g_J}\,bR_J.
\]

Thus the Jordan scalar-tensor theory has Brans–Dicke parameter zero, not a freely adjustable radion normalization. The Weyl transformation \(g^E_{\mu\nu}=b g^J_{\mu\nu}\) gives

\[
S_E=\int\sqrt{-g_E}\left[
\frac{M_4^2}{2}R_E-\frac{3M_4^2}{4}(\partial\log b)^2
-b^{-2}U_J(L)\right].
\]

The canonically normalized radion is therefore healthy:

\[
\boxed{\phi=\sqrt{\frac32}M_4\log\frac{L}{L_{\rm ref}}.}
\]

This derives the two extra inverse powers of \(L\) in the Einstein-frame potential. It does not derive \(A>0\), remove a bulk cosmological term, or justify neglecting additional local operators.

### An explicit healthy winding sector

Two real scalars \(s_1,s_2\) of mass \(m\), with conventional kinetic terms, and one five-dimensional Dirac fermion of mass \(rm\), all periodic, suffice. Their free Lagrangian can be written as

\[
\mathcal L_{\rm thr}=-\frac12\sum_{i=1}^{2}
[(\nabla s_i)^2+m^2s_i^2]
+\bar\psi(i\slashed D-rm)\psi.
\]

A real scalar contributes \(-\kappa C(mL)/L^4\), where \(\kappa=3/(4\pi^2)\); a five-dimensional Dirac fermion has four physical fermionic degrees of freedom and contributes \(+4\kappa C(rmL)/L^4\). Consequently

\[
U_{\rm winding}=\frac{3}{2\pi^2L^4}[2C(rmL)-C(mL)],
\qquad B=\frac{3}{2\pi^2}.
\]

This is a genuine free-field realization of the relative signs and weights. Massive Casimir stabilization has longstanding prior art [R1]. Mass protection and the local vacuum contribution require separate treatment.

A massless graviton, one massless Abelian vector, and two massless Dirac fermions have respectively \(5+3\) bosonic and \(8\) fermionic physical polarizations. Their free periodic determinants balance. This is a count, not a symmetry argument or a calculation of the interacting residual.

### The positive \(L^{-7}\) term remains uncomputed

Gravity permits a contribution \(A=c_g/M_5^3\) by dimensional analysis. The value and sign of \(c_g\) are not obtained by the polarization count. Explicit scalar and gauge two-loop stabilization models exist, but their couplings generate different powers, such as \(g_5^2/L^5\), and do not supply this gravitational coefficient [R2]. Adding those interactions changes the potential being tested.

For the explicit winding sector and \(c_g=1\), the chosen \(a\) would require

\[
\frac{m}{M_5}=(aB)^{1/3}
=2.4770256543\ldots\times10^{-14}.
\]

Small masses are consistent EFT parameters; scalar mass stability under threshold corrections still needs a mechanism. No such mechanism has been established here.

There is also a normalization constraint often hidden by writing \(F\) as an independent amplitude. If \(L_{\rm ref}=L_0=x_0/m\), \(A=c_g/M_5^3\), and \(M_4^2=M_5^3L_0\), then

\[
m^2=\frac{aB M_4^2}{c_gx_0},\qquad
\boxed{\frac{V_0}{M_4^4}=\frac{a^2B^3v_0}{c_g^2}.}
\]

For the present \(a,r,B\) and illustrative \(c_g=1\), this is \(2.2327502559\ldots\times10^{-142}\). Once the stated five-dimensional origin and Planck scale are imposed, the vacuum amplitude is not an additional independent dial. This number is an illustration, not a prediction, because \(c_g\) remains unknown.

## 3. The radion mass and its ordinary-matter coupling are fixed

Since \(dx/d\phi=\sqrt{2/3}\,x/M_4\), at the minimum

\[
m_\phi^2=\frac{2F x_0^2v''_0}{3M_4^2},\qquad
H_{\rm vac}^2=\frac{Fv_0}{3M_4^2}.
\]

The overall amplitude cancels:

\[
\boxed{\frac{m_\phi}{H_{\rm vac}}=
\sqrt{\frac{2x_0^2v''_0}{v_0}}
=353.5626627331849\ldots.}
\]

The interval enclosure is \(353.5626627331849027\ldots<m_\phi/H_{\rm vac}<353.5626627331849065\ldots\). Thus matching this vacuum to a cosmological dark-energy scale would leave a cosmologically light radion, rather than a scalar heavy enough to decouple from local gravity.

For matter confined to an ordinary minimally coupled brane, a fixed Jordan-frame particle mass gives

\[
-m_J\int ds_J=-m_J\int A_m(\phi)ds_E,\qquad
A_m=b^{-1/2}=e^{-\phi/(\sqrt6M_4)}.
\]

The dimensionless scalar coupling is

\[
\beta=M_4\frac{d\log A_m}{d\phi}=-\frac1{\sqrt6}.
\]

For an unscreened linear source at distances much shorter than \(m_\phi^{-1}\), scalar exchange supplies \(2\beta^2=1/3\) of the Einstein spin-two Newtonian force. The corresponding Jordan-frame PPN parameter is

\[
\gamma=\frac{1-2\beta^2}{1+2\beta^2}=\frac12.
\]

Cassini measured \(\gamma=1+(2.1\pm2.3)\times10^{-5}\) [R3]. The minimal model therefore fails this test **if its local response remains unscreened and linear**. Different matter couplings, an added radion stabilizer, or a separately established screening mechanism could change that conclusion; none follows from the present potential.

The vacuum maximum occurs numerically at \(x\simeq113.6023522119\), a canonical distance \(\Delta\phi/M_4\simeq0.0428486231\) from the minimum. Weak-object linear perturbations scale as \(\lvert\delta\phi\rvert/M_4=O(\lvert\beta\rvert\Phi)\), with \(\Phi\) the gravitational potential. A weak field can remain close to the vacuum in field space even when the object's local density greatly exceeds the homogeneous critical density below. High density alone is not evidence that a finite body crosses the barrier.

## 4. A global bound on density-dependent stationary points

Set \(L_{\rm ref}=L_0\), so the matter coupling is \(A_m(x)=\sqrt{x_0/x}\) and \(A_m(x_0)=1\). Let \(\rho\ge0\) denote **conserved Einstein-frame rest-mass density held fixed when differentiating the effective potential**. The matter energy is \(\rho A_m\), rather than a second independently fixed density convention. Then

\[
V_{\rm eff}(x;\rho)=Fv(x)+\rho\sqrt{\frac{x_0}{x}}.
\]

Writing \(\eta=\rho/F\), stationarity requires

\[
\eta=q(x),\qquad
q(x)=\frac{2x^{3/2}}{\sqrt{x_0}}v'(x).
\]

Define the mathematical threshold

\[
\frac{\rho_{\rm crit}}{V_0}
=\max_{x>0}\frac{q(x)}{v_0}.
\]

**Certified conclusion for the specified potential:**

\[
\boxed{382.94<\frac{\rho_{\rm crit}}{V_0}<384.}
\]

In particular,

\[
\boxed{\rho\ge384V_0\ \Longrightarrow
\frac{\partial V_{\rm eff}}{\partial x}<0\quad\hbox{for every }x>0.}
\]

There is no homogeneous stationary point at those densities. The model does not develop a high-density local minimum of the conventional chameleon type. For the written potential, its homogeneous potential-energy descent points toward increasing \(L\); the effective potential tends to zero as \(L\to\infty\).

This statement does **not** prove dynamical decompactification inside a finite object. Its field equation also includes gradients, boundary conditions, gravity, and time evolution. Nor does extrapolating the displayed potential to arbitrarily small \(L\) establish control of its ultraviolet completion. The global mathematical statement concerns this specified function; any physical EFT use must remain within its regime of validity.

### Proof that the positive derivative has compact support

Introduce

\[
F_6(x)=6C(x)-xC'(x)
=\sum_{n\ge1}\frac{e^{-nx}}{n^5}P(nx),\qquad
P(u)=6+6u+\frac73u^2+\frac13u^3.
\]

Then

\[
v'(x)=-\frac{9a}{x^{10}}+
\frac{F_6(x)-2F_6(rx)}{x^7}.
\]

**Small \(x\).** At fixed \(x>0\), the positive coefficients

\[
a_n(x)=\frac{P(nx)}{n^5}
=\frac6{n^5}+\frac{6x}{n^4}+\frac{7x^2}{3n^3}+\frac{x^3}{3n^2}
\]

decrease with \(n\). Since \(P'>0\),

\[
-\frac{F_6'(x)}{F_6(x)}
\le \frac{\sum n a_n(x)e^{-nx}}{\sum a_n(x)e^{-nx}}
\le\frac1{1-e^{-x}}.
\]

The second inequality follows because multiplying geometric weights by a decreasing positive sequence cannot increase the mean of the increasing variable \(n\). Equivalently, its covariance with that sequence is nonpositive, as shown by a paired double sum.

Integrating from \(x\) to \(rx\) gives

\[
\frac{F_6(rx)}{F_6(x)}\ge
\frac{e^x-1}{e^{rx}-1}
\ge\frac{e^{-(r-1)x}}r.
\]

The last step follows from the concavity of \(1-e^{-x}\). At \(x=105\),

\[
\frac2r e^{-105(r-1)}
=1.0043893206385333\ldots>1.
\]

Hence \(F_6(x)-2F_6(rx)<0\), and therefore \(v'(x)<0\), for every \(0<x\le105\).

**Large \(x\).** Since \(P(nx)/n^5\le P(x)\),

\[
F_6(x)\le\frac{P(x)e^{-x}}{1-e^{-x}}.
\]

The function \(x^3P(x)e^{-x}/(1-e^{-x})\) decreases for \(x>6\): the logarithmic derivative of its polynomial factor is at most \(6/x\), while that of its exponential factor is less than \(-1\). At \(x=120\),

\[
\frac{120^3P(120)e^{-120}}{(1-e^{-120})9a}
=0.0898514875822551\ldots<1.
\]

Dropping the negative \(-2F_6(rx)\) term now proves \(v'(x)<0\) for all \(x\ge120\). All positive values of \(q\) therefore lie in \([105,120]\).

### Certified bound on the remaining compact interval

For every argument \(y\in[105,122]\), the omitted \(n\ge2\) terms satisfy

\[
0<\operatorname{tail}F_6(y)
\le\frac{P(y)e^{-2y}}{4(1-e^{-y})}<10^{-80}.
\]

The checker similarly bounds the omitted terms in \(C,C',C''\). It evaluates the first winding with directed interval arithmetic and retains the entire tail in a signed enclosure. Adaptive bisection covers \([105,120]\) with 149 accepted cells, each having the whole image \(q(x)/v_0<384\). The largest accepted upper endpoint is approximately \(383.988117\). No assumption about a unique maximum is needed.

Evaluation at the exact decimal point \(x=110.59006969\) certifies \(q(x)/v_0>382.94\). This proves both threshold bounds. An independent point calculation locates the apparent maximum at

\[
x\simeq110.5900696916313,\qquad
\frac{q(x)}{v_0}\simeq382.9467078044519.
\]

The latter many-digit value is a numerical diagnostic, not the global interval certificate. Its canonical displacement from the vacuum minimum is approximately \(0.0099349361M_4\).

## 5. The ordinary radion does not remove local vacuum thresholds

Ordinary five-dimensional covariance permits a bulk cosmological coefficient \(\Lambda_5\). A renormalization shift changes the potentials by

\[
\Delta U_J=\Delta\Lambda_5L,\qquad
\Delta V_E=\Delta\Lambda_5\frac{L_{\rm ref}^2}{L}.
\]

On any nondegenerate stationary branch, the envelope theorem gives

\[
\boxed{\frac{dV_{\min}}{d(\Delta\Lambda_5)}
=\frac{L_{\rm ref}^2}{L_{\min}}>0.}
\]

The implicit change in \(L_{\min}\) drops out because the potential derivative vanishes there. Thus continuous radius readjustment does not cancel even an infinitesimal allowed local vacuum shift in this theory. A brane tension similarly contributes \(\Delta T(L_{\rm ref}/L)^2\).

For the explicit two-scalar/one-Dirac sector above, dimensional regularization gives, before a finite cosmological counterterm,

\[
\Delta\Lambda_5
=\frac{2m^5-4(rm)^5}{120\pi^2}
=\frac{m^5(1-2r^5)}{60\pi^2}.
\]

The scalar coefficient follows directly from

\[
-\frac12\frac{m^5}{(4\pi)^{5/2}}\Gamma(-5/2)
=\frac{m^5}{120\pi^2};
\]

the same zero-winding coefficient appears in the heat-kernel calculation of [R4, Eq. (6.12)]. With \(B=3/(2\pi^2)\), this produces

\[
\Delta v(x)=\frac{1-2r^5}{90x}.
\]

At the original toy minimum,

\[
\frac{\Delta v(x_0)}{v_0}
=-1.697409518985\ldots\times10^{55}.
\]

This is **not** an absolute prediction for a renormalized cosmological constant: its counterterm is an allowed independent parameter. It shows the scale of a concrete threshold contribution that the assumed potential omitted. Choosing a subtraction or counterterm to remove it at one parameter point does not protect the residual against subsequent threshold changes. A symmetry or constraint capable of doing so must be specified and checked in the same model. None has been derived here.

## 6. Why the projectable-lapse proposal is a separate branch

Khoury, Muntz, and Padilla enforce projectability, \(\partial_\mu N=0\), through the preferred foliation; their covariant construction and constraint appear in Section V of [R4]. For its product zero-mode ansatz, \(L=\oint N(y)dy\) cannot be promoted to the unconstrained local field \(L(x)\) used in Section 2. This observation does not classify every scalar mode of their full constrained theory.

Their residual vacuum source is proportional to \(U/L-U'\) [R4, Eq. (6.17)], so extensive local terms \(U\propto L\) cancel, while winding terms survive. Ordinary-radion stationarity instead gives \(LU'=2U\). At that stationary point, \(U-LU'=-U\); the two variational problems cannot be interchanged. No curvature-sign claim follows here without fixing the complete field equations and conventions.

Their paper also identifies a quadratic healthy-spectrum condition and leaves further gravitational/constraint-loop control open. The next step in that branch must derive its full scalar constraints and finite quantum action. Importing the conventional radion while retaining its projectability cancellation would change the theory without justification.

## 7. Research decision and reproduction

The ordinary-circle calculation supplies a healthy radion and an explicit winding sector, but it does not produce a protected small cosmological constant. Its minimal matter coupling gives an unscreened-force problem; the specified potential supplies no high-density homogeneous chameleon minimum beyond the certified threshold; and its local vacuum sensitivity is nonzero exactly.

The useful next direction is therefore to choose one complete theory and derive its constraints, propagating spectrum, and threshold matching together. For the conventional theory, an additional stabilization/protection mechanism must be displayed and its effects on the potential and matter coupling recalculated. For the projectable theory, the local scalar degree of freedom and its effective equations must first be derived rather than presumed. Repeatedly fitting the same assumed one-variable potential would not resolve either gap.

To reproduce the new results:

```bash
python verify_radion_completion.py
```

The script requires Python 3 and `mpmath`; it ran successfully with `mpmath 1.3.0`. It writes `radion_completion_results.json`. Its interval claims assume correct implementation of `mpmath.iv`, and the point estimates are reported separately. Every omitted winding has an explicit analytic bound. The global density proof combines analytic inequalities outside a compact interval with interval coverage inside it.

### Primary references

- **[R1]** Eduardo Ponton and Erich Poppitz, *Casimir Energy and Radius Stabilization in Five and Six Dimensional Orbifolds*, JHEP 06 (2001) 019, [hep-ph/0105021](https://arxiv.org/abs/hep-ph/0105021). Used as prior art for massive Casimir stabilization.
- **[R2]** Gero von Gersdorff and Arthur Hebecker, *Radius Stabilization by Two-Loop Casimir Energy*, Nucl. Phys. B720 (2005) 211–227, [hep-th/0504002](https://arxiv.org/abs/hep-th/0504002). Full primary paper checked for the scalar/gauge two-loop models and their powers of the radius.
- **[R3]** B. Bertotti, L. Iess, and P. Tortora, *A test of general relativity using radio links with the Cassini spacecraft*, Nature 425 (2003) 374–376, [doi:10.1038/nature01997](https://www.nature.com/articles/nature01997). Primary reported PPN measurement.
- **[R4]** Justin Khoury, Benjamin Muntz, and Antonio Padilla, *A Lapse in the Cosmological Constant Problem with Bulk Dynamics*, submitted 12 August 2026, [arXiv:2608.12460](https://arxiv.org/abs/2608.12460), [primary PDF](https://arxiv.org/pdf/2608.12460). Sections V–VII and the cited equations were checked against the full paper.

The supplied PC109 exploration and its prior interval audit define the starting candidate. The reduction and bounds in this note are independent calculations; no claim of first publication or of an accepted Physics Commons solution is made.
