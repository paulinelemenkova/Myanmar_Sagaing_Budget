"""prep_budget.py -- segment moment budget of the Sagaing Fault since 1900 (Myanmar_A, fig_budget_bars, Table 2).
Inputs : segments.txt, ruptures.txt (Wang et al., 2014; Li et al., 2025) + USGS ComCat M>=5 crustal events.
Model  : M0geo = mu*L*W*s*dt (Eq. 2); chi = sum(M0seis)/M0geo (Eq. 3); Monte Carlo over s, W, Mw.
Priors : s ~ N(18, 2) mm/yr (GPS: Vigny et al., 2003; Socquet et al., 2006; Maurin et al., 2010);
         W ~ U(12, 20) km (locking depth and crustal D90)."""
import csv, urllib.request, datetime as dt
import numpy as np

rng = np.random.default_rng(7)
NS, MU, T0, T1 = 20000, 3.0e10, 1900.0, 2026.9
S_MU, S_SD, W_LO, W_HI = 18.0, 2.0, 12.0, 20.0           # priors (see header)
KM_DEG = 111.2

seg = []
for line in open("segments.txt"):
    if line.startswith("#") or not line.strip(): continue
    p = line.split(); seg.append((float(p[0]), float(p[1]), " ".join(p[2:])))
m0 = lambda mw: 10 ** (1.5 * mw + 9.1)

# ---- historical and instrumental ruptures (>= 1900), split by along-strike overlap
rup = []
for line in open("ruptures.txt"):
    if line.startswith("#") or not line.strip(): continue
    y, s, n, mw, c = line.split()[:5]
    y, s, n = float(y), float(s), float(n)
    if y < T0 or mw == "nan": continue
    rup.append((y, s, n, float(mw), 0.1 if y > 2000 else 0.25))
listed = [(r[0], r[3]) for r in rup]

# ---- ComCat crustal M>=5 events within 0.25 deg of the trace, not already in the rupture list
Q = ("https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=1964-01-01&endtime=2025-03-27"
     "&minlatitude=16.0&maxlatitude=27.0&minlongitude=94.5&maxlongitude=98.5&minmagnitude=5"
     "&orderby=time-asc&eventtype=earthquake")
urllib.request.urlretrieve(Q, "ev5.csv")
tr = np.array([(16.0, 96.75), (16.5, 96.6), (17.5, 96.5), (19.0, 96.25), (20.5, 96.05), (22.0, 95.95),
               (23.5, 96.0), (24.3, 96.2), (25.0, 96.6), (25.7, 97.1), (26.5, 97.5)])
def to_mw(m, t):
    t = (t or "").lower()
    if t.startswith("mb") and 3.5 <= m <= 6.2: return 0.85 * m + 1.03
    if t.startswith("ms") and 3.0 <= m <= 6.1: return 0.67 * m + 2.07
    if t.startswith("ms") and 6.2 <= m <= 8.2: return 0.99 * m + 0.08
    return m
small = []
for r in csv.DictReader(open("ev5.csv")):
    la, lo, d = float(r["latitude"]), float(r["longitude"]), float(r["depth"])
    if d > 40 or abs(lo - np.interp(la, tr[:, 0], tr[:, 1])) > 0.25: continue
    t = dt.datetime.fromisoformat(r["time"].replace("Z", ""))
    y = t.year + (t.timetuple().tm_yday - 0.5) / 365.25
    mw = to_mw(float(r["mag"]), r["magType"])
    if any(abs(y - a) < 0.1 and mw >= 6.3 for a, _ in listed): continue
    small.append((y, la, la, mw, 0.2))
print("ComCat corridor events added:", len(small))

def overlap(s, n, a, b):
    if s == n: return 1.0 if a <= s < b else 0.0
    return max(0.0, min(n, b) - max(s, a)) / (n - s)

ev = rup + small
F = np.array([[overlap(e[1], e[2], a, b) for (a, b, _) in seg] for e in ev])    # (events, segments)
pre = np.array([e[0] < 2025.0 for e in ev])
MW = np.array([e[3] for e in ev]); SD = np.array([e[4] for e in ev])

L = np.array([(b - a) * KM_DEG for a, b, _ in seg])
s = rng.normal(S_MU, S_SD, NS)[:, None] * 1e-3
W = rng.uniform(W_LO, W_HI, NS)[:, None] * 1e3
geo = MU * L[None, :] * 1e3 * W * s * (T1 - T0)                                  # (NS, seg)
mws = MW[None, :] + rng.normal(0, 1, (NS, len(ev))) * SD[None, :]
M0s = m0(mws)
rel_pre = (M0s * pre) @ F; rel_25 = (M0s * ~pre) @ F
chi = (rel_pre + rel_25) / geo
defi = geo - rel_pre - rel_25
pc = lambda a: np.percentile(a, [16, 50, 84], axis=0)
P_pre, P_25, P_chi = pc(rel_pre / geo * 100), pc(rel_25 / geo * 100), pc(chi * 100)
D = pc(defi); G = pc(geo); S_ = pc(rel_pre + rel_25)
mweq = lambda x: np.where(x > 0, (2 / 3) * (np.log10(np.clip(x, 1, None)) - 9.1), np.nan)

grp = lambda a: "North" if a >= 23.5 else ("Central" if a >= 19.75 else "South")
with open("budget.txt", "w") as o, open("budget_table.tex", "w") as tx:
    o.write("# name group L_km pre50 p2025_50 chi16 chi50 chi84 deficitMw16 deficitMw50 deficitMw84\n")
    for j in range(len(seg))[::-1]:                     # north -> south
        a, b, nm = seg[j]
        dm = mweq(D[:, j])
        o.write(f"{nm.replace(' ', '_')} {grp(a)} {L[j]:.0f} {P_pre[1, j]:.1f} {P_25[1, j]:.1f} "
                f"{P_chi[0, j]:.1f} {P_chi[1, j]:.1f} {P_chi[2, j]:.1f} {dm[0]:.2f} {dm[1]:.2f} {dm[2]:.2f}\n")
        dtx = "--" if np.isnan(dm[1]) else f"{dm[1]:.1f}"
        tx.write(f"{nm} & {L[j]:.0f} & {S_MU:.0f} & {G[1, j]/1e19:.1f} & {S_[1, j]/1e19:.1f} & "
                 f"{P_chi[1, j]:.0f} ({P_chi[0, j]:.0f}--{P_chi[2, j]:.0f}) & {dtx} \\\\\n")
        print(f"{nm:16s} L={L[j]:5.0f} pre={P_pre[1,j]:6.1f}% 2025={P_25[1,j]:6.1f}% "
              f"chi={P_chi[1,j]:6.1f} [{P_chi[0,j]:.0f}-{P_chi[2,j]:.0f}] deficit Mw={dm[1]:.2f}")
