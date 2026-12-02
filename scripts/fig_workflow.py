"""fig_workflow.py -- workflow scheme for Myanmar_A (Sagaing Fault moment budget).
Pure Matplotlib, all lines <= 0.8 pt. Writes fig_workflow.png/.pdf to $OUT (default .)."""
import os
import matplotlib as mpl
mpl.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, FancyArrowPatch

mpl.rcParams.update({"font.family": "DejaVu Sans", "font.size": 7.5,
                     "mathtext.fontset": "dejavusans", "pdf.fonttype": 42})
OUT = os.environ.get("OUT", ".")
W, H = 17.0, 11.6                      # canvas in cm
fig = plt.figure(figsize=(W / 2.54, H / 2.54))
ax = fig.add_axes([0, 0, 1, 1]); ax.set_xlim(0, W); ax.set_ylim(0, H); ax.axis("off")

lanes = [
    ("Open data", "#1f6fd1", "#e8f1fc", [
        ("ISC-GEM / ISC Bulletin", "hypocentres, magnitudes"),
        ("USGS ComCat", "1964–2026, M ≥ 4.5"),
        ("GCMT", "moment tensors, $M_0$"),
        ("GSRM v2.1 + slip rates", "geodetic loading"),
        ("GEM Active Faults", "fault traces, kinematics"),
        ("SRTM15+ v2.7", "15 arc-sec relief"),
    ]),
    ("Pre-processing", "#12a150", "#e7f6ed", [
        ("Merge and de-duplicate", "common event list"),
        ("Homogenise to $M_w$", "Eq. (1)"),
        ("Decluster", "mainshock catalogue"),
        ("Completeness $M_c(t)$", "max. curvature, bootstrap"),
        ("Assign to segments", "8 segments, 0.25° corridor"),
    ]),
    ("Analysis", "#f08a00", "#fff3e2", [
        ("Geodetic moment rate", r"$\dot{M}_0^{geo}=\mu L W \dot{s}$, Eq. (2)"),
        ("Seismic moment release", r"$\Sigma M_{0,i}$ per segment"),
        (r"Seismic coupling $\chi$", "Eq. (3)"),
        ("Monte Carlo uncertainty", "16th–84th percentiles"),
        (r"$b$-value, moving windows", "Aki ML, Eq. (4)"),
        ("Depth profiles", "density, moment, $b(z)$"),
        ("Residual moment deficit", "after the 2025 rupture"),
    ]),
    ("Outputs", "#d6281e", "#fdeceb", [
        ("Study-area map", "GMT 6.6"),
        ("Rupture history", "1839–2025"),
        ("Catalogue and $M_c$", "FMD per segment"),
        ("Moment-budget bars", "coupling per segment"),
        ("Time-series stack", "three epochs"),
        ("Depth profiles", "ribbons and bands"),
        ("2025 aftershocks", "Omori fit, $b$ profile"),
        ("Residual-deficit map", "GMT 6.6"),
    ]),
]

x0, gap, top, bot = 0.15, 0.55, 11.4, 1.25
lw = (W - 2 * x0 - 3 * gap) / 4
for k, (title, col, tint, items) in enumerate(lanes):
    x = x0 + k * (lw + gap)
    # lane background
    ax.add_patch(FancyBboxPatch((x, bot), lw, top - bot, boxstyle="round,pad=0,rounding_size=0.18",
                                fc=tint, ec=col, lw=0.6))
    # header
    ax.add_patch(FancyBboxPatch((x, top - 0.75), lw, 0.75, boxstyle="round,pad=0,rounding_size=0.18",
                                fc=col, ec=col, lw=0.6))
    ax.add_patch(Circle((x + 0.42, top - 0.375), 0.25, fc="white", ec="black", lw=0.6, zorder=3))
    ax.text(x + 0.42, top - 0.375, str(k + 1), ha="center", va="center", weight="bold", fontsize=8, zorder=4)
    ax.text(x + 0.78, top - 0.375, title, ha="left", va="center", color="white", weight="bold", fontsize=8.5)
    # item boxes, evenly spread in the lane
    n = len(items); bh = 0.88; step = 1.1
    block = (n - 1) * step + bh
    y = (top - 0.75 + bot) / 2 + block / 2 - bh
    for name, sub in items:
        ax.add_patch(FancyBboxPatch((x + 0.18, y), lw - 0.36, bh, boxstyle="round,pad=0,rounding_size=0.08",
                                    fc="white", ec="gray", lw=0.4, zorder=2))
        ax.add_patch(FancyBboxPatch((x + 0.18, y), 0.09, bh, boxstyle="square,pad=0",
                                    fc=col, ec="none", zorder=3))
        ax.text(x + 0.42, y + bh * 0.64, name, ha="left", va="center", weight="bold", fontsize=6.6, zorder=4)
        ax.text(x + 0.42, y + bh * 0.28, sub, ha="left", va="center", color="0.25", fontsize=6.2, zorder=4)
        y -= step
    # arrow to next lane
    if k < 3:
        xa, xb = x + lw + 0.04, x + lw + gap - 0.04
        ax.add_patch(FancyArrowPatch((xa, (top - 0.75 + bot) / 2), (xb, (top - 0.75 + bot) / 2),
                                     arrowstyle="-|>,head_length=3.5,head_width=2.2", lw=0.8,
                                     color="black", zorder=5))

ax.text(W / 2, 0.85, "Tools: Python 3 (NumPy, pandas, SciPy, ObsPy, Matplotlib) and GMT 6.6 / PyGMT; "
        "all inputs are open-access datasets.", ha="center", va="center", fontsize=7.3)
ax.text(W / 2, 0.42, "Source: author.", ha="center", va="center", fontsize=7.3)

for ext in ("png", "pdf"):
    fig.savefig(f"{OUT}/fig_workflow.{ext}", dpi=300)
print("ok")
