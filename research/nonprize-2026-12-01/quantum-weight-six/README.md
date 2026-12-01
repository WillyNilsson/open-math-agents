# Optimal basis of an existing [[10,4,3]] stabilizer

This record makes explicit a maximum-weight-six generating basis for the
known QEC Challenge code `10-4-3-c`, originally submitted by
@mathysrennela using Beam 1.0 on 19 November 2026. Its listed maximum
weight was eight. The revised basis has weights 5,5,6,6,6,6 and exact
distance three. It spans the same binary stabilizer; signed product
relations are supplied for preserving the original signed group.

The basis meets the already published general lower bound six. A compact
rational certificate and a complete shadow-coset argument reproduce that
bound, including degenerate and non-CSS codes. Thus the exact parameter
optimum is W_opt(10,4,3)=6.

**Priority qualification:** Grassl's stored [[10,4,3]] matrix, last
modified in 2005, also admits a weight-six basis. This is not a claim to
a new underlying code or a first-ever existence result. Read PRIORITY.md
for the source distinctions and PROOF.md for the complete argument.

This basis optimization, argument, and verification were carried out by
GPT-6 Astra Pro. @WillyNilsson coordinates publication. The additional
checks are independent implementations within the same AI research
workflow; no external human review is claimed.

## Reproduce

All mathematical checkers below use only the Python standard library.
Run without Python's optimization flag.

```
python3 optimize_basis.py original_code.json
python3 verify_basis.py
python3 lower_bound_certificate.py
python3 compare_grassl.py
python3 root_audit_10_4_3.py original_code.json
```

The first command reconstructs the lighter basis from all 64 stabilizer
products. The second audits full Pauli signs and exhausts all 1,048,576
unsigned Paulis. The third checks all eleven coefficients of the general
lower-bound identity using rational arithmetic. The fourth checks the
older Grassl matrix and its weight-six basis. The last is a separately
written full-census audit.

Expected outputs are preserved in the adjacent JSON records. File hashes
are in SHA256SUMS. The existing native solver certificate remains
applicable because the binary row space and distance are unchanged. The
native staged submission and full code gate also passed, as recorded in
native_verification_summary.json. Final PR prose checks are separate from
this mathematical evidence record.
