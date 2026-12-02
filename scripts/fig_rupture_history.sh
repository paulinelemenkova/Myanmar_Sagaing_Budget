#!/usr/bin/env bash
# fig_rupture_history.sh -- Myanmar_A: space-time diagram of large ruptures on the Sagaing Fault.
# Inputs from prep_rupture.py (ruptures.txt + USGS ComCat) and segments.txt. GMT 6 modern mode.
IN=${IN:-.}; OUT=${OUT:-.}
gmt begin $OUT/fig_rupture_history png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 8p,Helvetica,black FONT_LABEL 9p,Helvetica,black \
        MAP_FRAME_PEN 0.7p,black MAP_TICK_LENGTH_PRIMARY 4p MAP_TICK_LENGTH_SECONDARY 2p \
        MAP_GRID_PEN_PRIMARY 0.3p,gray75,2_2:0 MAP_ANNOT_OFFSET_PRIMARY 3p
gmt makecpt -Cturbo -T6.5/8.0/0.1 -H > mag.cpt
R=-R1830/2034/16/27; J=-JX13c/11c
gmt basemap $R $J -B+gwhite -B0
# ---- epochs (1) historical, (2) early instrumental, (3) modern catalogue
gmt plot -Ggray90 << END
1830 16
1900 16
1900 27
1830 27
END
gmt plot -G255/243/214 << END
1900 16
1964 16
1964 27
1900 27
END
gmt plot -G220/234/247 << END
1964 16
2034 16
2034 27
1964 27
END
gmt basemap -Bxa20f5g20+l"Year" -Bya1f0.25g1+l"Latitude along the Sagaing Fault (@.N)" -BWSen
# ---- Meiktila seismic gap 1839-2025
gmt plot -Gdarkorange@70 << END
1839.22 19.75
2025.24 19.75
2025.24 21.90
1839.22 21.90
END
echo "1902 20.82 Meiktila seismic gap, 1839-2025" | gmt text -F+f8p,Helvetica-Oblique,darkorange4+jLM
# ---- instrumental seismicity within 0.25 deg of the trace (M >= 5)
gmt plot $IN/ev.txt -Sc -Ggray35 -W0.15p,white -i0,1,2+s0.09+o-0.4
# ---- ruptures: black casing (solid = documented extent, dashed = inferred), then colour = Mw
gmt plot $IN/rup_certain.txt -Cmag.cpt -W0.6p,black -L
gmt plot $IN/rup_unc.txt -Cmag.cpt -W0.6p,black,2_1:0 -L
gmt plot $IN/rup_nomag.txt -Ggray70 -W0.6p,black,2_1:0 -L
gmt plot $IN/pts.txt -Cmag.cpt -Sc0.27c -W0.6p,black,2_1:0
grep -v ' 2025$' $IN/lab.txt | gmt text -F+f8p,Helvetica-Bold,black+jLM -Gwhite@25 -C0.03c/0.02c
echo "2022.6 20.47 2025" | gmt text -F+f8p,Helvetica-Bold,black+jRM -Gwhite@25 -C0.03c/0.02c
# ---- epoch markers
gmt plot -Sc0.42c -Gwhite -W0.6p,black << END
1836 26.55
1906 26.55
1970 26.55
END
gmt text -F+f8p,Helvetica-Bold,black+jCM << END
1836 26.55 1
1906 26.55 2
1970 26.55 3
END
gmt text -F+f8p,Helvetica,black+jLM << END
1840 26.55 Historical
1910 26.55 Early instrumental
1974 26.55 Modern catalogue
END
# ---- legend (lower left, historical epoch)
cat > leg.txt << END
S 0.35c r 0.5c/0.22c 255/150/0 0.6p,black 0.8c Documented rupture extent
S 0.35c r 0.5c/0.22c 255/150/0 0.6p,black,2_1:0 0.8c Inferred rupture extent
S 0.35c r 0.5c/0.22c gray70 0.6p,black,2_1:0 0.8c Magnitude unknown (1839)
S 0.35c c 0.28c white 0.6p,black,2_1:0 0.8c Epicentre only
S 0.35c c 0.15c gray35 0.15p,white 0.8c ComCat M >= 5 (0.25@. corridor)
S 0.35c r 0.6c/0.25c darkorange@70 - 0.8c Seismic gap
END
gmt legend leg.txt -DjBL+w5.3c+o0.15c/0.15c -F+gwhite@10+p0.4p,gray40+r0.06c
# ---- magnitude colour bar (full panel width)
gmt colorbar -Cmag.cpt -DJBC+o0c/1.15c+w13c/0.3c+h -Bxa0.5f0.1+l"Moment magnitude (Mw) of the rupture"
# ---- right panel: segments of Wang et al. (2014)
gmt basemap -R0/1/16/27 -JX2.3c/11c -X13.25c -B0 -Bwsen
awk '!/^#/ && NF {f=(NR%2)?"gray88":"gray97"; printf ">-G%s\n0 %s\n1 %s\n1 %s\n0 %s\n", f,$1,$1,$2,$2}' $IN/segments.txt | gmt plot -W0.3p,gray50
awk '!/^#/ && NF {name=$3; for(i=4;i<=NF;i++) name=name" "$i; printf "0.5 %.3f %s\n", ($1+$2)/2, name}' $IN/segments.txt | gmt text -F+f8p,Helvetica,black+jCM
echo "0.5 27.25 Segments" | gmt text -F+f8p,Helvetica-Bold,black+jCB -N
# ---- credit (under both panels)
gmt text -R0/15.55/0/1 -JX15.55c/1c -X-13.25c -Y-3.85c -N -F+f8p,Helvetica,black+jTL << END
0 1.0 Rupture extents: Wang et al. (2014), J. Geophys. Res.; 2025 rupture: Li et al. (2025), Nat. Geosci.
0 0.6 Seismicity: USGS ComCat, M >= 5 within 0.25@. of the fault trace. Software: GMT 6.6.0.
0 0.2 Source: author.
END
gmt end
