"""prep_rupture.py -- inputs for fig_rupture_history (Myanmar_A).
Reads ruptures.txt; downloads USGS ComCat M>=5 events and keeps those within 0.25 deg of the
Sagaing Fault trace. Writes rup_certain.txt, rup_unc.txt, rup_nomag.txt, pts.txt, lab.txt, ev.txt."""
import csv, urllib.request, datetime as dt, numpy as np
Q=("https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=1964-01-01&endtime=2026-11-30"
   "&minlatitude=15.5&maxlatitude=27.5&minlongitude=94.5&maxlongitude=98.5&minmagnitude=5"
   "&orderby=time-asc&eventtype=earthquake")
urllib.request.urlretrieve(Q,"ev.csv")
tr=np.array([(16.0,96.75),(16.5,96.6),(17.5,96.5),(19.0,96.25),(20.5,96.05),(22.0,95.95),
             (23.5,96.0),(24.3,96.2),(25.0,96.6),(25.7,97.1),(26.5,97.5)])
n=0
with open("ev.txt","w") as o:
    for r in csv.DictReader(open("ev.csv")):
        la,lo,m=float(r["latitude"]),float(r["longitude"]),float(r["mag"])
        if not 16.0<=la<=26.8 or abs(lo-np.interp(la,tr[:,0],tr[:,1]))>0.25: continue
        t=dt.datetime.fromisoformat(r["time"].replace("Z",""))
        y=t.year+(t.timetuple().tm_yday-0.5)/365.25
        o.write(f"{y:.3f} {la} {m}\n"); n+=1
print("corridor events",n)
cer,unc,nom,pts,lab=[],[],[],[],[]
for line in open("ruptures.txt"):
    if line.startswith("#") or not line.strip(): continue
    y,s,nn,m,c,l=line.split()[:6]; y,s,nn=float(y),float(s),float(nn)
    if s==nn: pts.append(f"{y} {s} {m}\n")
    else:
        box=f"{y-1.3} {s}\n{y+1.3} {s}\n{y+1.3} {nn}\n{y-1.3} {nn}\n"
        if m=="nan": nom.append(">\n"+box)
        else: (cer if c=="1" else unc).append(f"> -Z{m}\n"+box)
    lab.append(f"{y+2.2} {(s+nn)/2} {l}\n")
for fn,L in [("rup_certain.txt",cer),("rup_unc.txt",unc),("rup_nomag.txt",nom),("pts.txt",pts),("lab.txt",lab)]:
    open(fn,"w").write("".join(L))
