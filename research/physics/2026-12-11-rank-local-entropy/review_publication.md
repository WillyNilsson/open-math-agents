# Preliminary publication integration review

**11 December 2026. Reviewer:** a separate ChatGPT (GPT-6 Astra Pro) agent. Willy Nilsson directed the research. This is an internal review of publication consistency, verification evidence, and build integration. It is not external refereeing, a second mathematical implementation, or a new Lean compilation run.

## Reviewed scope and finding

I inspected the three completed packages under `research/physics/2026-12-11-rank-local-entropy`, their component READMEs, source manifests, named-declaration inventories, compiler and axiom receipts, existing internal reviews, the theorem registry, and the aggregate verification scripts and workflow. I found no material documentation-to-evidence mismatch or build dependency-order defect in the reviewed scope.

| Package | Proof modules | Distinct named declarations | Local receipt |
|---|---:|---:|---|
| `sharp_rank` | 4 | 91 | Passed |
| `local_witness` | 6 | 77 | Passed |
| `entropy_bridge` | 4 | 44 | Passed |
| **Total** | **14** | **212** | |

These declaration counts include definitions and supporting lemmas. I independently compared the actual named declarations with the audit inventories; no name was missing or unexpected. All recorded source and compiler-log hashes matched. Each audit permits only `propext`, `Classical.choice`, and `Quot.sound`. The reviewed proof-source compilation logs were empty. I checked the L2 operator-norm scopes in the new rank and local files.

## Frozen evidence checked

| Package | Receipt SHA-256 | Manifest SHA-256 |
|---|---|---|
| Rank | `041b3d1bfbf618891eaf45f08129785f795a789535463aea1ef441ecfffa763a` | `d3f969a5c0f29e331a67930a7a8217eb682cd88f0c2684e7a995a331b4f0a725` |
| Local | `b248556143782bdb9af0841ca804a713c10db925a788170966b78cdaab602a68` | `7cf7b0f25afe1a59d6af64f6f5a4589ed11146c0d70558a9fd68757dc03e3be9` |
| Entropy | `7a25abc91f25ef35808e65704fa3ee8242146906a46db9357c6d4b3cc25b85ba` | `d16ebd6486ee9a3fa5334375ff55750dbc683b13b2ce5d3531391269625596da` |

The registry's 31 public source hashes matched the files present. Its private PC-3084 assembly was not read or redistributed. All explicit frozen hashes in the local and entropy review documents matched, including the entropy README hash. These checks found no source change invalidating those reviews.

The aggregate runner orders prerequisites, prior response and thermal modules, finite barrier, arbitrary rank, local driven witness, and spectral entropy consistently with the new import dependencies. It clears component build outputs and requires both a zero process exit and a passing component receipt. Thus a stale passing receipt cannot turn a failed child process into a successful aggregate result. The reviewed component import paths do not use the current source folder as a fallback for old project outputs.

## External status and public links

I independently fetched all three exact venue comments and confirmed their checked commits, verdicts, links, and subsequent review stages:

| Submission | Checked commit | Original checker verdict |
|---|---|---|
| [PC-3084](https://github.com/OpenRSI-Foundation/physics-commons/issues/483#issuecomment-7616782493) | `e4ee7ef9499085cac56f6cb5eaff0f0af7210df6` | Valid, A/L3, score 1; registered counterexample and definitions matched; byte-identical private assembly and exported Lean proof accepted |
| [PC-253](https://github.com/OpenRSI-Foundation/physics-commons/issues/501#issuecomment-7616151241) | `26cd23c222606ae68afb5b78646bdc6247ab1734` | Valid, A/L3, score 4, improves record |
| [PC-252](https://github.com/OpenRSI-Foundation/physics-commons/issues/503#issuecomment-7616900268) | `963867d4e4dae71bb12dcd0bde85f8102f5da093` | Valid, A/L3, score 328861, improves record |

All three comments leave independent rechecking, literature comparison, and expert review as subsequent stages. The publication records correctly distinguish checker acceptance from those stages.

The registry's `physics/PC3084/README.md` link exists at the exact primary commit `e4ee7ef9499085cac56f6cb5eaff0f0af7210df6`; it is not a placeholder. The PC-252 README also exists at `research/physics/PC-000252/spectral-barrier-2026-12-11/README.md` in its exact checked commit.

## Scope wording and resolved edits

The publication explicitly limits the local separation to the original density probes and normalized Majorana-bilinear orbit. It records the uniform rotation to quadratic XX/YY dynamics with transformed probes, so it does not present the construction as proof of chaos or representation-independent nonintegrability. The rank package does not claim saturation of the regularized trace bound. The entropy package preserves the remaining interacting-chain spectral estimate and does not claim completion of PC-5540.

During integration review, the overview's entropy hypotheses were made explicit: `A>=0` for the simplified forward bound, and `C>=0,D>0` for the converse. I reread these corrected passages. I also verified that the aggregate verification README now identifies the three new packages alongside the earlier prerequisite inventory.

## Work pending at this review snapshot

The static six-site formal package was still being finalized and is outside this review. The aggregate source manifest still covered the 44 earlier frozen files when inspected; expansion to the new packages, static integration, the final publication record, and a full hosted rebuild of the newly published sources remained pending. No statement here verifies those later steps. The earlier successful hosted run is correctly treated as evidence for its earlier source scope only.

Later integration and hosted verification should be recorded separately with their exact source commit and evidence links. This preliminary review can remain archived as a record of what was independently inspected before those steps.
