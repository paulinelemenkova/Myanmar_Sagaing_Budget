#!/usr/bin/env bash
# fig_depth_profiles.sh -- Myanmar_A, Figure-3-type paired depth profiles (GMT 6.6). Tables from prep_rest.py.
# All lines <= 0.8 pt.
IN=${IN:-tab}; OUT=${OUT:-.}
calc() { awk "BEGIN{print $1}"; }
X0=1.4; Y0=4.4; WP=1.85; GP=0.12; GG=0.55; H=8.0; ZMAX=45
NAMES=("Bago-Pyu" "Nay Pyi Taw-Meiktila" "Sagaing-Tawma-In Daw" "Mawlu-northern splays")
LET=(A B C D)
gmt begin $OUT/fig_depth_profiles png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 7.5p,Helvetica,black FONT_LABEL 8p,Helvetica,black MAP_FRAME_PEN 0.7p,black \
        MAP_TICK_LENGTH_PRIMARY 3p MAP_TICK_LENGTH_SECONDARY 1.5p MAP_GRID_PEN_PRIMARY 0.3p,gray80,2_2:0 \
        MAP_ANNOT_OFFSET_PRIMARY 2p MAP_LABEL_OFFSET 3p
i=0
for k in 3 2 1 0; do                                   # north (A) to south (D)
  XL=$(calc "$X0+$i*(2*$WP+$GP+$GG)"); XR=$(calc "$XL+$WP+$GP")
  read _ N a10 m10 b10 a90 m90 b90 <<< "$(awk -v k=$k '$1==k' $IN/depth_stats.txt)"
  b10=$(calc "($b10-$a10<0.6)?$a10+0.6:$b10"); b90=$(calc "($b90-$a90<0.6)?$a90+0.6:$b90")
  for XX in $XL $XR; do
    if [ "$XX" == "$XL" ]; then RR=-R0/25/0/$ZMAX; else RR=-R0/1/0/$ZMAX; fi
    gmt basemap $RR -JX${WP}c/-${H}c -Xa${XX}c -Ya${Y0}c -B+gwhite -B0
    printf "0 %s\n1e3 %s\n1e3 %s\n0 %s\n" $a10 $a10 $b10 $b10 | gmt plot $RR -JX${WP}c/-${H}c -Xa${XX}c -Ya${Y0}c -Ggray85
    printf "0 %s\n1e3 %s\n1e3 %s\n0 %s\n" $a90 $a90 $b90 $b90 | gmt plot $RR -JX${WP}c/-${H}c -Xa${XX}c -Ya${Y0}c -Ggray62
  done
  # ---- left: event density (blue) and cumulative moment (black, top axis)
  if [ $i -eq 0 ]; then
    gmt basemap -R0/25/0/$ZMAX -JX${WP}c/-${H}c -Xa${XL}c -Ya${Y0}c -Bxa10f5g10+l"Events (%/km)" -Bya10f2g10+l"Depth (km)" -BWS
  else
    gmt basemap -R0/25/0/$ZMAX -JX${WP}c/-${H}c -Xa${XL}c -Ya${Y0}c -Bxa10f5g10+l"Events (%/km)" -Bya10f2g10 -BwS
  fi
  gmt plot $IN/dens_$k.txt -R0/25/0/$ZMAX -JX${WP}c/-${H}c -Xa${XL}c -Ya${Y0}c -W0.8p,30/90/200 -i1,0
  gmt plot $IN/hist_$k.txt -R0/25/0/$ZMAX -JX${WP}c/-${H}c -Xa${XL}c -Ya${Y0}c -Sc0.12c -G30/90/200 -W0.3p,white -i1,0
  gmt plot $IN/cmom_$k.txt -R0/1/0/$ZMAX -JX${WP}c/-${H}c -Xa${XL}c -Ya${Y0}c -W0.8p,black -i1,0 -Ay \
    -Bxa0.5f0.1+l"@~S@~M@-0@- frac." -BN
  # ---- right: depth CDF with bootstrap ribbon (red) and regional CDF (dashed)
  awk '{print $2, $1}' $IN/cdf_$k.txt > c16.tmp
  awk '{print $4, $1}' $IN/cdf_$k.txt | awk '{a[NR]=$0} END{for(j=NR;j>0;j--) print a[j]}' > c84.tmp
  cat c16.tmp c84.tmp | gmt plot -R0/1/0/$ZMAX -JX${WP}c/-${H}c -Xa${XR}c -Ya${Y0}c -G230/50/40@60
  gmt plot $IN/cdf_$k.txt -R0/1/0/$ZMAX -JX${WP}c/-${H}c -Xa${XR}c -Ya${Y0}c -W0.8p,200/30/25 -i3,0
  gmt plot $IN/cdf_all.txt -R0/1/0/$ZMAX -JX${WP}c/-${H}c -Xa${XR}c -Ya${Y0}c -W0.6p,black,3_2:0 -i1,0
  gmt basemap -R0/1/0/$ZMAX -JX${WP}c/-${H}c -Xa${XR}c -Ya${Y0}c -Bxa0.5f0.1g0.5+l"CDF" -Byf2g10 -BwSne
  gmt text -R0/1/0/$ZMAX -JX${WP}c/-${H}c -Xa${XR}c -Ya${Y0}c -F+f6.5p,Helvetica+jRB -Gwhite@20 -C0.03c/0.02c << END
0.97 43.6 N = $N
0.97 41.2 D@-90@- = $m90 km
END
  # ---- header
  echo "0 1 ${LET[$i]}" | gmt text -R0/1/0/1 -JX$(calc "2*$WP+$GP")c/0.5c -Xa${XL}c -Ya$(calc "$Y0+$H+0.75")c \
    -F+f9p,Helvetica-Bold+jLB -N
  echo "0.27 1 ${NAMES[$k]}" | gmt text -R0/1/0/1 -JX$(calc "2*$WP+$GP")c/0.5c -Xa${XL}c -Ya$(calc "$Y0+$H+0.75")c \
    -F+f7p,Helvetica+jLB -N
  i=$((i+1))
done
# legend and credit
cat > leg.txt << END
N 3
S 0.25c - 0.5c - 0.8p,30/90/200 0.6c Event density (kernel, h = 2 km)
S 0.25c c 0.12c 30/90/200 0.3p,white 0.6c 2.5-km histogram
S 0.25c - 0.5c - 0.8p,black 0.6c Cumulative moment (top axis)
S 0.25c - 0.5c - 0.8p,200/30/25 0.6c Depth CDF, median
S 0.25c r 0.5c/0.22c 230/50/40@60 - 0.6c 16th-84th percentile
S 0.25c - 0.5c - 0.6p,black,3_2:0 0.6c All groups
S 0.25c r 0.5c/0.22c gray85 - 0.6c D@-10@- (16th-84th)
S 0.25c r 0.5c/0.22c gray62 - 0.6c D@-90@- seismogenic base
END
gmt legend leg.txt -Dx${X0}c/$(calc "$Y0-1.25")c+w16.2c+jTL -F+gwhite+p0.4p,gray40+r0.06c -Xa0c -Ya0c --FONT_ANNOT_PRIMARY=7p
gmt text -R0/16.2/0/1 -JX16.2c/1c -Xa${X0}c -Ya$(calc "$Y0-3.95")c -N -F+f7.5p,Helvetica,black+jTL << END
0 1.0 Hypocentres: ISC Bulletin 1964-2025 (crustal, <= 45 km), within 0.5@. of the Sagaing Fault; fixed depths (0, 1, 10, 33, 35 km) removed.
0 0.6 D@-10@-, D@-90@-: 10th and 90th depth percentiles, 1,000 bootstrap resamples. Groups A-D, north to south (Wang et al., 2014).
0 0.2 Software: GMT 6.6.0, Python 3. Source: author.
END
gmt end
