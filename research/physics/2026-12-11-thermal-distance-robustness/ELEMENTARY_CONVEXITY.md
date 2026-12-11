# An elementary convexity proof for the fourth-moment kernel

**Status:** complete written argument; not part of the frozen Lean development. This appendix gives two elementary routes, independent of the Brownian representation. The first uses only four differentiations and standard hyperbolic inequalities and is the suggested next formalization target.

Project direction: Willy Nilsson. Mathematics and code: ChatGPT.

## Statement

Define

\[
h(y)=\frac{1-\operatorname{sech}\sqrt y}{y}\quad(y>0),
\qquad h(0)=\frac12.
\]

Then `h` is continuous and convex on `[0,infinity)`, and strictly convex on `(0,infinity)`.

For `x>0`, put `y=x^2`, `C=cosh x`, `S=sinh x`, and `g(x)=1-sech x`. Differentiation gives

\[
h''(x^2)=\frac{x^2g''(x)-5xg'(x)+8g(x)}{4x^6}
=\frac{F(x)}{4x^6\cosh^3x},
\]

where

\[
F(x)=8(C^3-C^2)-5xSC-x^2C^2+2x^2.
\tag{1}
\]

Thus the precise prefactor is `4*x^6*cosh(x)^3`, and proving `F>=0` suffices.

## Route 1: a finite derivative proof

Four differentiations of (1), with `S^2=C^2-1`, give

\[
\begin{aligned}
F^{(4)}(x)={}&-8x^2(S^2+C^2)-144xSC\\
&+480S^2C-168S^2+168C^3-168C^2.
\end{aligned}
\tag{2}
\]

An independent equivalent form, useful for checking the constants, is

\[
F^{(4)}(x)
=162\cosh(3x)+6\cosh x
-(168+8x^2)\cosh(2x)-72x\sinh(2x).
\tag{3}
\]

For `x>=0`, the elementary inequalities

\[
C\ge1,\qquad 0\le x\le S,\qquad x^2\le2(C-1)
\tag{4}
\]

follow successively from `cosh x>=1`, the derivative of `sinh x-x`, and the derivative of `2(cosh x-1)-x^2`.

Apply (4) only to the negative terms in (2). All multipliers have the required nonnegative signs. Then

\[
\begin{aligned}
F^{(4)}(x)
&\ge -16(C-1)(S^2+C^2)-144S^2C\\
&\qquad+480S^2C-168S^2+168C^3-168C^2\\
&=(C-1)(472C^2+168C-152)\\
&\ge0.
\end{aligned}
\tag{5}
\]

The last polynomial is at least `472+168-152=488` for `C>=1`. Direct substitution shows

\[
F(0)=F'(0)=F''(0)=F'''(0)=0.
\]

Consequently, four applications of the fact that a nonnegative derivative implies a nondecreasing function show `F'''`, `F''`, `F'`, and finally `F` are all nonnegative on `[0,infinity)`. In fact, (5) is strictly positive for `x>0`, so `F(x)>0` for `x>0`. The formula above proves `h''(y)>0` for `y>0`.

There is also a quantitative check on the constants. Equations (4)-(5) imply

\[
F^{(4)}(x)\ge488(C-1)\ge244x^2.
\]

Four integrations from zero yield

\[
F(x)\ge\frac{61}{90}x^6,
\qquad
h''(y)\ge\frac{61}{360}\operatorname{sech}^3\sqrt y
\quad(y>0).
\tag{6}
\]

No probability, infinite product, or global power-series comparison is required for this route.

## Route 2: an independent positive-series proof

The standard double- and triple-angle identities transform (1) into

\[
F(x)=2\cosh(3x)+6\cosh x-4\cosh(2x)-4
-\frac{5x}{2}\sinh(2x)-\frac{x^2}{2}\cosh(2x)
+\frac{3x^2}{2}.
\tag{7}
\]

The hyperbolic power series are absolutely convergent for every real `x`, so their finite linear combination and index shifts are valid. The constant term is `2+6-4-4=0`. Before the separate term `3*x^2/2` is included, the coefficient of `x^2`, multiplied by `2!`, is `18+6-27=-3`; adding that separate term contributes `+3`, giving zero. For integers `n>=2`, the coefficient of `x^(2n)`, multiplied by `(2n)!`, is

\[
a_n=2\,9^n+6-4^{n-1}P(n),
\qquad P(n)=2n^2+9n+16.
\tag{8}
\]

At `n=2`, `a_2=162+6-4*42=0`. At `n=3`, `a_3=1458+6-16*61=488>0`.

For every integer `n>=3`,

\[
2\,9^n\ge4^{n-1}P(n).
\tag{9}
\]

Indeed, its base case is `1458>=976`. For the induction step use

\[
9P(n)-4P(n+1)=10n^2+29n+36>0.
\]

Multiplying (9) by `9` therefore proves the corresponding inequality at `n+1`. In particular `a_n>0` for all `n>=3`, and

\[
F(x)=\sum_{n=3}^{\infty}a_n\frac{x^{2n}}{(2n)!}
\ge488\frac{x^6}{6!}=\frac{61}{90}x^6.
\]

This independently recovers (6), including its leading constant.

## Extension to zero and scaling

Since

\[
\lim_{x\to0}\frac{\cosh x-1}{x^2}=\frac12,
\]

we have

\[
\lim_{y\downarrow0}h(y)
=\lim_{x\downarrow0}\frac{\cosh x-1}{x^2\cosh x}=\frac12.
\]

Thus the declared value at zero is the continuous extension. Convexity on the closed half-line follows by taking limits in the convexity inequality on the positive half-line. For a local consistency check,

\[
h(y)=\frac12-\frac5{24}y+\frac{61}{720}y^2+O(y^3),
\]

so `h''(0)=61/360` for its smooth extension.

For `c>0`, define

\[
h_c(y)=\frac{1-\operatorname{sech}(c\sqrt y)}{y},
\qquad h_c(0)=\frac{c^2}{2}.
\]

Then `h_c(y)=c^2*h(c^2*y)`, which preserves convexity. If `c=0`, `h_c` is identically zero. This covers `c=abs(beta)/2`, including `beta=0`, for the written fourth-moment theorem.

## Formalization implication

The finite derivative route reduces the next scalar Lean target to the derivative identities (1)-(2), the standard inequalities (4), a polynomial factorization, and repeated derivative monotonicity on the nonnegative half-line. The continuous endpoint should be handled separately from the formula containing division by `y`. The Brownian proof in the research review remains valid and unchanged.
