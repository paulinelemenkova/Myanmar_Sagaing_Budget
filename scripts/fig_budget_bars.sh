#!/usr/bin/env bash
# fig_budget_bars.sh -- Myanmar_A, segment moment budget as Figure-6-type horizontal stacked bars (GMT 6.6).
# Input: budget.txt from prep_budget.py. All lines <= 0.8 pt.
IN=${IN:-.}; OUT=${OUT:-.}
C_PRE=30/110/220; C_25=230/40/30; XM=400; XE=620
awk '!/^#/' $IN/budget.txt | awk '
  BEGIN{y=0} { if($2!=g){ y--; print "H", y, $2; g=$2 } y--; print "S", y, $0 }' > rows.txt
NR=$(awk '{n++} END{print n}' rows.txt)
YB=$(( -NR - 1 ))
R=-R0/${XM}/${YB}/0; J=-JX10c/$(echo "$NR" | awk '{print 0.62*$1+0.3}')c
gmt begin $OUT/fig_budget_bars png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 8p,Helvetica,black FONT_LABEL 9p,Helvetica,black MAP_FRAME_PEN 0.7p,black \
        MAP_TICK_LENGTH_PRIMARY 4p MAP_TICK_LENGTH_SECONDARY 2p MAP_GRID_PEN_PRIMARY 0.3p,gray80,2_2:0
gmt basemap $R $J -Bxa50f10g50+l"Seismic moment released since 1900 (% of geodetic accumulation)" -BS
echo -e "100 0\n100 $YB" | gmt plot -W0.6p,black,4_2:0
# group header bands across plot and table columns
awk '$1=="H"{printf ">\n0 %f\n'$XE' %f\n'$XE' %f\n0 %f\n", $2-0.42,$2-0.42,$2+0.42,$2+0.42}' rows.txt | gmt plot -Ggray92 -N
awk '$1=="H"{print 3, $2, $3 " segments"}' rows.txt | gmt text -F+f8p,Helvetica-Bold+jLM
h=0.3
# stacked bars: released 1900-2024 (blue), released in 2025 (red); outline = geodetic budget (100 %)
awk -v h=$h '$1=="S" && $6>0 {p=($6<'$XM')?$6:'$XM'; printf ">\n0 %f\n%f %f\n%f %f\n0 %f\n", $2-h,p,$2-h,p,$2+h,$2+h}' rows.txt | gmt plot -G$C_PRE
awk -v h=$h '$1=="S" && $7>0 {p=$6; q=$6+$7; if(q>'$XM')q='$XM'; printf ">\n%f %f\n%f %f\n%f %f\n%f %f\n", p,$2-h,q,$2-h,q,$2+h,p,$2+h}' rows.txt | gmt plot -G$C_25
awk -v h=$h '$1=="S"{printf ">\n0 %f\n100 %f\n100 %f\n0 %f\n0 %f\n", $2-h,$2-h,$2+h,$2+h,$2-h}' rows.txt | gmt plot -W0.6p,black
# coupling: median tick and 16th-84th bar (arrow where it leaves the axis)
awk '$1=="S" && $10>0 {hi=($10>'$XM')?'$XM':$10; printf ">\n%s %f\n%s %f\n>\n%s %f\n%s %f\n", $8,$2,hi,$2, $8,$2-0.12,$8,$2+0.12; if($10<='$XM') printf ">\n%s %f\n%s %f\n", $10,$2-0.12,$10,$2+0.12}' rows.txt | gmt plot -W0.6p,black
awk '$1=="S" && $10>'$XM' {print '$XM'-6, $2, 0, 0.3}' rows.txt | gmt plot -Sv0.2c+e+a45 -W0.6p,black -Gblack -N
awk '$1=="S" && $9>0 && $9<='$XM' {print $9, $2}' rows.txt | gmt plot -Sy0.32c -W0.8p,black
# in-bar percentage labels where the part is wide enough
awk '$1=="S" && $6>=16 {x=($6<'$XM')?$6:'$XM'; printf "%f %f %.0f%%\n", x/2, $2, $6}' rows.txt | gmt text -F+f7p,Helvetica-Bold,white+jCM
awk '$1=="S" && $7>=16 {printf "%f %f %.0f%%\n", $6+$7/2, $2, $7}' rows.txt | gmt text -F+f7p,Helvetica-Bold,white+jCM
# segment names (left)
awk '$1=="S"{n=$3; gsub("_"," ",n); printf "-4 %f %s (%d km)\n", $2, n, $5}' rows.txt | gmt text -F+f8p,Helvetica+jRM -N
# table columns (right): coupling and residual deficit
awk '$1=="S"{printf "%d %f %.0f%% (%.0f-%.0f)\n", '$XM'+12, $2, $9, $8, $10}' rows.txt | gmt text -F+f8p,Helvetica+jLM -N
awk '$1=="S"{if($12!="nan") d=sprintf("M@-w@- %.1f", $12); else d=($9>100)?"surplus":"-"; printf "%d %f %s\n", '$XE'-4, $2, d}' rows.txt | \
  gmt text -F+f8p,Helvetica-Bold+jRM -N
gmt text -F+f7.5p,Helvetica-Oblique,gray25+j -N << END
$((XM+12)) 0.15 LB @~c@~ (16th-84th)
$((XE-4)) 0.15 RB Residual deficit
END
cat > leg.txt << END
N 2
S 0.3c r 0.5c/0.25c $C_PRE - 0.7c Released 1900-2024
S 0.3c r 0.5c/0.25c $C_25 - 0.7c Released in 2025 (Mw 7.7)
S 0.3c r 0.5c/0.25c white 0.6p,black 0.7c Geodetic accumulation since 1900 (= 100%)
S 0.3c y 0.3c - 0.8p,black 0.7c Coupling @~c@~: median, 16th-84th bar
END
gmt legend leg.txt -Dx-3.7c/-1.35c+w15.2c+jTL -F+gwhite+p0.4p,gray40+r0.06c --FONT_ANNOT_PRIMARY=7.5p
gmt text -R0/15/0/1 -JX15c/1c -X-3.7c -Y-3.4c -N -F+f8p,Helvetica,black+jTL << END
0 1.0 Ruptures: Wang et al. (2014); 2025 rupture: Li et al. (2025); M >= 5 crustal events: USGS ComCat.
0 0.6 Moment split by along-strike overlap; Monte Carlo (20,000 draws) over slip rate, width and Mw.
0 0.2 Software: GMT 6.6.0, Python 3. Source: author.
END
gmt end
