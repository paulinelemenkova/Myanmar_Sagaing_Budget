#!/usr/bin/env bash
# fig_aftershocks_2025.sh -- Myanmar_A, the 2025 Mw 7.7 aftershock sequence (GMT 6.6). Tables from prep_rest.py,
# fault traces from prep_data.py, focal mechanisms from fetch_isc_mt.py. All lines <= 0.8 pt.
IN=${IN:-tab}; OUT=${OUT:-.}
calc() { awk "BEGIN{print $1}"; }
R=-R95.0/97.0/17.8/23.2; J=-JM4.6c
H=$(gmt mapproject $R $J -Wh)
read K sK c sc p sp NO MC BA NB TD < $IN/omori_par.txt
gmt begin $OUT/fig_aftershocks_2025 png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 7.5p,Helvetica,black FONT_LABEL 8p,Helvetica,black MAP_FRAME_TYPE plain \
        MAP_FRAME_PEN 0.7p,black MAP_TICK_LENGTH_PRIMARY 3.5p MAP_TICK_LENGTH_SECONDARY 2p \
        MAP_GRID_PEN_PRIMARY 0.3p,white@20 FORMAT_GEO_MAP ddd:mmF MAP_ANNOT_OFFSET_PRIMARY 2.5p
# ================= (a) aftershock map, colour = time since mainshock
gmt grdcut @earth_relief_15s $R -Grelief.nc
gmt grdgradient relief.nc -A315 -Nt0.7 -Gshade.nc
gmt makecpt -Cgeo -T-3000/3000 -H > topo.cpt
gmt makecpt -Cjet -T-2/2.75/0.25 -H > time.cpt
gmt grdimage relief.nc $R $J -Ctopo.cpt -Ishade.nc -t55 -X1.4c -Y3.2c
gmt coast -Di -W0.25p,gray30 -N1/0.5p,gray20,4_2:0 -Ir/0.25p,dodgerblue3
gmt basemap -Bxa1f0.25g1 -Bya1f0.25g1 -BWSne
gmt plot sag_C.txt -W0.8p,black
gmt plot sag_S.txt -W0.8p,black
gmt plot sag_N.txt -W0.8p,black
awk '{print $1, $2, log($3)/log(10), $4}' $IN/aft.txt | gmt plot -Ctime.cpt -Sc -W0.15p,black -i0,1,2,3+s0.045+o-0.03
# rupture ends (Li et al., 2025) and focal mechanisms of the 2025 Mw 7.7 and Mw 6.7 events
gmt plot -W0.8p,black << END
>
95.85 22.55
96.30 22.55
>
96.08 18.40
96.53 18.40
END
gmt text -F+f6.5p,Helvetica-Oblique+jRM -Gwhite@25 -C0.03c/0.02c << END
95.82 22.55 Rupture end
96.05 18.40 Rupture end
END
awk '$8>1.7e12 {printf "%s %s %s %s %s %s %s %s %s %s\n", $1,$2,$3,$4,$5,$6,$7, ($7>7)?96.70:96.70, ($7>7)?22.15:21.30, "Mw"$7}' mt.txt | \
  gmt meca -Sa0.55c+f6.5p,Helvetica-Bold -Gred3 -Ewhite -W0.4p,black -A0.4p,black+s0.1c
echo "a" | gmt text -F+cTL+f10p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.1c/-0.1c
gmt colorbar -Ctime.cpt -DJBC+o0c/0.7c+w4.6c/0.25c+h -Bxa1f0.25+l"log@-10@- days after mainshock"
# ================= (c) along-rupture b-value, latitude aligned with the map
gmt basemap -R0.4/1.6/17.8/23.2 -JX2.8c/${H}c -X4.9c -Bxa0.5f0.1g0.5+l"b-value" -Byf0.25g1 -BwSne \
  --MAP_GRID_PEN_PRIMARY=0.3p,gray80,2_2:0
echo -e "0.4 18.4\n1.6 18.4\n>\n0.4 22.55\n1.6 22.55" | gmt plot -W0.6p,black,4_2:0
gmt plot $IN/bprof_band.txt -G230/50/40@60
gmt plot $IN/bprof.txt -W0.8p,200/30/25 -i1,0
gmt plot $IN/bprof.txt -Sc0.1c -G200/30/25 -i1,0
echo -e "$BA 17.8\n$BA 23.2" | gmt plot -W0.6p,black,3_2:0
echo "0.45 17.9 b = $BA (all, M@-c@- $MC)" | gmt text -F+f6.5p,Helvetica+jLB -Gwhite@20 -C0.03c/0.02c
echo "c" | gmt text -F+cTL+f10p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.1c/-0.1c
# ================= (b) modified Omori law
HB=5.6
gmt basemap -R0.006/900/0.005/3000 -JX6.0cl/${HB}cl -X4.6c -Y$(calc "$H-$HB")c \
  -Bxa1pf3g1+l"Time since mainshock (days)" -Bya1pf3g1+l"Rate (events/day, M @~\263@~ $MC)" -BWSen \
  --MAP_GRID_PEN_PRIMARY=0.3p,gray80,2_2:0
gmt plot $IN/omori_fit.txt -W0.8p,30/90/200
gmt plot $IN/omori_obs.txt -Sc0.14c -Gwhite -W0.6p,black -Ey+p0.5p,black
gmt text -F+f7p,Helvetica+jRT -Gwhite@15 -C0.05c/0.03c << END
800 2500 K = $K @~\261@~ $sK, c = $c d
800 1100 p = $p @~\261@~ $sp, N = $NO
END
echo "b" | gmt text -F+cTL+f10p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.1c/-0.1c
cat > leg.txt << END
S 0.25c c 0.14c white 0.6p,black 0.55c Observed (log-spaced bins, @~\261@~1@~s@~)
S 0.25c - 0.5c - 0.8p,30/90/200 0.55c Modified Omori law (MLE)
S 0.25c - 0.5c - 0.8p,200/30/25 0.55c b-value, 60-event windows (c)
S 0.25c r 0.5c/0.22c 230/50/40@60 - 0.55c 16th-84th percentile (c)
S 0.25c - 0.5c - 0.6p,black,3_2:0 0.55c Whole-sequence b (c)
S 0.25c c 0.18c gray60 0.15p,black 0.55c Aftershock, size = M (a)
END
gmt legend leg.txt -Dx0c/-1.3c+w6.0c+jTL -F+gwhite+p0.4p,gray40+r0.06c --FONT_ANNOT_PRIMARY=7p
gmt text -R0/16/0/1 -JX16c/1c -X-9.5c -Y-$(calc "$H-$HB+2.9")c -N -F+f7.5p,Helvetica,black+jTL << END
0 1.0 Aftershocks: ISC Bulletin, 28 Mar 2025 - $(awk -v d=$TD 'BEGIN{print int(d)}') days later, within 0.5@. of the fault trace; magnitudes homogenised to Mw where possible.
0 0.6 M@-c@- by b-value stability; Omori parameters by maximum likelihood with 200 bootstrap resamples. Rupture ends: Li et al. (2025).
0 0.2 Focal mechanisms: USGS ComCat moment tensors. Relief: SRTM15+ v2.7. Software: GMT 6.6.0, Python 3. Source: author.
END
gmt end
