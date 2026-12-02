"""prep_timeseries.py -- along-strike seismicity time series and epoch b-values (Myanmar_A, fig_timeseries_stack).
Open data: USGS ComCat. Crustal events (<= 40 km) within 0.5 deg of the Sagaing Fault trace, NOT declustered
(the 2025 sequence is part of epoch 3). Per epoch: event count and summed moment as an Mw-equivalent.
Epoch b-values are NOT computed: fewer than 20 events above Mc ~5.1 in most segment-epoch cells."""
import csv, math, urllib.request, datetime as dt
import numpy as np

Q = ("https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=1964-01-01&endtime=2026-11-30"
     "&minlatitude=16.0&maxlatitude=27.2&minlongitude=94.5&maxlongitude=98.5&minmagnitude=3.5"
     "&orderby=time-asc&eventtype=earthquake")
urllib.request.urlretrieve(Q, "ts.csv")
tr = np.array([(16.0, 96.75), (16.5, 96.6), (17.5, 96.5), (19.0, 96.25), (20.5, 96.05), (22.0, 95.95),
               (23.5, 96.0), (24.3, 96.2), (25.0, 96.6), (25.7, 97.1), (26.5, 97.5)])
def to_mw(m, t):
    t = (t or "").lower()
    if t.startswith("mw"): return m
    if t.startswith("mb") and 3.5 <= m <= 6.2: return 0.85 * m + 1.03
    if t.startswith("ms") and 3.0 <= m <= 6.1: return 0.67 * m + 2.07
    if t.startswith("ms") and 6.2 <= m <= 8.2: return 0.99 * m + 0.08
    return m
ev = []
for r in csv.DictReader(open("ts.csv")):
    if not r["depth"]: continue
    la, lo, d = float(r["latitude"]), float(r["longitude"]), float(r["depth"])
    if d > 40 or abs(lo - np.interp(la, tr[:, 0], tr[:, 1])) > 0.5: continue
    t = dt.datetime.fromisoformat(r["time"].replace("Z", ""))
    y = t.year + (t.timetuple().tm_yday - 1 + t.hour / 24) / (366 if t.year % 4 == 0 else 365)
    ev.append((y, la, d, round(to_mw(float(r["mag"]), r["magType"]), 1)))
ev = np.array(ev)
groups = [("Bago-Pyu", 16.6, 19.1), ("Nay Pyi Taw-Meiktila", 19.1, 21.9),
          ("Sagaing-Tawma-In Daw", 21.9, 24.25), ("Mawlu-northern splays", 24.25, 26.8)]
epochs = [(1964.0, 2012.0), (2012.0, 2025.0), (2025.0, 2026.92)]

m0 = lambda mw: 10 ** (1.5 * mw + 9.1)
mweq = lambda x: (2 / 3) * (math.log10(x) - 9.1)
T1 = 2026.92
with open("ts_epochs.txt", "w") as lab:
    for k, (nm, a, b) in enumerate(groups):
        g = ev[(ev[:, 1] >= a) & (ev[:, 1] < b)]
        g = g[np.argsort(g[:, 0])]
        np.savetxt(f"ts_{k}.txt", g[np.argsort(g[:, 3])][:, [0, 3, 2]], fmt="%.4f %.1f %.1f")
        cum = np.cumsum(m0(g[:, 3]))
        with open(f"cm_{k}.txt", "w") as f:            # staircase of cumulative moment
            prev = cum[0]
            f.write(f"1964.0 {prev:.4e}\n")
            for ti, ci in zip(g[:, 0], cum):
                f.write(f"{ti:.4f} {prev:.4e}\n{ti:.4f} {ci:.4e}\n"); prev = ci
            f.write(f"{T1} {prev:.4e}\n")
        for e, (t0, t1) in enumerate(epochs):
            m = g[(g[:, 0] >= t0) & (g[:, 0] < t1), 3]
            s = mweq(m0(m).sum()) if len(m) else float("nan")
            lab.write(f"{k} {e} {len(m)} {s:.1f}\n")
            print(nm, "epoch", e + 1, "N", len(m), "sum-Mw", round(s, 2))
