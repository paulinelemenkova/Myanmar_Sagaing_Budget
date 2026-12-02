"""prep_rest.py -- tables for fig_depth_profiles, fig_aftershocks_2025 and fig_deficit_map (Myanmar_A).
Inputs (open data, fetched by fetch_isc_mt.py): isc_crust.txt, isc_aft.txt (ISC Bulletin via FDSN),
mt.txt (USGS ComCat moment-tensor products, M>=6); budget.txt (prep_budget.py); segments.txt.
Writes plain-text tables into ./tab/ ."""
import os, math, datetime as dt
import numpy as np
from scipy.optimize import minimize

rng = np.random.default_rng(11)
os.makedirs("tab", exist_ok=True)
tr = np.array([(16.0, 96.75), (16.5, 96.6), (17.5, 96.5), (19.0, 96.25), (20.5, 96.05), (22.0, 95.95),
               (23.5, 96.0), (24.3, 96.2), (25.0, 96.6), (25.7, 97.1), (26.5, 97.5)])
lon_at = lambda la: np.interp(la, tr[:, 0], tr[:, 1])
m0 = lambda mw: 10 ** (1.5 * np.asarray(mw) + 9.1)

def to_mw(m, t):
    t = t.lower()
    if t.startswith("mw"): return m
    if t.startswith("mb") and 3.5 <= m <= 6.2: return 0.85 * m + 1.03       # Scordilis (2006)
    if t.startswith("ms") and 3.0 <= m <= 6.1: return 0.67 * m + 2.07
    if t.startswith("ms") and 6.2 <= m <= 8.2: return 0.99 * m + 0.08
    return m                                                                 # ML, MLv, Mjma kept as proxies

def read_isc(fn):
    out = []
    for l in open(fn):
        if l.startswith("#") or not l.strip(): continue
        x = l.split("|")
        if not x[10]: continue
        out.append((dt.datetime.fromisoformat(x[1]), float(x[2]), float(x[3]), float(x[4]),
                    round(to_mw(float(x[10]), x[9]), 1)))
    return out

def bvalue(m, mc):
    mm = m[m >= mc - 1e-6]
    return math.log10(math.e) / (mm.mean() - (mc - 0.05)), len(mm)

# =============== depth profiles (ISC, free-depth crustal events, 0.5 deg corridor) ===============
groups = [("Bago-Pyu", 16.6, 19.1), ("Nay Pyi Taw-Meiktila", 19.1, 21.9),
          ("Sagaing-Tawma-In Daw", 21.9, 24.25), ("Mawlu-northern splays", 24.25, 26.8)]
FIXED = {0.0, 1.0, 10.0, 33.0, 35.0}                       # default / fixed depths removed
crust = read_isc("isc_crust.txt")
zz = np.arange(0, 45.01, 0.5); allz = []
with open("tab/depth_stats.txt", "w") as st:
    for k, (nm, a, b) in enumerate(groups):
        ev = np.array([(e[3], e[4]) for e in crust if a <= e[1] < b and abs(e[2] - lon_at(e[1])) <= 0.5
                       and e[3] not in FIXED and e[3] <= 45])
        z, mw = ev[:, 0], ev[:, 1]; allz.append(z)
        h = 2.0                                                # Gaussian kernel bandwidth (km)
        dens = np.exp(-0.5 * ((zz[:, None] - z[None, :]) / h) ** 2).sum(1) / (len(z) * h * math.sqrt(2 * math.pi))
        np.savetxt(f"tab/dens_{k}.txt", np.c_[zz, dens * 100], fmt="%.1f %.4f")           # % per km
        cen = np.arange(1.25, 45, 2.5)
        hist = np.histogram(z, bins=np.arange(0, 45.01, 2.5))[0] / (len(z) * 2.5) * 100
        np.savetxt(f"tab/hist_{k}.txt", np.c_[cen, hist], fmt="%.2f %.4f")
        o = np.argsort(z); cm = np.cumsum(m0(mw[o])) / m0(mw).sum()
        np.savetxt(f"tab/cmom_{k}.txt", np.r_[[[0, 0]], np.c_[z[o], cm], [[45, 1]]], fmt="%.2f %.4f")
        boots = np.array([np.sort(rng.choice(z, len(z))) for _ in range(1000)])
        cdfs = np.array([np.searchsorted(bz, zz, side="right") / len(z) for bz in boots])
        p = np.percentile(cdfs, [16, 50, 84], axis=0)
        np.savetxt(f"tab/cdf_{k}.txt", np.c_[zz, p.T], fmt="%.1f %.4f %.4f %.4f")
        d10 = np.percentile(np.percentile(boots, 10, axis=1), [16, 50, 84])
        d90 = np.percentile(np.percentile(boots, 90, axis=1), [16, 50, 84])
        st.write(f"{k} {len(z)} {d10[0]:.1f} {d10[1]:.1f} {d10[2]:.1f} {d90[0]:.1f} {d90[1]:.1f} {d90[2]:.1f}\n")
        print(f"{nm:22s} N={len(z):4d} D10={d10[1]:.1f} [{d10[0]:.1f}-{d10[2]:.1f}] D90={d90[1]:.1f} [{d90[0]:.1f}-{d90[2]:.1f}]")
za = np.concatenate(allz)
np.savetxt("tab/cdf_all.txt", np.c_[zz, np.searchsorted(np.sort(za), zz, side="right") / len(za)], fmt="%.1f %.4f")

# =============== 2025 aftershocks (ISC) ===============
T0 = dt.datetime(2025, 3, 28, 6, 20, 52)
aft = [e for e in read_isc("isc_aft.txt") if (e[0] - T0).total_seconds() > 60]
A = np.array([((e[0] - T0).total_seconds() / 86400, e[1], e[2], e[4]) for e in aft])
A = A[(np.abs(A[:, 2] - lon_at(A[:, 1])) <= 0.5) & (A[:, 1] >= 17.8) & (A[:, 1] <= 23.2)]
np.savetxt("tab/aft.txt", A[np.argsort(A[:, 3])][:, [2, 1, 0, 3]], fmt="%.4f %.4f %.4f %.1f")
print("aftershocks within 0.5 deg:", len(A), "last day", A[:, 0].max().round(1))
# Mc by b-value stability (Cao & Gao 2002): first Mc whose b lies within the Shi-Bolt error of the
# mean b over the next 0.5 units
mcs = np.round(np.arange(2.5, 4.61, 0.1), 1); bs = []
for mc in mcs:
    mm = A[A[:, 3] >= mc - 1e-6, 3]; b, n = bvalue(A[:, 3], mc)
    sb = 2.3 * b * b * math.sqrt(((mm - mm.mean()) ** 2).sum() / (n * (n - 1)))
    bs.append((b, sb, n))
bs = np.array(bs); MC = None
for i in range(len(mcs) - 5):
    if abs(bs[i:i + 6, 0].mean() - bs[i, 0]) <= bs[i, 1]: MC = mcs[i]; break
MC = MC if MC is not None else 4.0
bA, nA = bvalue(A[:, 3], MC)
print("Mc (MBS)", MC, "b", round(bA, 2), "N", nA)
# modified Omori law, maximum likelihood (Ogata, 1983), events M >= Mc, t >= 0.01 d
ts, T = 0.01, A[:, 0].max()
t = np.sort(A[A[:, 3] >= MC - 1e-6, 0]); t = t[t >= ts]
def nll(q, t=t):
    K, c, p = math.exp(q[0]), math.exp(q[1]), q[2]
    I = K * (math.log(T + c) - math.log(ts + c)) if abs(p - 1) < 1e-6 else \
        K * ((T + c) ** (1 - p) - (ts + c) ** (1 - p)) / (1 - p)
    return -np.sum(math.log(K) - p * np.log(t + c)) + I
fit = minimize(nll, [math.log(30), math.log(0.05), 1.0], method="Nelder-Mead", options={"maxiter": 8000})
K, c, p = math.exp(fit.x[0]), math.exp(fit.x[1]), fit.x[2]
pb = []
for _ in range(200):
    tb = np.sort(rng.choice(t, len(t)))
    f = minimize(lambda q: nll(q, tb), fit.x, method="Nelder-Mead", options={"maxiter": 4000})
    pb.append((math.exp(f.x[0]), math.exp(f.x[1]), f.x[2]))
pb = np.array(pb); sd = pb.std(0)
print(f"Omori K={K:.1f}+-{sd[0]:.1f} c={c:.3f}+-{sd[1]:.3f} p={p:.2f}+-{sd[2]:.2f} N={len(t)}")
edges = np.logspace(math.log10(ts), math.log10(T), 22)
n, _ = np.histogram(t, edges); mid = np.sqrt(edges[1:] * edges[:-1]); w = np.diff(edges)
ok = n > 0
np.savetxt("tab/omori_obs.txt", np.c_[mid[ok], n[ok] / w[ok], np.sqrt(n[ok]) / w[ok]], fmt="%.5f %.5f %.5f")
tt = np.logspace(math.log10(ts), math.log10(T), 200)
np.savetxt("tab/omori_fit.txt", np.c_[tt, K / (tt + c) ** p], fmt="%.5f %.5f")
open("tab/omori_par.txt", "w").write(f"{K:.0f} {sd[0]:.0f} {c:.3f} {sd[1]:.3f} {p:.2f} {sd[2]:.2f} {len(t)} {MC:.1f} {bA:.2f} {nA} {T:.0f}\n")
# along-rupture b profile: sliding windows of 60 events (M >= Mc) sorted by latitude, step 10, 500 bootstraps
S = A[A[:, 3] >= MC - 1e-6]; S = S[np.argsort(S[:, 1])]
NW, ST = 60, 10; prof = []
for i in range(0, len(S) - NW + 1, ST):
    blk = S[i:i + NW]
    bb = [bvalue(rng.choice(blk[:, 3], NW), MC)[0] for _ in range(500)]
    prof.append((np.median(blk[:, 1]), *np.percentile(bb, [16, 50, 84])))
prof = np.array(prof)
np.savetxt("tab/bprof.txt", prof[:, [0, 2]], fmt="%.3f %.3f")
np.savetxt("tab/bprof_band.txt", np.r_[prof[:, [1, 0]], prof[::-1][:, [3, 0]]], fmt="%.3f %.3f")
print("b profile windows", len(prof), "b range", prof[:, 2].min().round(2), prof[:, 2].max().round(2))

# =============== residual-deficit strips along the trace ===============
seg = [l.split() for l in open("segments.txt") if l.strip() and not l.startswith("#")]
bud = {l.split()[0].replace("_", " "): l.split() for l in open("budget.txt") if not l.startswith("#")}
with open("tab/strips.txt", "w") as f, open("tab/strips_sur.txt", "w") as g, open("tab/seglab.txt", "w") as lab, \
     open("tab/prof_def.txt", "w") as pr:
    for s in seg:
        a, b, nm = float(s[0]), float(s[1]), " ".join(s[2:])
        r = bud[nm]; chi, d50 = float(r[6]), r[9]
        la = np.linspace(a, b, 25); lo = lon_at(la)
        poly = "".join(f"{x-0.11} {y}\n" for x, y in zip(lo, la)) + "".join(f"{x+0.11} {y}\n" for x, y in zip(lo[::-1], la[::-1]))
        if d50 != "nan": f.write(f"> -Z{d50}\n{poly}")
        else: g.write(f">\n{poly}")
        lab.write(f"{lon_at((a+b)/2)+0.22} {(a+b)/2} {nm}\n")
        pr.write(f"{a} {b} {nm.replace(' ', '_')} {r[5]} {r[6]} {r[7]} {d50}\n")
    with open("tab/segticks.txt", "w") as t2:
        for a in sorted({float(s[0]) for s in seg} | {float(s[1]) for s in seg}):
            x = lon_at(a); t2.write(f">\n{x-0.17} {a}\n{x+0.17} {a}\n")
