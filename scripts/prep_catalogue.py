"""prep_catalogue.py -- catalogue homogenisation, declustering, Mc(t) and FMD for Myanmar_A fig_catalogue.
Open data only: USGS ComCat (FDSN event service). Writes plain-text tables for GMT into the current folder."""
import csv, math, urllib.request, datetime as dt
import numpy as np

rng = np.random.default_rng(42)
Q = ("https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=1964-01-01&endtime=2026-11-30"
     "&minlatitude=14.5&maxlatitude=28.0&minlongitude=93.5&maxlongitude=100.0&minmagnitude=3.0"
     "&orderby=time-asc&eventtype=earthquake")
urllib.request.urlretrieve(Q, "cat.csv")

def to_mw(m, t):
    """Homogenise to Mw: Mw kept; mb and Ms by Scordilis (2006); other local scales kept as proxies."""
    t = (t or "").lower()
    if t.startswith("mw"): return m
    if t.startswith("mb") and 3.5 <= m <= 6.2: return 0.85 * m + 1.03
    if t.startswith("ms"):
        if 3.0 <= m <= 6.1: return 0.67 * m + 2.07
        if 6.2 <= m <= 8.2: return 0.99 * m + 0.08
    return m

ev = []
for r in csv.DictReader(open("cat.csv")):
    if not r["mag"] or not r["depth"]: continue
    tt = dt.datetime.fromisoformat(r["time"].replace("Z", ""))
    yr = tt.year + (tt.timetuple().tm_yday - 1 + tt.hour / 24) / (366 if tt.year % 4 == 0 else 365)
    ev.append((yr, float(r["longitude"]), float(r["latitude"]), float(r["depth"]),
               round(to_mw(float(r["mag"]), r["magType"]), 1)))
ev = np.array(ev)                       # t, lon, lat, depth, Mw
print("raw events", len(ev))

# ---- Gardner & Knopoff (1974) space-time windows, applied largest-first
def gk(m):
    L = 10 ** (0.1238 * m + 0.983)
    T = 10 ** (0.032 * m + 2.7389) if m >= 6.5 else 10 ** (0.5409 * m - 0.547)
    return L, T / 365.25

def dist_km(lo1, la1, lo2, la2):
    p1, p2 = np.radians(la1), np.radians(la2)
    a = np.sin((p2 - p1) / 2) ** 2 + np.cos(p1) * np.cos(p2) * np.sin(np.radians(lo2 - lo1) / 2) ** 2
    return 6371 * 2 * np.arcsin(np.sqrt(a))

dep = np.zeros(len(ev), bool)
for i in np.argsort(-ev[:, 4], kind="stable"):
    if dep[i]: continue
    L, T = gk(ev[i, 4])
    w = (~dep) & (np.abs(ev[:, 0] - ev[i, 0]) <= T) & (ev[:, 4] <= ev[i, 4])
    w[i] = False
    idx = np.where(w)[0]
    if len(idx):
        d = dist_km(ev[i, 1], ev[i, 2], ev[idx, 1], ev[idx, 2])
        dep[idx[d <= L]] = True
ms = ev[~dep]
print("mainshocks", len(ms), "removed", dep.sum())

win = (ms[:, 1] >= 94.5) & (ms[:, 1] <= 98.5) & (ms[:, 2] >= 15.5) & (ms[:, 2] <= 27.0)
mw_ = ms[win]
o = np.argsort(mw_[:, 4])
np.savetxt("ms_map.txt", mw_[o][:, [1, 2, 3, 4]], fmt="%.4f %.4f %.1f %.1f")
np.savetxt("mt.txt", mw_[o][:, [0, 4, 3]], fmt="%.3f %.1f %.1f")
print("mainshocks in window", len(mw_))

# ---- Mc by maximum curvature (+0.2 correction, Woessner & Wiemer 2005) with bootstrap
def maxc(m):
    b = np.round(m, 1)
    v, c = np.unique(b, return_counts=True)
    return v[np.argmax(c)] + 0.2

N, S, NB = 150, 25, 300
mt = mw_[np.argsort(mw_[:, 0])]
rows = []
for s in range(0, len(mt) - N + 1, S):
    blk = mt[s:s + N]
    bs = [maxc(rng.choice(blk[:, 4], N)) for _ in range(NB)]
    rows.append((np.median(blk[:, 0]), *np.percentile(bs, [16, 50, 84])))
rows = np.array(rows)
np.savetxt("mct.txt", rows[:, [0, 2]], fmt="%.3f %.2f")
band = np.vstack([rows[:, [0, 1]], rows[::-1][:, [0, 3]]])
np.savetxt("mct_band.txt", band, fmt="%.3f %.2f")
Mc_all = maxc(mw_[:, 4])
print("windows", len(rows), "Mc overall", Mc_all, "Mc range", rows[:, 2].min(), rows[:, 2].max())
open("mc_all.txt", "w").write(f"{Mc_all:.1f}\n")

# ---- FMD per along-strike segment group (crustal events, 0.5 deg corridor around the fault trace)
tr = np.array([(16.0, 96.75), (16.5, 96.6), (17.5, 96.5), (19.0, 96.25), (20.5, 96.05), (22.0, 95.95),
               (23.5, 96.0), (24.3, 96.2), (25.0, 96.6), (25.7, 97.1), (26.5, 97.5)])
groups = [("Bago-Pyu", 16.6, 19.1), ("Nay_Pyi_Taw-Meiktila", 19.1, 21.9),
          ("Sagaing-Tawma-In_Daw", 21.9, 24.25), ("Mawlu-northern_splays", 24.25, 26.8)]
dx = np.abs(ms[:, 1] - np.interp(ms[:, 2], tr[:, 0], tr[:, 1]))
crust = (dx <= 0.5) & (ms[:, 3] <= 40)
lab = open("fmd_lab.txt", "w")
for k, (nm, a, b_) in enumerate(groups):
    m = ms[crust & (ms[:, 2] >= a) & (ms[:, 2] < b_), 4]
    mc = maxc(m)
    bins = np.round(np.arange(3.0, 8.01, 0.1), 1)
    ncum = np.array([(m >= x - 1e-6).sum() for x in bins])
    np.savetxt(f"fmd_{k}.txt", np.c_[bins[ncum > 0], ncum[ncum > 0]], fmt="%.1f %d")
    mm = m[m >= mc - 1e-6]; n = len(mm)
    bval = math.log10(math.e) / (mm.mean() - (mc - 0.05))
    sig = 2.3 * bval ** 2 * math.sqrt(((mm - mm.mean()) ** 2).sum() / (n * (n - 1)))  # Shi & Bolt (1982)
    aval = math.log10(n) + bval * mc
    xs = np.array([mc, mm.max() + 0.3])
    np.savetxt(f"fit_{k}.txt", np.c_[xs, 10 ** (aval - bval * xs)], fmt="%.2f %.3f")
    open(f"mc_{k}.txt", "w").write(f"{mc:.1f} {10 ** (aval - bval * mc):.3f}\n")
    lab.write(f"{k} {nm} {len(m)} {mc:.1f} {bval:.2f} {sig:.2f}\n")
    print(nm, "N", len(m), "Mc", round(mc, 1), "b", round(bval, 2), "+-", round(sig, 2))
lab.close()
# segment boundary ticks on the fault trace (Wang et al., 2014)
with open("segb.txt", "w") as f:
    for la in (16.6, 18.0, 19.1, 19.75, 21.9, 23.5, 24.25, 24.8, 26.8):
        lo = np.interp(la, tr[:, 0], tr[:, 1]); f.write(f">\n{lo-0.13} {la}\n{lo+0.13} {la}\n")
with open("corr.txt", "w") as f:
    for k, (nm, a, b_) in enumerate(groups):
        la = np.linspace(a, b_, 30); lo = np.interp(la, tr[:, 0], tr[:, 1])
        f.write(f"> -Z{k}\n" + "".join(f"{x-0.5} {y}\n" for x, y in zip(lo, la))
                + "".join(f"{x+0.5} {y}\n" for x, y in zip(lo[::-1], la[::-1])))
