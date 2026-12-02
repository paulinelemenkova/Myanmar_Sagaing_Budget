#!/usr/bin/env bash
# fig_timeseries_stack.sh -- Myanmar_A, Figure-4-type stacked time series per segment group (GMT 6.6).
# Inputs: ts_k.txt, cm_k.txt, ts_epochs.txt from prep_timeseries.py. All lines <= 0.8 pt.
IN=${IN:-.}; OUT=${OUT:-.}
calc() { awk "BEGIN{print $1}"; }
X0=1.6; Y0=4.3; WL=12; WR=3.0; GAP=0.25; HP=2.4; VG=0.22; T1=2026.92
NAMES=("Bago-Pyu" "Nay Pyi Taw-Meiktila" "Sagaing-Tawma-In Daw" "Mawlu-northern splays")
E1=255/243/214; E2=220/234/247; E3=253/224/224
gmt begin $OUT/fig_timeseries_stack png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 8p,Helvetica,black FONT_LABEL 8.5p,Helvetica,black MAP_FRAME_PEN 0.7p,black \
        MAP_TICK_LENGTH_PRIMARY 3.5p MAP_TICK_LENGTH_SECONDARY 2p MAP_GRID_PEN_PRIMARY 0.3p,gray75,2_2:0 \
        MAP_ANNOT_OFFSET_PRIMARY 2.5p MAP_LABEL_OFFSET 4p
gmt makecpt -Cjet -T0/40/5 -I -H > dep.cpt
printf "1e16 a 10@+16@+\n1e17 f\n1e18 a 10@+18@+\n1e19 f\n1e20 a 10@+20@+\n1e21 f\n" > m0ann.txt
TOTAL=$(calc "4*$HP+3*$VG")
YTOP=$(calc "$Y0+$TOTAL")
row=0
for k in 3 2 1 0; do
  YOFF=$(calc "$Y0+$TOTAL-($row+1)*$HP-$row*$VG")
  # ---------- left part: 1964-2025
  gmt basemap -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -B+gwhite -B0
  gmt plot -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -G$E1 << END
1964 4
2012 4
2012 8
1964 8
END
  gmt plot -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -G$E2 << END
2012 4
2025 4
2025 8
2012 8
END
  if [ $k -eq 0 ]; then FB="-Bxa10f2g10+lYear"; SS=S; else FB="-Bxf2g10"; SS=s; fi
  gmt basemap -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c $FB -Bya1f0.5g1+l"Mw" -BW$SS
  awk '{printf ">\n%s 4\n%s %s\n", $1, $1, $2}' $IN/ts_$k.txt | \
    gmt plot -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -W0.4p,gray45
  gmt plot $IN/ts_$k.txt -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -Sc -Cdep.cpt -W0.2p,black \
    -i0,1,2,1+s0.06+o-0.18
  gmt plot $IN/cm_$k.txt -R1964/2025/1.2589e15/1.2589e21 -JX${WL}c/${HP}cl -Xa${X0}c -Ya${YOFF}c -W0.8p,black
  echo "1964 8 ${k}" | awk -v n="${NAMES[$k]}" '{print $1, $2, $3+1"  "n}' | \
    gmt text -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -F+f8p,Helvetica-Bold+jTL -D0.12c/-0.1c -Gwhite@15 -C0.06c/0.04c
  awk -v k=$k '$1==k && $2<2 {x=($2==0)?2011.5:2024.5; s=($4=="nan")?"":", @~S@~M@-0@- @~\272@~ M@-w@- "$4; printf "%s 8 N = %d%s\n", x, $3, s}' $IN/ts_epochs.txt | \
    gmt text -R1964/2025/4/8 -JX${WL}c/${HP}c -Xa${X0}c -Ya${YOFF}c -F+f7p,Helvetica,gray15+jTR -D-0.05c/-0.1c -Gwhite@25 -C0.04c/0.03c
  # ---------- right part: 2025-2026.92 (epoch 3, expanded)
  XR=$(calc "$X0+$WL+$GAP")
  gmt basemap -R2025/$T1/4/8 -JX${WR}c/${HP}c -Xa${XR}c -Ya${YOFF}c -B+g$E3 -B0
  if [ $k -eq 0 ]; then FB="-Bxa1f0.25g1+lYear"; else FB="-Bxf0.25g1"; fi
  gmt basemap -R2025/$T1/4/8 -JX${WR}c/${HP}c -Xa${XR}c -Ya${YOFF}c $FB -Bya1f0.5g1 -Bw$SS
  awk '$1>=2025 {printf ">\n%s 4\n%s %s\n", $1, $1, $2}' $IN/ts_$k.txt | \
    gmt plot -R2025/$T1/4/8 -JX${WR}c/${HP}c -Xa${XR}c -Ya${YOFF}c -W0.4p,gray45
  awk '$1>=2025' $IN/ts_$k.txt | gmt plot -R2025/$T1/4/8 -JX${WR}c/${HP}c -Xa${XR}c -Ya${YOFF}c -Sc -Cdep.cpt \
    -W0.2p,black -i0,1,2,1+s0.06+o-0.18
  gmt plot $IN/cm_$k.txt -R2025/$T1/1.2589e15/1.2589e21 -JX${WR}c/${HP}cl -Xa${XR}c -Ya${YOFF}c -W0.8p,black \
    -Bycm0ann.txt -By+l"@~S@~M@-0@- (N m)" -BE
  awk -v k=$k '$1==k && $2==2 {s=($4=="nan")?"":", M@-w@- "$4; printf "2026.85 8 N = %d%s\n", $3, s}' $IN/ts_epochs.txt | \
    gmt text -R2025/$T1/4/8 -JX${WR}c/${HP}c -Xa${XR}c -Ya${YOFF}c -F+f7p,Helvetica,gray15+jTR -D-0.05c/-0.1c -Gwhite@25 -C0.04c/0.03c
  # break marks between the two parts
  printf "%s %s\n%s %s\n" $(calc "$WL+0.03") -0.6 $(calc "$WL+0.22") 0.6 | \
    gmt plot -R0/16/-1/1 -JX16c/0.2c -Xa${X0}c -Ya${YOFF}c -W0.6p,black -N
  row=$((row+1))
done
# epoch numbers above the top panel
YT=$(calc "$TOTAL+0.32")
gmt plot -R1964/2025/0/1 -JX${WL}c/0.4c -Xa${X0}c -Ya${YTOP}c -Sc0.4c -Gwhite -W0.6p,black -N << END
1988 0.55
2018.5 0.55
END
gmt text -R1964/2025/0/1 -JX${WL}c/0.4c -Xa${X0}c -Ya${YTOP}c -F+f8p,Helvetica-Bold+jCM -N << END
1988 0.55 1
2018.5 0.55 2
END
gmt text -R1964/2025/0/1 -JX${WL}c/0.4c -Xa${X0}c -Ya${YTOP}c -F+f8p,Helvetica+jLM -N << END
1989.6 0.55 1964-2011
2020.1 0.55 2012-2024
END
XR=$(calc "$X0+$WL+$GAP")
echo "2025.55 0.55" | gmt plot -R2025/$T1/0/1 -JX${WR}c/0.4c -Xa${XR}c -Ya${YTOP}c -Sc0.4c -Gwhite -W0.6p,black -N
echo "2025.55 0.55 3" | gmt text -R2025/$T1/0/1 -JX${WR}c/0.4c -Xa${XR}c -Ya${YTOP}c -F+f8p,Helvetica-Bold+jCM -N
echo "2025.8 0.55 2025 sequence" | gmt text -R2025/$T1/0/1 -JX${WR}c/0.4c -Xa${XR}c -Ya${YTOP}c -F+f8p,Helvetica+jLM -N
# colour bar, legend, credit
gmt colorbar -Cdep.cpt -Dx0c/-1.45c+w5.5c/0.25c+h+jTL -Bxa10f5+l"Hypocentre depth (km)" -Xa${X0}c -Ya${Y0}c
cat > leg.txt << END
S 0.25c c 0.18c gray60 0.2p,black 0.5c Event (size = Mw, colour = depth)
S 0.25c - 0.5c - 0.8p,black 0.6c Cumulative moment (right axis; scale matches Mw)
END
gmt legend leg.txt -Dx6.6c/-1.15c+w7.2c+jTL -F+gwhite+p0.4p,gray40+r0.06c -Xa${X0}c -Ya${Y0}c --FONT_ANNOT_PRIMARY=7.5p
gmt text -R0/15.3/0/1 -JX15.3c/1c -Xa${X0}c -Ya$(calc "$Y0-3.35")c -N -F+f8p,Helvetica,black+jTL << END
0 1.0 Seismicity: USGS ComCat 1964-2026, M >= 3.5, crustal (<= 40 km), within 0.5@. of the Sagaing Fault trace, not declustered.
0 0.6 Groups 1-4 after the segmentation of Wang et al. (2014); N = events per epoch; @~S@~M@-0@- given as an Mw-equivalent.
0 0.2 Software: GMT 6.6.0, Python 3. Source: author.
END
gmt end
