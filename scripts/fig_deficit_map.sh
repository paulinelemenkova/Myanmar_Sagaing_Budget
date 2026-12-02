#!/usr/bin/env bash
# fig_deficit_map.sh -- Myanmar_A, residual moment deficit along the Sagaing Fault after 2025 (GMT 6.6).
# Tables from prep_rest.py (strips, profile), traces from prep_data.py, mechanisms from fetch_isc_mt.py.
# All lines <= 0.8 pt.
IN=${IN:-tab}; OUT=${OUT:-.}
calc() { awk "BEGIN{print $1}"; }
R=-R94.6/98.4/16.2/27.0; J=-JM5.4c
H=$(gmt mapproject $R $J -Wh)
gmt begin $OUT/fig_deficit_map png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 7.5p,Helvetica,black FONT_LABEL 8p,Helvetica,black MAP_FRAME_TYPE plain \
        MAP_FRAME_PEN 0.7p,black MAP_TICK_LENGTH_PRIMARY 3.5p MAP_TICK_LENGTH_SECONDARY 2p \
        MAP_GRID_PEN_PRIMARY 0.3p,white@20 FORMAT_GEO_MAP ddd:mmF MAP_ANNOT_OFFSET_PRIMARY 2.5p
gmt grdcut @earth_relief_15s $R -Grelief.nc
gmt grdgradient relief.nc -A315 -Nt0.7 -Gshade.nc
gmt makecpt -Cgeo -T-4000/5000 -H > topo.cpt
gmt makecpt -Cjet -T6.0/7.5/0.1 -H > def.cpt
gmt grdimage relief.nc $R $J -Ctopo.cpt -Ishade.nc -t50 -X1.4c -Y4.6c
gmt coast -Di -W0.25p,gray30 -N1/0.5p,gray20,4_2:0 -Ir/0.25p,dodgerblue3
gmt basemap -Bxa1f0.5g1 -Bya1f0.5g1 -BWSne
# deficit strips (colour = Mw-equivalent of the residual deficit), surplus strips grey
gmt plot $IN/strips_sur.txt -Ggray80 -W0.4p,gray30
gmt plot $IN/strips.txt -Cdef.cpt -W0.4p,black -L
gmt plot sag_N.txt -W0.5p,black
gmt plot sag_C.txt -W0.5p,black
gmt plot sag_S.txt -W0.5p,black
gmt plot $IN/segticks.txt -W0.8p,black
# focal mechanisms Mw >= 6: crustal (red) and intermediate-depth (blue); offset with leader lines
awk '$3<40 {print}' mt.txt | sort -k2 -g | awk '{x=(NR%2)?$1+0.8:$1+1.35; if(x>98.1)x=$1-0.95; y=(NR%2)?$2-0.12:$2+0.12; printf "%s %s %s %s %s %s %s %s %s %d_Mw%.1f\n",$1,$2,$3,$4,$5,$6,$7,x,y, 1970+($8/3.15576e10), $7}' > mt_c.txt
awk '$3>=40 {printf "%s %s %s %s %s %s %s %s %s %d_Mw%.1f\n",$1,$2,$3,$4,$5,$6,$7,$1,$2, 1970+($8/3.15576e10), $7}' mt.txt > mt_d.txt
sed -i 's/_/ /' mt_c.txt mt_d.txt
gmt meca mt_c.txt -Sa0.42c+f5.5p,Helvetica -Gred3 -Ewhite -W0.3p,black -A0.4p,black+s0.06c
gmt meca mt_d.txt -Sa0.42c+f5.5p,Helvetica -Gnavy -Ewhite -W0.3p,black -A0.4p,black+s0.06c
echo "a" | gmt text -F+cTL+f10p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.1c/-0.1c
gmt colorbar -Cdef.cpt -DJBC+o0c/0.7c+w5.4c/0.25c+h -Bxa0.5f0.1+l"Residual deficit (Mw-equivalent)"
# ================= (b) coupling per segment, latitude aligned with the map
gmt basemap -R0/400/16.2/27.0 -JX4.2c/${H}c -X5.7c -Bxa100f50g100+l"Coupling @~c@~ (%)" -Byf0.5 -BwSne \
  --MAP_GRID_PEN_PRIMARY=0.3p,gray80,2_2:0
echo -e "100 16.2\n100 27.0" | gmt plot -W0.6p,black,4_2:0
while read a b nm c16 c50 c84 d; do
  y1=$(calc "$a+0.04"); y2=$(calc "$b-0.04"); x=$(calc "($c50>400)?400:$c50")
  if [ "$d" == "nan" ]; then F=gray80; else F=$(awk -v z=$d '!/^[#BFN]/ && $1<=z+1e-6 && z<$3 {print $2; exit}' def.cpt); fi
  printf "0 %s\n%s %s\n%s %s\n0 %s\n" $y1 $x $y1 $x $y2 $y2 | gmt plot -G$F -W0.4p,black
  ym=$(calc "($a+$b)/2"); hi=$(calc "($c84>400)?400:$c84")
  printf ">\n%s %s\n%s %s\n" $c16 $ym $hi $ym | gmt plot -W0.6p,black
  if [ $(calc "($c84>400)?1:0") -eq 1 ]; then echo "394 $ym 0 0.25" | gmt plot -Sv0.18c+e+a45 -W0.6p,black -Gblack -N; fi
  if [ "$d" == "nan" ]; then L="surplus"; else L="M@-w@- $(printf %.1f $d)"; fi
  echo "6 $(calc "$b-0.06") ${nm//_/ }" | gmt text -F+f6.5p,Helvetica+jLT -Gwhite@20 -C0.03c/0.02c
  echo "$ym $L" | awk '{$1=$1; print 398, $0}' | gmt text -F+f6.5p,Helvetica-Bold+jRM -Gwhite@20 -C0.03c/0.02c
done < $IN/prof_def.txt
echo "b" | gmt text -F+cTL+f10p,Helvetica-Bold -Gwhite -W0.4p,black -C0.08c/0.05c -D0.1c/-0.1c
cat > leg.txt << END
N 2
S 0.25c r 0.45c/0.2c gray80 0.4p,gray30 0.55c Released > accumulated (surplus)
S 0.25c - 0.45c - 0.8p,black 0.55c Segment boundary (Wang et al., 2014)
S 0.25c c 0.3c red3 0.3p,black 0.55c Mw @~\263@~ 6, depth < 40 km
S 0.25c c 0.3c navy 0.3p,black 0.55c Mw @~\263@~ 6, depth @~\263@~ 40 km
END
gmt legend leg.txt -Dx-5.7c/-2.15c+w10.1c+jTL -F+gwhite+p0.4p,gray40+r0.06c --FONT_ANNOT_PRIMARY=6.8p
gmt text -R0/10.1/0/1 -JX10.1c/1c -X-5.7c -Y-4.35c -N -F+f7p,Helvetica,black+jTL << END
0 1.0 Deficit = geodetic accumulation since 1900 minus released moment (moment-budget figure);
0 0.6 coupling medians with 16th-84th percentiles. Mechanisms: USGS ComCat moment tensors.
0 0.2 Relief: SRTM15+ v2.7. Software: GMT 6.6.0, Python 3. Source: author.
END
gmt end
