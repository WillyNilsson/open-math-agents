# Verification status

Previous explicit qutrit block and potential modules passed the full private workflow [48828821004](https://github.com/WillyNilsson/Physics-challenge-solution/actions/runs/48828821004) at commit 73f2c0bd661150e5f7b82e91fc2612d4f85f4f5f. Audit: 389 declarations, only propext, Classical.choice and Quot.sound. This verifies the actual block and integer identities, not the entire physical/control theorem.

The new rare-gauge script ran independently in a local container. It passed 16 exact residue sizes, five exact modular gauge sizes, 20 thermal-state norm checks and 30 coherent observer simulations. Numerical thermal/control calculations are diagnostic only. The analytic proofs are independent of these examples.

The initial new Lean workflow 48910334062 failed due to a tactic syntax/cast ambiguity, diagonal-adjoint lemma name, finite sum proof application, and an already-closed field simplification. Corrected source at 18f96aa3347fe30e789da9b84da68b66e7511825 is copied in lean/. Corrected private workflow [48911121469](https://github.com/WillyNilsson/Physics-challenge-solution/actions/runs/48911121469) was in progress at publication; no completed audit asserted for these new modules. The extracted public project has not separately undergone CI. The physical gauge, Schatten-norm proofs and quantitative synthesis argument remain written mathematics; the new Lean modules target the unique residue, actual exceptional matrix support, finite hybrid/product error and box collision identities.

## Update: completed 409-declaration audit

The corrected private workflow [48980397527](https://github.com/WillyNilsson/Physics-challenge-solution/actions/runs/48980397527) at 1a2eb6234173b116cfcc0912a70453d349dbcb22 passed clean compilation, axiom audit and independent finite checks. The audit found 409 distinct names, all with permitted axioms. The corrected RareCharge, RareGate, ObserverBudget and ControlProductBudget sources are copied below in lean/. The actual physical trace-norm resource argument and constructive control synthesis remain written proofs.
