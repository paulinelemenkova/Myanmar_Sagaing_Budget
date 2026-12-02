#!/usr/bin/env bash
# fig_catalogue.sh -- Myanmar_A, catalogue completeness figure (GMT 6.6, modern mode).
# Needs: ms_map.txt mct.txt mct_band.txt mc_all.txt fmd_*.txt fit_*.txt mc_*.txt fmd_lab.txt segb.txt corr.txt
#        sag_N/C/S.txt (from prep_data.py). All lines <= 0.8 pt.
IN=${IN:-.}; OUT=${OUT:-.}
R=-R94/99/15.2/27.4; J=-JM6c
H=$(gmt mapproject $R $J -Wh)
COL=(purple3 deeppink3 darkorange3 gray20); SYM=(c s t d)
gmt begin $OUT/fig_catalogue png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 8p,Helvetica,black FONT_LABEL 9p,Helvetica,black \
        MAP_FRAME_TYPE plain MAP_FRAME_PEN 0.7p,black MAP_TICK_LENGTH_PRIMARY 4p MAP_TICK_LENGTH_SECONDARY 2p \
        MAP_GRID_PEN_PRIMARY 0.3p,white@20 FORMAT_GEO_MAP ddd:mmF MAP_ANNOT_OFFSET_PRIMARY 3p
# ================= (a) map of declustered mainshocks
gmt grdcut @earth_relief_15s $R -Grelief.nc
gmt grdgradient relief.nc -A315 -Nt0.7 -Gshade.nc
gmt makecpt -Cgeo -T-5000/5000 -H > topo.cpt
gmt makecpt -Cjet -T0/150/10 -I -H > depth.cpt
gmt grdimage relief.nc $R $J -Ctopo.cpt -Ishade.nc -t55
gmt coast -Di -W0.25p,gray30 -N1/0.6p,gray20,4_2:0 -Ir/0.25p,dodgerblue3
gmt basemap -Bxa2f0.5g1 -Bya2f0.5g1 -BWSne
gmt plot $IN/corr.txt -W0.5p,gray20,3_2:0
gmt plot $IN/sag_N.txt -W0.8p,black
gmt plot $IN/sag_C.txt -W0.8p,black
gmt plot $IN/sag_S.txt -W0.8p,black
gmt plot $IN/ms_map.txt -Cdepth.cpt -Sc -W0.15p,black -i0,1,2,3+s0.05+o-0.1
gmt plot $IN/segb.txt -W0.8p,black
echo "95.9363 22.011" | gmt plot -Sa0.45c -Gwhite -W0.6p,black
gmt text -F+f7p,Helvetica-Bold+j -Gwhite@20 -C0.04c/0.03c << END
97.55 17.85 LM 1
97.20 20.50 LM 2
97.05 23.00 LM 3
98.20 25.30 LM 4
END
cat > lega.txt << END
S 0.2c c 0.10c gray70 0.15p,black 0.45c M 4
S 0.2c c 0.20c gray70 0.15p,black 0.45c M 6
S 0.2c a 0.30c white 0.6p,black 0.45c 2025
END
gmt legend lega.txt -DjBR+w1.6c+o0.1c/0.1c -F+gwhite@15+p0.4p,gray40+r0.06c --FONT_ANNOT_PRIMARY=7p
echo "a" | gmt text -F+cTL+f11p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.12c/-0.12c
gmt colorbar -Cdepth.cpt -DJBC+o0c/0.7c+w6c/0.25c+h -Bxa50f10+l"Hypocentre depth (km)"
# ================= (b) Mc(t)
HB=$(echo "$H" | awk '{printf "%.2f", 0.36*$1}')
HC=$(echo "$H" | awk '{printf "%.2f", $1-0.36*$1-1.6}')
MC=$(cat $IN/mc_all.txt)
gmt basemap -R1964/2027/3/8 -JX9.3c/${HB}c -X7.6c -Y$(echo "$H $HB" | awk '{print $1-$2}')c \
  -Bxa10f2g10+l"Year" -Bya1f0.2g1+l"Magnitude (Mw)" -BWSen --MAP_GRID_PEN_PRIMARY=0.3p,gray80,2_2:0
gmt plot $IN/mt.txt -Cdepth.cpt -Sc0.09c -W0.1p,gray20 -i0,1,2
gmt plot $IN/mct_band.txt -Ggray20@55
gmt plot $IN/mct.txt -W0.8p,black
echo -e "1964 $MC\n2027 $MC" | gmt plot -W0.6p,black,4_2:0
echo "1965.5 3.25 Dashed line: overall M@-c@- = $MC" | gmt text -F+f7p,Helvetica+jLB -Gwhite@15 -C0.05c/0.03c
echo -e "2025.24 3\n2025.24 8" | gmt plot -W0.6p,red3,2_1:0
echo "2024.6 7.85 2025 Mw 7.7" | gmt text -F+f7p,Helvetica,red3+jRT
cat > legb.txt << END
S 0.25c c 0.09c gray60 0.1p,gray20 0.6c Mainshock (colour = depth, as in a)
S 0.25c - 0.5c - 0.8p,black 0.6c Median M@-c@- (150-event windows)
S 0.25c r 0.5c/0.22c gray20@55 - 0.6c 16th-84th percentile (bootstrap)
END
gmt legend legb.txt -DjTL+w5.3c+o0.9c/0.12c -F+gwhite@10+p0.4p,gray40+r0.06c --FONT_ANNOT_PRIMARY=7p
echo "b" | gmt text -F+cTL+f11p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.12c/-0.12c
# ================= (c) frequency-magnitude distributions
gmt basemap -R3.5/8/0.7/1500 -JX9.3c/${HC}cl -Y-$(echo "$HC" | awk '{print $1+1.6}')c \
  -Bxa0.5f0.1g0.5+l"Magnitude (Mw)" -Bya1pf3g1+l"Cumulative number N(@~\263@~M)" -BWSen \
  --MAP_GRID_PEN_PRIMARY=0.3p,gray80,2_2:0
: > legc.txt
for k in 0 1 2 3; do
  gmt plot $IN/fit_$k.txt -W0.8p,${COL[$k]},4_2:0
  gmt plot $IN/fmd_$k.txt -S${SYM[$k]}0.17c -G${COL[$k]} -W0.3p,black
  gmt plot $IN/mc_$k.txt -Si0.3c -Gwhite -W0.6p,${COL[$k]} -D0/0.28c
  awk -v k=$k -v c=${COL[$k]} -v s=${SYM[$k]} '$1==k {gsub("_"," ",$2); printf "S 0.25c %s 0.17c %s 0.3p,black 0.55c %d %s: N = %d, M@-c@- = %s, b = %s @~\\261@~ %s\n", s, c, k+1, $2, $3, $4, $5, $6}' $IN/fmd_lab.txt >> legc.txt
done
echo "S 0.25c i 0.25c white 0.6p,black 0.55c M@-c@- (maximum curvature + 0.2)" >> legc.txt
gmt legend legc.txt -DjTR+w7.9c+o0.12c/0.12c -F+gwhite@10+p0.4p,gray40+r0.06c --FONT_ANNOT_PRIMARY=7p
echo "c" | gmt text -F+cTL+f11p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.12c/-0.12c
# ================= credit
gmt text -R0/16.9/0/1 -JX16.9c/1c -X-7.6c -Y-2.75c -N -F+f8p,Helvetica,black+jTL << END
0 1.0 Seismicity: USGS ComCat 1964-2026, M >= 3.0, homogenised to Mw and declustered (Gardner and Knopoff windows).
0 0.6 Segment groups 1-4 after Wang et al. (2014); FMDs use crustal events (<= 40 km) within 0.5@. of the fault trace.
0 0.2 Relief: SRTM15+ v2.7. Software: GMT 6.6.0, Python 3. Source: author.
END
gmt end
