# Independent audit of the conventional-radion continuation

11 December 2026. Performed by the measurement-branch research agent against `RADION_COMPLETION_AUDIT.md`, `verify_radion_completion.py`, and the supplied text of the Khoury–Muntz–Padilla paper. This is a separate derivation and code review, not external peer review or a proof-assistant certificate.

## Finding

No factor, sign, dimensional, interval-coverage, or physical-scope error was found in the principal conditional conclusions. The verifier ran successfully and produced 149 accepted cells, the open density-threshold enclosure `(382.94, 384)`, and the reported mass/Hubble ratio. The conclusions apply to the stated one-variable potential and conventional reduction; they do not complete PC109.

One wording precision was communicated to the author: the root certificate proves exactly one stationary point **within the displayed small bracket**, with positive energy and curvature. It does not by itself prove global uniqueness of every positive-energy local minimum. This distinction does not affect the global finite-density bound, which does not assume uniqueness of the maximum of its density function.

## Independently checked normalizations

- Multiplying `R5 = RJ - 2 L^(-1) box_J L` by the measure `L sqrt(-g_J)` leaves only a boundary derivative besides `L RJ`. Weyl rescaling therefore gives the stated kinetic term and `phi = sqrt(3/2) M4 log(L/Lref)`; the scalar is healthy in this conventional sector.
- For circumference `L`, the real-scalar winding determinant gives `-3 C(mL)/(4 pi^2 L^4)`. A five-dimensional Dirac determinant has the opposite sign and a factor four. Two scalars and one Dirac field thus give precisely `B = 3/(2 pi^2)` with the stated relative coefficients.
- Dimensional regularization of one real scalar gives `-m^5 Gamma(-5/2)/(2 (4 pi)^(5/2)) = m^5/(120 pi^2)`. The two-scalar/one-Dirac local threshold and its dimensionless contribution `(1 - 2 r^5)/(90 x)` follow. The arbitrary finite cosmological counterterm remains a separate parameter, as the note explicitly states.
- Imposing `a = cg m^3/(B M5^3)` and `M4^2 = M5^3 x0/m` gives `m^2 = a B M4^2/(cg x0)` and `V0/M4^4 = a^2 B^3 v0/cg^2`. The potential amplitude is therefore not independent once these assumptions and the Planck scale are imposed.
- At a stationary point, the second derivative with respect to the canonical field gives `m_phi^2 = 2 F x0^2 v''(x0)/(3 M4^2)`. Dividing by `Hvac^2 = F v0/(3 M4^2)` yields the reported factor two in the squared mass/Hubble ratio.
- Brane matter with fixed Jordan mass has `A_m = b^(-1/2)`, `beta^2 = 1/6`, relative scalar force `2 beta^2 = 1/3`, and linear unscreened PPN `gamma = 1/2`. The note correctly makes the observational consequence conditional on the specified matter coupling and unscreened, linear response.
- For fixed conserved Einstein-frame density, differentiation of `rho sqrt(x0/x)` gives the stationarity function `q(x) = 2 x^(3/2) v'(x)/sqrt(x0)`. Holding a different density convention fixed would change this operation; the note explicitly avoids that ambiguity.

## Global certificate and its actual logical strength

The small-argument proof uses a decreasing positive sequence multiplying geometric weights. The corresponding mean winding number is at most `1/(1-exp(-x))`. Its integral gives `F6(r x)/F6(x) >= exp(-(r-1)x)/r`, with the direction of both inequalities correct. The value at `x=105` establishes negativity of `v'` on the entire lower half-line.

For large arguments, `F6(x) <= P(x) exp(-x)/(1-exp(-x))`. The logarithmic derivative of `x^3 P(x)` is at most `6/x`, while that of the exponential/geometric factor is less than `-1`. The resulting upper bound decreases for `x>6`, and the check at `x=120` establishes negativity of `v'` on the entire upper half-line. Thus the finite interval coverage is sufficient for a global statement about the written function.

The omitted winding bounds were checked term by term. For `n>=2`, the coefficients of `C`, `C'`, `C''`, and `F6` are respectively bounded using `n^(-3)<=1/8`, `n^(-2)<=1/4`, `n^(-1)<=1/2`, and `P(ny)/n^5 <= P(y)/n^2`. The script's prefactors are conservative and consistent with these bounds. Its symmetric derivative tails and signed `F6(y)-2F6(ry)` tail enclosure include the actual omitted terms.

All arguments used in the interval calculation lie in the declared `[105,122]` tail domain. The adaptive cells use dyadic endpoints with maximum depth bounded well below the precision at which the endpoints are represented and converted. Every accepted cell passes a strict whole-interval upper bound; both children replace every unresolved cell. Therefore no gap in `[105,120]` is introduced. The lower bound uses one exact decimal test point and does not rely on locating a unique maximum.

The resulting statement is precisely that no homogeneous stationary point of this effective potential exists once `rho >= 384 V0`. It does not prove that the local radius dynamically runs away inside a finite object. Gradients, boundaries, and gravitational response are absent from this one-variable minimization. The note expressly preserves this distinction and also distinguishes the global mathematical function from any ultraviolet-valid EFT domain.

## Separation of the two physical theories

For the ordinary radion, an allowed bulk vacuum shift contributes `delta Lambda5 Lref^2/L`. Differentiating a stationary branch eliminates its implicit radius derivative and leaves strictly positive vacuum sensitivity. This is a local branch result conditional on nondegeneracy and does not purport to fix a renormalized cosmological constant.

The supplied projectable-lapse paper imposes lapse dependence on the compact coordinate, and its product ansatz does not provide the unconstrained local radius field used by the conventional reduction. The manuscript appropriately limits this observation to that ansatz and does not claim to classify every constrained scalar mode. Its comparison of `U/L - U'` with conventional stationarity `L U' = 2 U` correctly identifies distinct variational problems. Combining their cancellation rule with the conventional scalar action would require a new derivation.

These distinctions are material: neither the free winding construction nor a verified local minimum removes the uncomputed positive gravitational coefficient, the allowed local counterterm, the radion coupling issue, or the need to identify a complete physical theory.
