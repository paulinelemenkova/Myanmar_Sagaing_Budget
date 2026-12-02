# Myanmar_Sagaing_Budget

Scripted inversion-free reconstruction of the seismic moment budget of a dextral transform boundary, with the release partitioned onto eight segments and tested against geodetic loading.

## Synopsis

A reproducible, stateless pipeline that fuses FDSN-harvested hypocentral catalogues, centroid moment-tensor solutions and kinematic slip-rate priors into a segment-resolved moment budget, χ = ΣM₀ / (μ L W ṡ Δt). Uncertainty is propagated by Monte Carlo sampling of epistemic and aleatory terms.

Magnitude homogenisation follows orthogonal-regression scaling to Mw. Declustering uses Gardner–Knopoff space–time windows, and completeness Mc(t) comes from maximum curvature with bootstrap resampling and b-value stability. b-values are maximum-likelihood Aki–Utsu estimates with Shi–Bolt variance, and aftershock decay is fitted by a modified-Omori (Ogata) likelihood. Depth structure is a kernel-density hypocentral distribution with bootstrapped D10/D90 seismogenic bounds.

Rendering is in GMT 6.6 modern mode: hillshaded SRTM15+ relief, DCW clipping, perceptually ordered CPTs, `meca` beach balls and log-scaled stacked panels. Schematic layout uses Matplotlib, with every pen at or below 0.8 pt.

## Execution

```bash
python3 scripts/prep_data.py && bash scripts/fig_studyarea.sh
python3 scripts/prep_rupture.py && bash scripts/fig_rupture_history.sh
python3 scripts/prep_catalogue.py && bash scripts/fig_catalogue.sh
python3 scripts/prep_budget.py && bash scripts/fig_budget_bars.sh
python3 scripts/prep_timeseries.py && bash scripts/fig_timeseries_stack.sh
python3 scripts/fetch_isc_mt.py && python3 scripts/prep_rest.py && \
  for f in depth_profiles aftershocks_2025 deficit_map; do bash scripts/fig_$f.sh; done
python3 scripts/fig_workflow.py
```

Requires Python ≥ 3.10 (NumPy, SciPy), GMT ≥ 6.4 and network access to the FDSN web services, the GMT remote-data server and the GEM fault repository.

## Provenance

USGS ComCat · ISC Bulletin · GEM Global Active Faults · SRTM15+ · published rupture extents.

## Citation

Lemenkova, P. *Seismic Moment Budget and Segment Release History of the Sagaing Fault, Myanmar.* Manuscript submitted to *Tectonics* (AGU).
