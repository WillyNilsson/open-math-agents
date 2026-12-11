# Reproduce the exact affinity range and centered Gibbs results

The toolchain is Lean 4.35.0 and Mathlib commit `56a005855ea17e0b0958f73ec801ae140b0a1679`. Use the committed aggregate workflow or the following commands from a checkout of the publication commit recorded in `PUBLICATION.json`.

```bash
bash research/physics/verification-2026-12-11/install_runtime.sh /tmp/physics-proof-runtime
python3 research/physics/verification-2026-12-11/verify_published.py \
  --repository-root "$PWD" \
  --runtime-root /tmp/physics-proof-runtime \
  --output "$PWD/physics-verification-output"
```

The installer verifies the Lean distribution checksum and pins the exact Mathlib revision. The aggregate validates all 133 frozen inputs before running its 20 stages. The existing 15 stages are preserved, followed by scalar affinity range, actual atomic realization, joined exact faithful-state range, centered/spectral affinity, and the independent scalar Chernoff endpoint inequality. Each new component rebuilds all of its own modules and generates an exhaustive `#print axioms` audit.

The scalar range and Chernoff packages produce `verified/lib/lean`; the other three new components produce `build/lib/lean`. The aggregate uses those exact output directories and never substitutes development objects from beside a source file. Each component rejects incomplete audits, source changes, unexpected axioms, and compiler warnings. Fresh receipts, logs, source and object hashes are retained in the output directory.

The new modules and every named declaration are listed in the component receipts. A successful aggregate run must have `passed: true`, all 20 stages successful, and an empty `source_drift` list. The local receipts are historical evidence from the development environment. The hosted receipt identifies a clean rebuild of the exact published source.

The exhaustive audit concerns all named declarations in these proof modules. It does not formalize external scientific interpretation, literary priority, written sharpness examples, the trace-distance corollary, or any separate all-orders Chernoff manuscript. Those scopes are reported explicitly in their respective documents.
