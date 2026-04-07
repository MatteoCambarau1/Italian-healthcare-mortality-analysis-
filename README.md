# Italian Healthcare & Mortality Analysis — Piano di Rientro Effects

A Stata-based empirical project analyzing Italian municipal-level mortality data (2002–2018), with a focus on regional healthcare endowment and the causal effects of the **Piano di Rientro** (healthcare spending containment plans) on health outcomes and resource accessibility.

## Overview

This project examines:
- Trends in mortality across Italian municipalities by gender, age group, and geography
- Regional disparities in healthcare supply (hospital beds, doctors) within 20–30 minute travel time
- The causal impact of Piano di Rientro policies using a **Difference-in-Differences event study** with the Sun & Abraham (2021) heterogeneity-robust estimator

The analysis is structured in seven sequential parts (A–G), each as an independent Stata do-file.

---

## Repository Structure

```
.
├── doFile_puntoA.do          # (A) Female mortality time series: above/below 2002 median
├── doFile_puntoB.do          # (B) Sardinia: mortality by gender and age group (1–14, 15–49, 50–64, 75+)
├── doFile_puntoC.do          # (C) Sardinia: choropleth map of 75+ mortality change (2002–2018)
├── diFile_puntoD.do          # (D) Sardinia: cause-of-death distribution (cardiovascular, respiratory, digestive)
├── doFile_puntoE.do          # (E) National & macro-regional: mortality vs. beds within 30 min
├── doFilepuntoF.do           # (F) Event study: Piano di Rientro → beds & doctors within 20 min
├── doFilepuntoG.do           # (G) Event study: Piano di Rientro → total & over-75 mortality
├── dofilepuntoG_mortalità75.do  # (G alt) Regional-level over-75 mortality event study
├── db_mortalità.dta          # Main mortality panel dataset (municipality × year)
├── doctors_and_beds_endowment_all.dta  # Healthcare endowment dataset (beds, doctors, travel time)
└── File Utili/               # Supporting spatial and crosswalk datasets
    ├── comuni_ita.dta
    ├── comuni_ita_shp.dta
    ├── crosswalk_codcom_codreg20.dta
    └── ...
```

---

## Analysis Parts

| Part | File | Description |
|------|------|-------------|
| A | `doFile_puntoA.do` | Computes female mortality rates per 10,000 inhabitants and plots annual median time series for municipalities above/below the 2002 national median |
| B | `doFile_puntoB.do` | Analyzes total, gender-disaggregated, and age-group mortality in Sardinia; includes ASL-level boxplots |
| C | `doFile_puntoC.do` | Maps the 2002–2018 change in 75+ mortality rate by municipality in Sardinia using `spmap` |
| D | `diFile_puntoD.do` | Computes shares of cardiovascular, respiratory, and digestive deaths in Sardinia |
| E | `doFile_puntoE.do` | Correlates total mortality with hospital beds accessible within 30 min at national and macro-regional (North/Center/South/Islands) level |
| F | `doFilepuntoF.do` | Sun & Abraham event study on Piano di Rientro's effect on beds and doctors within 20 min |
| G | `doFilepuntoG.do` / `dofilepuntoG_mortalità75.do` | Sun & Abraham event study on Piano di Rientro's effect on total and over-75 mortality rates |

---

## Data

The main datasets are **not included** in this repository due to size and licensing constraints.

| Dataset | Description |
|---------|-------------|
| `db_mortalità.dta` | Municipal-level panel: deaths by age, sex, cause; population by age/sex; 2002–2018 |
| `doctors_and_beds_endowment_all.dta` | Municipal-level healthcare supply with isochrone accessibility (20 & 30 min travel time) |
| Spatial files (`File Utili/`) | Italian municipality shapefiles converted to Stata format via `spshape2dta` |

> To replicate, place the datasets in your working directory and update the `cd` path in each do-file.

---

## Methods

- **Panel data**: `xtset codcom year` (municipality × year, ~8,000 municipalities, 2002–2018)
- **DiD Event Study**: Sun & Abraham (2021) estimator via `eventstudyinteract`, with municipality and year fixed effects and region-clustered standard errors
- **Macro-regions**: North (regions 1–8), Center (9–12), South (13–18), Islands (19–20)
- **Treatment cohorts**:
  - 2007 — Campania, Lazio, Molise, Abruzzo, Sicilia, Calabria, Sardegna
  - 2009 — Puglia
  - 2010 — Piemonte
- **Control group**: Never-treated municipalities
- **Spatial mapping**: `spmap` with quantile classification (5 bins), RdBu color scheme

---

## Requirements

- **Stata** 15 or later
- Stata packages (install via `ssc install`):
  - `spmap`
  - `eventstudyinteract`
  - `coefplot`

```stata
ssc install spmap, replace
ssc install eventstudyinteract, replace
ssc install coefplot, replace
```

---

## How to Run

1. Clone the repository and place the data files in the project folder
2. Open Stata and set the working directory:
   ```stata
   cd "/your/path/to/Progetto2-Sanità"
   ```
3. Run the do-files in order:
   ```stata
   do doFile_puntoA.do
   do doFile_puntoB.do
   do doFile_puntoC.do
   do diFile_puntoD.do
   do doFile_puntoE.do
   do doFilepuntoF.do
   do doFilepuntoG.do
   ```
   > Each file is self-contained. Parts E–G generate intermediate `.dta` files used within the same script.

---

## Key Outputs

- Time series plots of female mortality by group (PNG)
- Panel charts of age-group mortality in Sardinia (PNG)
- Choropleth map of 75+ mortality variation in Sardinia (PNG)
- Bar chart of cause-of-death shares (PNG)
- Dual-axis time series: mortality vs. accessible beds (PNG)
- Event study plots for beds, doctors, and mortality rates (Stata graphs)

---

## References

- Sun, L., & Abraham, S. (2021). *Estimating dynamic treatment effects in event studies with heterogeneous treatment effects*. Journal of Econometrics, 225(2), 175–199.
- ISTAT — Italian National Institute of Statistics (mortality and population data)
- Piano di Rientro — Italian Ministry of Health spending containment plans for regional healthcare systems

---

## Course

**Economics of Information Technology** — DSBAI, University of Cagliari (UniCA)  
Academic Year 2024/2025 — Project Part B
