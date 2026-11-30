# Pairing and unpairing algebras in TPTP

These seven inputs were contributed by Chad E. Brown in 2009 from the TPS library. Their TPTP v10.0.0 headers say Unknown. The preserved TPS records describe earlier mathematical sources, including exercises and lemmas from Dana Scott's domain-theory notes. The results here concern the formulas as archived. [Original TPS records](https://github.com/theoremprover-museum/TPS/blob/b9dbdf05d5933853ebe56d6337096b73e5c0925c/src/library/distributed/gwff.lib#L2711)

| Input | TPS record | Proposed status | Certificate |
|---|---|---|---|
| ALG288^5 | PU-SETR-CTS | CounterSatisfiable | Countermodels.lean |
| ALG289^5 | PU-SETL-CTS | CounterSatisfiable | Countermodels.lean |
| ALG291^5 | PU-X238B | CounterSatisfiable | Countermodels.lean |
| ALG293^5 | PU-X239 | CounterSatisfiable | Countermodels.lean |
| ALG295^5 | PU-LEM8 | Theorem | PathProofs.lean |
| ALG296^5 | PU-LEM6 | Theorem | PathProofs.lean |
| ALG297^5 | PU-LEM7 | CounterSatisfiable | RootParameter.lean |

**The four continuity encodings.** Interpret the type as finite ordered binary trees. The leaf is zero, pairing makes a node, and each projection of zero gives zero. A predicate that contains a tree and is closed under its left child must contain zero, by induction on that tree. In the input's encoding of membership, zero can therefore always be witnessed by zero itself because its right projection is zero. Every encoded set contains zero. Choose the test predicate to contain every nonzero tree. Pairs satisfy it, so the left side of the displayed equivalence can be witnessed. The right side requires an encoded set to be contained in that predicate, which is impossible. ALG291 explicitly quantifies the operation parameters; its additional outer predicate can be the always-true predicate. Each of the four proof terms instantiates the full literal conjecture separately.

**The two valid path statements.** ALG296 says that following a binary path code from a given tree produces a unique value. The proof identifies the encoded relation on pairs with the least relation closed under the two path steps. The last step is unambiguous because pairing has distinct left and right tags and admits projections. The proof then applies the input's own induction on path codes. For ALG295, predicates closed under left projection all hit zero exactly when every start has an all-left path code whose result is zero. In one direction use the predicate of values reachable by all-left paths. In the other, carry membership in a given closed predicate along such a path. Every predicate used to instantiate higher-order quantification in these two proofs is definable from the problem's types and operations.

**The root parameter in ALG297.** The premise assumes that the bound variable s is generated from zero and pairing. The subtree relation starts at a separately declared constant t. Interpret the type as finite codes for trees with one extra element Ω satisfying pair(Ω, Ω) = Ω. Canonical codes exclude a second representation of that pair. The predicates and operations obey the input's pairing axioms. The predicate “different from Ω” contains zero and is closed under pairing of two of its members. Thus Ω is outside the generated part. Take s = zero, t = Ω and the empty path. Its value is Ω, contradicting the conclusion. The distinct symbols s and t already occur in the preserved PU-LEM7 record. [Source record](https://github.com/theoremprover-museum/TPS/blob/b9dbdf05d5933853ebe56d6337096b73e5c0925c/src/library/distributed/gwff.lib#L2812)

The full function and predicate domains give genuine models for the five counterexamples. The four finite-tree examples all have an infinite carrier consisting of finite objects. The fifth uses a countably infinite carrier of normalized descriptions.

The AI agent produced the models, proofs and checking code. Willy Nilsson coordinated the project. The TPS project and original mathematical authors retain credit for the statements. All original file notices have been preserved. The translations, proofs and documentation are offered under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

**A tested one-token amendment.** In ALG297 the single occurrence of `cP @ cZ @ t` in the path root can be changed to `cP @ cZ @ Xs`, where `Xs` is the quantified root assumed to be generated. With that substitution the formula is a theorem. The proof shows that both projections of a generated element are generated and carries this property along the encoded path. The `proposed-repair` directory derives the amended statement from the original input and checks it as a separate theorem. TPTP can preserve the original counterexample independently of any decision about adding the amended problem.
