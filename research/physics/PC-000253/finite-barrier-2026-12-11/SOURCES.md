# Sources and input provenance

## Registered problem

- Public problem page: <https://openrsi.foundation/openrsi-physics/#commons/p/PC-253>.
- Official catalog snapshot:
  <https://github.com/OpenRSI-Foundation/openrsi-physics/blob/ad3b4bbf2bda0bf6ddfcd244c38c269f23b724f5/data/commons_founding.json>.
  Compact metadata: ID `PC-000253`; title *Thermal self-correction of the
  three-dimensional gauge color code Hamiltonian*; tier `research_frontier`;
  catalog status `open`; verification `checker`.
- Registered package location:
  <https://huggingface.co/datasets/OpenPhysics-Bench/physics-commons-tasks/tree/main/tasks/PC-000253>.
  Access was authorized. The checker and record were used locally and are not
  copied into this public package. Source hashes are in the execution receipt.
- Current public issue screening used the exact-title GitHub query
  `repo:OpenRSI-Foundation/physics-commons is:issue "PC-253" in:title` and returned
  zero matching issues at the recorded investigation. This establishes only
  that search result, not scientific novelty or absence of all earlier work.

## Independent public incidence source

Lucas Daguerre and Isaac H. Kim, *Code switching revisited: Low-overhead magic
state preparation using color codes*, Phys. Rev. Research **7**, 023080 (2025),
arXiv:2410.07327v3:

- Abstract and version metadata: <https://arxiv.org/abs/2410.07327v3>.
- PDF: <https://arxiv.org/pdf/2410.07327v3>.
- Alternate current PDF endpoint (identified internally as v3):
  <https://arxiv.org/pdf/2410.07327>.
- DOI: <https://doi.org/10.1103/PhysRevResearch.7.023080>.
- Tables IV and V, PDF page 4, give 18 plaquettes and four cells. Figure 2 and
  the adjacent description give the qubit geometry. The text distinguishes
  all 18 plaquettes from the ten independent generators.

The paper was opened directly, independently of the registered checker.
Its Table V gives the qubit-to-cell membership coordinate array used in
`reproduce.py`. The geometric construction from that array generates all
18 faces and agrees with Table IV. An additional private comparison confirmed
that the resulting face set and cell list equal the checker inputs. No
restricted checker code was needed for the public reconstruction program.

The independent four-cube geometric description was also read in the qLDPC
project's own documentation:

<https://qldpc.readthedocs.io/_modules/qldpc/codes/quantum.html#TetrahedralCode>.

Its geometric description subdivides the tetrahedron into four cells using
vertices, edge centers, face centers and the tetrahedron center. The
reconstruction and minimax programs here are our own implementations, not
copies of the qLDPC code.

## Physical context

H. Bombin, *Single-shot fault-tolerant quantum error correction*, Phys. Rev. X
**5**, 031043 (2015), <https://arxiv.org/abs/1404.5504>.

Simon Burton, *Spectra of Gauge Code Hamiltonians*,
<https://arxiv.org/abs/1801.03243>.

These are context for gauge color codes and noncommuting gauge Hamiltonians.
Neither is used as an unproved premise for the finite path-and-cut
certificate. The general thermal-memory problem remains outside this result.
