# When and where do kangaroo crashes happen in Victoria? (SQL + Python)

**I tested my [Kangaroo Collision Predictor](https://github.com/mahparanurenishfer/kangaroo-collision-predictor) idea against 14 years of real Victorian police crash records (2012 to 2025, 202,000+ crashes).**

![Hotspots](images/hotspots.png)

## Key findings
- **1,433 kangaroo/wallaby crashes**, now averaging **143 a year since 2023**, up **65%** on the 2012-2020 average.
- **61%** happen at dusk, dawn or in the dark, compared with **30%** of other crashes. **36%** are on dark roads with no street lights, compared with 5%.
- Sharp peaks at **6am and 6pm**.
- **58%** are in 100 km/h+ zones (vs 15% of other crashes), and **87%** are in rural Victoria.
- **4 of the top 6 council areas** (Greater Bendigo, Mitchell, Macedon Ranges, Hume) are exactly where the original pitch proposed a pilot. Together they account for **24%** of all kangaroo crashes.

## What it means for the product
| Finding | Design decision |
|---|---|
| Most crashes happen in low light, on unlit roads | Thermal cameras, not standard CCTV |
| Two short daily peak windows | Time-based alerts at dawn and dusk to avoid alert fatigue |
| High-speed rural roads | Prioritise 100 km/h corridors on the rural fringe |
| Clear hotspots | Pilot in Bendigo, Mitchell, Macedon Ranges and Hume |
| Rising trend | The problem is growing, which makes the case for funding now |

## Charts
| Rising trend | Dawn and dusk peaks |
|---|---|
| ![By year](images/by_year.png) | ![By hour](images/by_hour.png) |

| Light conditions | Where they happen |
|---|---|
| ![By light](images/by_light.png) | ![Map](images/map.png) |

## How it works
| Step | File | What it does |
|---|---|---|
| 1 | [`sql/01_build.sql`](sql/01_build.sql) | Joins the crash, location and detailed-code tables, removes duplicate location rows with `QUALIFY ROW_NUMBER()`, decodes light conditions, and flags kangaroo/wallaby crashes |
| 2 | [`sql/02_analysis.sql`](sql/02_analysis.sql) | Compares kangaroo crashes with all other crashes by year, hour, light, speed zone, area and council, using `COUNT(*) FILTER` and window functions |
| 3 | [`notebooks/kangaroo_crash_analysis.ipynb`](notebooks/kangaroo_crash_analysis.ipynb) | Runs the SQL in DuckDB, builds the charts and writes up the findings |

## Run it yourself
```bash
pip install -r requirements.txt
python src/download_data.py
jupyter notebook notebooks/kangaroo_crash_analysis.ipynb
```

## Data and limitations
- **Source:** [Victoria Road Crash Data](https://discover.data.vic.gov.au/dataset/victoria-road-crash-data), Department of Transport and Planning, licensed CC BY 4.0.
- These are **police-reported crashes**, mostly where someone was injured. Insurers see far more kangaroo strikes (RACV reports 23,000+ claims since 2021), so these numbers understate the true volume, but the timing and location patterns still hold.
- Locations are recorded at the nearest road node. 2026 is excluded because the year is incomplete.

## Skills shown
SQL (joins, CTEs, window functions, `QUALIFY`, `FILTER`) · Python (pandas, Matplotlib) · geospatial plotting · hypothesis testing against real data · turning analysis into product decisions
