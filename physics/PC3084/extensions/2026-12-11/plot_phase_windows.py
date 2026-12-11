#!/usr/bin/env python3
"""Illustrate the exact scalar formula proved in the phase-window extension.

This is a plot, not a proof or a many-body numerical simulation. Each odd n is
an active-chain separation; the total registered system size is exponentially
larger. Computation uses 60 decimal digits to avoid cancellation in log ratios.
"""
from pathlib import Path
import csv
import math
import mpmath as mp
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

mp.mp.dps = 60
ROOT = Path(__file__).resolve().parent
OUT = ROOT / "figures"
OUT.mkdir(exist_ok=True)
colors = ["#126b8a", "#398060", "#bf8037", "#954765"]
denominators = [4, 8, 16, 32]
ns = sorted({2 * (int(v) // 2) + 1 for v in np.logspace(2, 10, 161)})
rows = []
for d in denominators:
    theta = mp.pi / d
    rate = 8 * mp.cot(theta)
    for n in ns:
        delta = mp.mpf(n) ** (-mp.mpf(3) / 4)
        errors = []
        for sign in (-1, 1):
            shift = sign * delta
            log_ratio = 2 * n * (mp.log(mp.sin(theta + shift) / mp.sin(theta))
                                - mp.cot(theta) * shift)
            errors.append(abs(mp.expm1(log_ratio)))
        rows.append({"phase_pi_denominator": d, "active_separation_n": n,
                     "fitted_rate": float(rate),
                     "half_width": float(mp.mpf(n) ** (mp.mpf(1) / 4) / 4),
                     "maximum_relative_fit_error": float(max(errors))})
with (OUT / "phase_window_values.csv").open("w", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=list(rows[0]))
    writer.writeheader()
    writer.writerows(rows)

plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 11,
                     "axes.spines.top": False, "axes.spines.right": False,
                     "axes.labelcolor": "#25313b", "text.color": "#25313b",
                     "axes.titleweight": "semibold", "svg.fonttype": "none"})
fig, axes = plt.subplots(1, 2, figsize=(12.8, 5.2))
fig.patch.set_facecolor("#fafbfc")
for ax in axes:
    ax.set_facecolor("#fafbfc")
    ax.grid(alpha=0.16, color="#758392")
    ax.set_axisbelow(True)
phase = np.linspace(math.pi / 32, math.pi / 4, 500)
axes[0].plot(phase / math.pi, 8 / np.tan(phase), color="#596875", lw=1.8)
for d, color in zip(denominators, colors):
    theta = math.pi / d
    rate = 8 / math.tan(theta)
    axes[0].scatter([1/d], [rate], s=52, color=color, zorder=4)
    axes[0].annotate(f"{rate:.1f}", (1/d, rate), xytext=(7, 7),
                     textcoords="offset points", color=color, weight="semibold")
axes[0].set_xticks([1/32, 1/16, 1/8, 1/4],
                  [r"$\pi/32$", r"$\pi/16$", r"$\pi/8$", r"$\pi/4$"])
axes[0].set_xlim(0.02, 0.275)
axes[0].set_ylim(0, 94)
axes[0].set_xlabel(r"Fixed fitting phase $\theta$")
axes[0].set_ylabel(r"Fitted rate $\lambda = 8\cot\theta$")
axes[0].set_title("A. Larger rates at the same coupling bound", loc="left", pad=15)
axes[0].text(0.97, 0.88, "All hopping weights ≤ 4\nAll local commutator bounds ≤ 16",
             transform=axes[0].transAxes, ha="right", va="top", fontsize=10,
             bbox={"facecolor":"white", "edgecolor":"#dce2e8", "pad":9})

for d, color in zip(denominators, colors):
    selection = [r for r in rows if r["phase_pi_denominator"] == d]
    axes[1].loglog([r["active_separation_n"] for r in selection],
                   [r["maximum_relative_fit_error"] for r in selection],
                   color=color, lw=2, label=rf"$\theta=\pi/{d}$")
axes[1].set_xlabel(r"Active-chain separation $n$ (odd)")
axes[1].set_ylabel("Maximum relative exponential-fit error")
axes[1].set_title("B. The larger rates converge more slowly", loc="left", pad=15)
axes[1].legend(frameon=False, loc="lower left", ncol=2, fontsize=10)
axes[1].set_xlim(100, 1.15e10)
axes[1].set_ylim(1e-5, 1.2)
axes[1].text(0.97, 0.97, r"Half-width: $n^{1/4}/4$", ha="right", va="top",
             transform=axes[1].transAxes, fontsize=10)
fig.text(0.06, 0.045,
         "Exact scalar formula: C(t) = 4 sin(4t/n)^(2n).  The total system size N grows exponentially in n.\n"
         "Each phase is fixed before taking the large-N limit. These curves illustrate the theorem; they are not its proof.",
         fontsize=10, color="#52606b", va="bottom")
fig.subplots_adjust(left=0.075, right=0.97, bottom=0.24, top=0.88, wspace=0.30)
fig.savefig(OUT / "phase_windows.png", dpi=180, facecolor=fig.get_facecolor())
fig.savefig(OUT / "phase_windows.svg", facecolor=fig.get_facecolor())
print(f"Wrote {len(rows)} exact-formula evaluations and two figure formats.")
