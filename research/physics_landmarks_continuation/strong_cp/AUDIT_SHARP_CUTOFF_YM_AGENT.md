# Independent AI audit of the sharp Skellam cutoff argument

Date: 11 December 2026. Reviewer: the separate ChatGPT agent investigating the Yang–Mills branch. This is an internal mathematical audit, not human peer review.

## Verdict

I found no fatal gap in the theorem as stated for a fixed positive limiting cutoff slope, or uniformly over compact slope intervals bounded away from zero. The sharp leading coefficient, worst-angle maximization, parity sign and logarithmic critical window are consistent.

## Steps checked

1. The exponential tilt makes the mean exactly the integer `m=K+1`; its centered Fourier exponent is `v(cos u-1)+i m(sin u-u)`, with `v=x sqrt(1+c_x^2)`. The Gaussian majorant after scaling is independent of the slope on a compact positive interval. This justifies the uniform local central-limit asymptotic and the fixed-displacement ratios.
2. The tilted mass upper bound holds for every integer displacement, whereas the mass at the mean has a uniform positive lower bound of order `v^(-1/2)`. Their quotient gives a summable geometric domination for the full tail. This is sufficient to strengthen the fixed-displacement result to uniform convergence of the Fourier tail over all angles.
3. The omitted symmetric tail's leading expression has modulus bounded by the stated envelope in `d=1+cos theta`. The logarithmic derivative is at most `-x+r/(1-r)^2`, uniformly negative eventually because the limiting slope interval excludes zero. Therefore the envelope is maximized at theta=pi, where the real part reaches its modulus. The additive tail remainder stays negligible after division by `F_x`, because `1/F_x(theta)<=exp(2x)` and the leading amplitude at pi is uniformly bounded below relative to `p_x(m)exp(2x)`.
4. Since the relative truncation error is minus the omitted tail divided by `F_x`, its sign at pi is `(-1)^(m+1)=(-1)^K`. Thus an odd cutoff K in the subcritical regime eventually produces a negative truncated Fourier value.
5. The critical expansion has error `O((log x)^2/x)`. With `m-c_*x=-(log x)/(2t_*)+s_x`, the `x^(-1/2)` prefactor cancels exactly, giving `A_* exp(-t_* s_x)(1+o(1))`. The note appropriately retains integer rounding and does not present its asymptotic threshold as a certified finite-x rounding prescription.
6. Probability renormalization changes the relative error by the missing mass divided by `1-missing_mass`. The missing mass is `O(p_x(m))`, smaller than the main uniform error by a factor of order `exp(-2x)`, so the same leading asymptotic survives even when the main error itself tends to zero.

Independent 70-digit evaluation confirms the displayed numerical constants:

- `c_* = 2.23342306374644159516...`
- `t_* = 1.54340463841820844795...`
- `A_* = 0.42026385296890922279...`
- `1/(2t_*) = 0.32395911451480137480...`

A small presentation improvement would be to state explicitly before equation (9) that the fixed-j ratio is uniform on the compact c interval and equals `r(c_x)^j(1+o(1))`; this already follows from the uniform Fourier argument and is not a missing mathematical hypothesis.

The proof is limited to the specified Skellam/dilute-instanton characteristic function. No full QCD or strong-CP mechanism follows from this audit.
