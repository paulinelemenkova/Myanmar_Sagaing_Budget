#!/usr/bin/env bash
# fig_studyarea.sh -- Myanmar_A Figure 1: study-area map of Myanmar and the Sagaing Fault.
# GMT 6 modern mode. Inputs (same folder): eq.txt (lon lat depth mag; USGS ComCat M>=4.5),
# f_*.txt (GEM GAF faults by type), sag_N/C/S.txt (Sagaing Fault traces), pb_sub.txt, pb_oth.txt
# (Bird 2003 plate boundaries from GEM GAF). Relief: @earth_relief_15s (SRTM15+ v2.7).
IN=${IN:-.}; OUT=${OUT:-.}
R=-R91/102/9/29.5
J=-JM10c
H=$(gmt mapproject $R $J -Wh)
gmt begin $OUT/fig_studyarea png,pdf A+m0.2c,E300
gmt set FONT_ANNOT_PRIMARY 8p,Helvetica,black FONT_LABEL 9p,Helvetica,black FONT_TITLE 11p,Helvetica-Bold,black \
        MAP_FRAME_TYPE plain MAP_FRAME_PEN 0.7p,black MAP_GRID_PEN_PRIMARY 0.3p,white@20 \
        MAP_TICK_LENGTH_PRIMARY 4p MAP_TICK_LENGTH_SECONDARY 2p FORMAT_GEO_MAP ddd:mmF \
        MAP_ANNOT_OFFSET_PRIMARY 3p COLOR_NAN white
# ---- relief grid, shading, palettes
gmt grdcut @earth_relief_15s $R -Grelief.nc
gmt grdgradient relief.nc -A315 -Nt0.75 -Gshade.nc
gmt makecpt -Cgeo -T-5000/6000 -H > topo.cpt
gmt makecpt -Cturbo -T0/200/10 -I -H > depth.cpt
gmt coast $R -EMM -M -Di > mm.txt
# ---- faded neighbours, then Myanmar at full opacity (DCW clip)
gmt grdimage relief.nc $R $J -Ctopo.cpt -Ishade.nc -t45
gmt clip mm.txt
gmt grdimage relief.nc -Ctopo.cpt -Ishade.nc
gmt clip -C
gmt coast -Di -W0.25p,gray20 -N1/0.7p,gray15,4_2:0 -A100 -Ir/0.25p,dodgerblue3
# ---- frame + white graticule
gmt basemap -Bxa2f0.5g2 -Bya2f0.5g2 -BWSne
# ---- analysis window of later figures
gmt plot -W0.7p,black,6_3:0 -A << END
94.5 15.5
98.5 15.5
98.5 27.0
94.5 27.0
94.5 15.5
END
# ---- plate boundaries and active faults
gmt plot $IN/pb_sub.txt -W0.8p,black -Sf0.6c/0.12c+l+t -Gblack
gmt plot $IN/pb_oth.txt -W0.8p,black
gmt plot $IN/f_Dextral.txt   -W0.4p,gray15
gmt plot $IN/f_Sinistral.txt -W0.4p,gray40
gmt plot $IN/f_Reverse.txt   -W0.4p,gray15 -Sf0.35c/0.06c+l+t -Ggray15
gmt plot $IN/f_Normal.txt    -W0.4p,gray15
gmt plot $IN/f_Other.txt     -W0.35p,gray40
# ---- seismicity: colour = depth, size = magnitude
gmt plot $IN/eq.txt -Cdepth.cpt -Sc -W0.15p,black -i0,1,2,3+s0.07+o-0.255
# Sagaing Fault sections, drawn above the seismicity
gmt plot $IN/sag_N.txt -W0.8p,magenta3
gmt plot $IN/sag_C.txt -W0.8p,black
gmt plot $IN/sag_S.txt -W0.8p,blue3
# 2025 Mw 7.7 epicentre
echo "95.9363 22.011" | gmt plot -Sa0.55c -Gyellow -W0.6p,black
echo "96.05 22.15 2025 Mw 7.7" | gmt text -F+f8p,Helvetica-Bold,black+jLB -Gwhite@25 -C0.05c/0.03c -D0.25c/0.08c
# ---- cities
gmt plot -Ss0.16c -Gwhite -W0.6p,black << END
96.08 21.97
96.13 19.75
96.17 16.84
97.40 25.38
92.90 20.15
END
gmt text -F+f8p,Helvetica,black+j -Gwhite@30 -C0.04c/0.03c << END
95.85 21.80 RM Mandalay
96.30 19.75 LM Nay Pyi Taw
96.32 16.84 LM Yangon
97.57 25.38 LM Myitkyina
92.75 20.15 RM Sittwe
END
# ---- water, plates, regions, neighbours
gmt text -F+f10p,Helvetica-Oblique,white+j << END
92.15 15.30 CM Bay of
92.15 14.85 CM Bengal
96.20 12.40 CM Andaman
96.20 11.95 CM Sea
END
gmt text -F+f9p,Helvetica-Bold,white+j << END
91.62 13.15 CM India
91.62 12.75 CM Plate
END
gmt text -F+f9p,Helvetica-Bold,black+j -Gwhite@40 -C0.05c/0.03c << END
94.70 20.85 CM Burma Plate
100.20 18.40 CM Sunda Plate
END
gmt text -F+f8p,Helvetica-Oblique,black+j+a78 -Gwhite@40 -C0.04c/0.03c << END
93.05 22.20 CM Indo-Burman Ranges
END
gmt text -F+f8p,Helvetica-Oblique,black+j -Gwhite@40 -C0.04c/0.03c << END
98.30 21.40 CM Shan Plateau
95.15 18.45 CM Central Myanmar Basin
END
gmt text -F+f9p,Helvetica,gray20+j << END
91.95 23.30 CM Bangladesh
92.60 25.90 CM India
99.60 26.50 CM China
101.40 20.40 CM Laos
99.70 15.40 CM Thailand
END
gmt text -F+f8p,Helvetica-Bold,black+jLB -Gwhite@30 -C0.05c/0.03c << END
94.62 27.18 Analysis window
END
# ---- scale bar + north arrow (over the Bay of Bengal)
gmt basemap -Lg92.35/16.6+c19+w200k+f+lkm -Fl+gwhite@25+p0.4p,gray50+c0.05c --FONT_ANNOT_PRIMARY=8p --FONT_LABEL=8p
gmt basemap -Tdg92.35/18.4+w0.8c+f1+l,,,N --FONT_TITLE=8p
# ---- legend (Gulf of Thailand)
cat > legend.txt << END
G 0.05c
S 0.25c - 0.6c - 0.8p,magenta3 0.7c Sagaing F., north
S 0.25c - 0.6c - 0.8p,black 0.7c Sagaing F., central
S 0.25c - 0.6c - 0.8p,blue3 0.7c Sagaing F., south
S 0.25c - 0.6c - 0.4p,gray15 0.7c Active fault (GEM)
S 0.3c f+l+t 0.6c/0.1c black 0.8p,black 0.7c Subduction front
S 0.25c a 0.35c yellow 0.6p,black 0.7c 2025 Mw 7.7
S 0.25c c 0.11c gray70 0.15p,black 0.7c M 5
S 0.25c c 0.25c gray70 0.15p,black 0.7c M 7
END
gmt legend legend.txt -DjBR+w3.4c+o0.15c/0.15c -F+gwhite@15+p0.4p,gray40+r0.08c --FONT_ANNOT_PRIMARY=8p
# ---- locator globe (top left, over NE India)
gmt inset begin -DjTL+w2.6c+o0.15c/0.15c
  gmt coast -Rg -JG96.5/20/2.6c -Dc -A5000 -Glightgoldenrod2 -Ssteelblue2 -W0.1p,gray40 -EMM+gred3 -Bg -B+n --MAP_FRAME_PEN=0.6p,black --MAP_GRID_PEN_PRIMARY=0.2p,gray60
gmt inset end
# ---- colour bars: depth (right, full map height) and elevation (bottom, full map width)
gmt colorbar -Cdepth.cpt -DJRM+w${H}c/0.3c+o0.25c/0c+mc -Bxa50f10+l"Hypocentre depth (km)" -G0/200 -Np
gmt colorbar -Ctopo.cpt -DJBC+o0c/0.75c+w10c/0.3c+h+e -Bxa2000f500+l"Elevation / bathymetry (m)" -Np
# ---- credit (wrapped to map width)
gmt text -R0/10/0/1 -JX10c/1c -Y-2.95c -N -F+f8p,Helvetica,black+jTL << END
0 1.0 Relief: SRTM15+ v2.7 (15 arc-sec); seismicity: USGS ComCat 1964-2026, M >= 4.5;
0 0.6 faults: GEM Global Active Faults; plate boundaries: Bird (2003). Mercator projection.
0 0.2 Software: GMT 6.6.0. Source: author.
END
gmt end
