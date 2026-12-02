"""fetch_isc_mt.py -- open-data download for Myanmar_A depth, aftershock and deficit figures.
ISC Bulletin (FDSN event service) and USGS ComCat moment-tensor products (M >= 6)."""
import urllib.request, json
ISC = "http://www.isc.ac.uk/fdsnws/event/1/query?format=text"
def get(u, fn):
    open(fn, "w").write(urllib.request.urlopen(u, timeout=280).read().decode())
get(ISC + "&starttime=2025-03-28T06:20:00&endtime=2026-11-30&minlatitude=17.5&maxlatitude=23.5"
          "&minlongitude=95&maxlongitude=97", "isc_aft.txt")
get(ISC + "&starttime=1964-01-01&endtime=2025-03-28T06:00:00&minlatitude=16&maxlatitude=27.2"
          "&minlongitude=94.5&maxlongitude=98.5&minmagnitude=3.0&maxdepth=60", "isc_crust.txt")
u = ("https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&starttime=1964-01-01&endtime=2026-11-30"
     "&minlatitude=15.5&maxlatitude=27.2&minlongitude=94&maxlongitude=99&minmagnitude=6&eventtype=earthquake"
     "&producttype=moment-tensor")
with open("mt.txt", "w") as out:
    for f in json.loads(urllib.request.urlopen(u).read())["features"]:
        d = json.loads(urllib.request.urlopen(f["properties"]["detail"]).read())
        mts = d["properties"]["products"]["moment-tensor"]
        pick = next((m for m in mts if "gcmt" in m["source"].lower()), mts[0])
        p = pick["properties"]; lon, lat, dep = f["geometry"]["coordinates"]
        out.write(f'{lon} {lat} {dep} {p.get("nodal-plane-1-strike")} {p.get("nodal-plane-1-dip")} '
                  f'{p.get("nodal-plane-1-rake")} {f["properties"]["mag"]} {f["properties"]["time"]} '
                  f'{pick["source"]} {p.get("beachball-source", "")}\n')
