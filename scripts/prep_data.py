"""prep_data.py -- download and prepare the open data for Myanmar_A fig_studyarea.
Writes eq.txt, f_<type>.txt, sag_N/C/S.txt, pb_sub.txt, pb_oth.txt into the current folder."""
import csv, urllib.request, numpy as np
Q=("https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=1964-01-01&endtime=2026-11-30"
   "&minlatitude=8.5&maxlatitude=29.5&minlongitude=90.5&maxlongitude=102.5&minmagnitude=4.5"
   "&orderby=time-asc&eventtype=earthquake")
G="https://raw.githubusercontent.com/GEMScienceTools/gem-global-active-faults/master/gmt/gem_active_faults_harmonized.gmt"
urllib.request.urlretrieve(Q,"eq.csv"); urllib.request.urlretrieve(G,"gaf.gmt")
rows=list(csv.DictReader(open("eq.csv")))
with open("eq.txt","w") as o:
    for r in sorted(rows,key=lambda r: float(r["mag"])):
        o.write(f"{r['longitude']} {r['latitude']} {r['depth']} {r['mag']}\n")
segs=[];cur=None
for line in open("gaf.gmt"):
    if line.startswith(">"): cur={"h":"","xy":[]}; segs.append(cur)
    elif line.startswith("# @D") and cur is not None: cur["h"]=line.strip()
    elif cur is not None and line[0] in "-0123456789":
        x,y=map(float,line.split()[:2]); cur["xy"].append((x,y))
reg=[s for s in segs if any(90.5<=x<=102.5 and 8.5<=y<=29.5 for x,y in s["xy"])]
# corridor along the mapped Sagaing Fault trace (lat, lon) used to select its dextral segments
tr=np.array([(16.0,96.75),(16.5,96.6),(17.5,96.5),(19.0,96.25),(20.5,96.05),(22.0,95.95),
             (23.5,96.0),(24.3,96.2),(25.0,96.6),(25.7,97.1),(26.5,97.5)])
near=lambda x,y: 16<=y<=26.6 and abs(x-np.interp(y,tr[:,0],tr[:,1]))<0.3
sag=[];oth={k:[] for k in ["Dextral","Sinistral","Reverse","Normal","Other"]};pb={"sub":[],"oth":[]}
for s in reg:
    f=s["h"].split("|"); cat,typ=f[3],f[8]
    if cat=='"Bird 2003"': (pb["sub"] if "Subduction" in typ else pb["oth"]).append(s["xy"]); continue
    if typ=="Dextral" and sum(near(x,y) for x,y in s["xy"])>=0.7*len(s["xy"]): sag.append(s["xy"]); continue
    oth[typ if typ in oth else "Other"].append(s["xy"])
def w(fn,L):
    with open(fn,"w") as o:
        for xy in L: o.write(">\n"+"".join(f"{x} {y}\n" for x,y in xy))
for k,(a,b) in {"N":(23.0,99),"C":(19.5,23.0),"S":(0,19.5)}.items():
    w(f"sag_{k}.txt",[[p for p in xy if a<=p[1]<=b] for xy in sag if sum(a<=p[1]<=b for p in xy)>=2])
for k,v in oth.items(): w(f"f_{k}.txt",v)
w("pb_sub.txt",pb["sub"]); w("pb_oth.txt",pb["oth"])
print("events",len(rows),"sagaing segments",len(sag))
