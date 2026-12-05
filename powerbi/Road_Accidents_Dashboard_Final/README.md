# Road Accidents Dashboard: Power BI Project (PBIP)

Improved version of `Road_Accidents_Dashboard.pbix`, built on **your existing Gold warehouse** (`road_accidents_dw`, schema `gold`, `localhost:5434`) and the same star schema (1 fact + 4 dimensions, 4 many-to-one relationships).

> **Status: this is a Power BI Project, not a finished `.pbix`.**
> A `.pbix` stores its data model in a proprietary compressed format that can only be written by Power BI Desktop (Windows). It could not be produced or opened in the environment where this project was generated, so no `.pbix` is provided. Producing one from this project takes about two minutes (below). No `.pbix` was faked.

## 1. Create `Road_Accidents_Dashboard_Final.pbix` (≈ 2 minutes)

1. Start the database: `docker compose up -d` (PostgreSQL must answer on `localhost:5434`) and make sure the Airflow/SQL pipeline has built the `gold` schema.
2. Open **Power BI Desktop** (same release as your original file, 2026.10, or newer) → **File → Open report → Browse this device** → select `Road_Accidents_Dashboard_Final.pbip`.
   * If Desktop refuses to open a `.pbip` or says TMDL/PBIR is unavailable: *File → Options → Preview features* → enable **Power BI Project (.pbip) save option**, **Store semantic model using TMDL format** and **Store reports using enhanced metadata format (PBIR)**, then restart.
3. The model is empty on first open. Click **Home → Refresh**. When asked, choose **Database** credentials for `localhost:5434` and enter your PostgreSQL user and password in that dialog. Desktop stores them in your Windows credential store, **never in the project files**.
4. Go through `docs/Validation_Checklist.md` (5 minutes).
5. **File → Save as** → type **PBIX** → `Road_Accidents_Dashboard_Final.pbix`.

If step 2 or 3 shows an error, see *Troubleshooting* (section 7).

## 2. What is in this folder

```
Road_Accidents_Dashboard_Final.pbip           ← open this
Road_Accidents_Dashboard_Final.SemanticModel/ ← TMDL: tables, relationships, measures, Power Query
Road_Accidents_Dashboard_Final.Report/        ← PBIR: 4 pages, 52 visual containers, custom theme
sql/06_dashboard_reconciliation.sql           ← read-only SQL that reproduces every KPI and chart
docs/DAX_Measures.md                          ← every measure, its DAX and purpose
docs/Validation_Checklist.md                  ← expected values after refresh
```

Your original project files were not touched.

## 3. What was found in your project

| Item | Finding |
|---|---|
| Architecture | CSV → Python cleaning → `silver.accidents_clean` → Gold star schema (`sql/01,02`, rebuilt by the Airflow DAG) → Power BI. dbt also builds a parallel copy in `dbt_gold_gold`. |
| Schema read by the PBIX | `gold` (Power Query navigation `Schema = "gold"`), not the dbt schema. This project keeps `gold`; the schema name is a parameter (`GoldSchema`). |
| Model | 5 tables; relationships `fact_accidents → dim_location / dim_road / dim_vehicle / dim_time_conditions`, many-to-one, single direction, all active. Row counts: 12,316 / 14 / 797 / 1,417 / 3,875. |
| Original report | 2 pages, **no measures**, no slicers; visuals were raw "Count of accident_id"; weekdays sorted by value instead of Monday→Sunday; the time chart plotted 1,074 distinct text values (`accident_time`) as a line; overlapping visuals; header text named a city that your README does not state. |
| Data quality in Gold | `accident_area`: 239 "Unknown / Not recorded", 22 "Unknown", 20 "Unclassified / malformed source value". NULLs: vehicle type (950 accidents), junction type (887), road surface type (172). Vehicle labels such as `Lorry (41?100Q)` contain a literal `?` (character lost in the source file). `accident_time` is TEXT (`H:MM:SS`). |
| Repository layout | The ZIP is flat; the README describes folders (`src/`, `sql/`, `dbt/`, `powerbi/`...). Not an issue for the dashboard, but worth knowing when you submit. |

## 4. What changed compared with your PBIX

**Kept:** database, schema, the 5 tables, all columns, the 4 relationships (same keys, cardinality, direction).

**Changed or added, all in the Power BI layer. The database is not modified:**

* Tables renamed `gold fact_accidents` → `fact_accidents` (etc.) so DAX is readable. Same tables.
* Connection values moved to three parameters (`ServerName`, `DatabaseName`, `GoldSchema`). Defaults equal your original connection.
* Derived columns created in Power Query (no extra tables): `hour_of_day`, `hour_label`, `time_of_day_period`, `period_order`, `day_order`, `severity_order`. They exist only to sort weekdays, severities and hours correctly and to group hours into Night / Morning / Afternoon / Evening.
* SQL NULLs in descriptive text columns are shown as **"Not recorded"** instead of a blank bar. "Unknown", "Other" and the malformed-location category are **kept as they are** in the Gold data and are not merged.
* Key columns (`*_id`) hidden from the field list; relationships unaffected.
* 20 DAX measures (see `docs/DAX_Measures.md`).
* Header no longer names a city; add it back if your dataset documentation confirms it.

## 5. Dashboard map

Every page has the same header, page navigator, **5 synced slicers** (location, severity, weather, light, vehicle type) and a "Showing X of Y accidents" label.

| Page | Section | Visuals |
|---|---|---|
| **1 · Overview & KPIs** | Overview and KPIs | 5 KPI cards (total accidents, total casualties, fatal, serious injury, slight injury) with a dynamic subtitle (share of selection / casualties per accident) · Accidents by **location** (bar, sorted) · severity donut · average casualties per accident · unknown/unclassified-location share · reading guide |
| **2 · Accident Patterns** | Accident patterns | Accidents by **weekday** (Mon→Sun) · by **period of the day** · by **hour** (00→23) |
| **3 · Environment & Road** | Environmental and road conditions | Accidents by **weather** · by **light conditions** (donut) · by **road surface type** · interpretation notes |
| **4 · Vehicles & Junctions** | Vehicle and junction analysis | Accidents by **vehicle type** · by **junction type** · data notes |

* Extra tooltip fields on every chart: accidents, share of selection, total casualties, fatal accidents, average casualties per accident.
* Palette: navy header, blue bars, severity colours red / amber / teal used consistently (cards, donut).
* Charts, KPI cards, slicers and the title have alt text.

## 6. Honest limitations (also written on the dashboard)

* **No map.** The dataset has no reliable GPS coordinates. "Location" is the reported area category, shown as a bar chart.
* **No yearly or monthly trend.** There is no date or year. Time analysis is limited to weekday and time of day.
* **Counts, not risk rates.** No traffic-exposure data exists, so e.g. "Normal weather" naturally dominates.
* "Unknown" and "Unknown / Not recorded" are two separate Gold categories (22 and 239 accidents); the dashboard shows both, plus the combined share on page 1.

## 7. Troubleshooting

| Symptom | Fix |
|---|---|
| Cannot connect | Container up? Port **5434**? *Home → Transform data → Manage parameters* to change `ServerName`. |
| Looking for `dbt_gold_gold` data | Change the `GoldSchema` parameter to `dbt_gold_gold` and refresh. |
| Visuals empty before refresh | Expected: refresh once. |
| A visual shows an error icon | Hover for the message. Most likely a field-name mismatch from a different Gold build; see `docs/DAX_Measures.md`. |
| Page navigator looks plain | Select it → *Format* pane to restyle or delete it; pages remain reachable from the tabs at the bottom. |
| Weekdays or hours not in order | Check *Column tools → Sort by column* on `day_of_week` (→ `day_order`) and `hour_label` (→ `hour_of_day`). |

## 8. What was verified, and what was not

**Verified (automated, in the generation environment):**
* All 64 JSON files (report, pages, 52 visual definitions, project files) validate against Microsoft's official PBIR/PBIP JSON schemas.
* Every field referenced by a visual exists in the model (24 fields checked).
* No visual is out of bounds; no unintended overlap on any page.
* All numbers (5 KPIs, 10 chart series, 5 slicer scenarios) recomputed independently from the data inside your PBIX and **reconcile to 12,316 accidents**; the SQL script was executed on PostgreSQL 16 loaded with your own `01_create_gold_schema.sql` (primary and foreign keys enforced) and returns identical results.

**Not verified: you must check these in Power BI Desktop:**
* The project has **not been opened in Power BI Desktop** (not available here). TMDL syntax and DAX were written to the specification and reviewed, but not compiled by the engine, and the Power Query steps were not run against a live PostgreSQL connector.
* The visual **appearance** was not seen. Chart formatting details inside visuals (fonts, label positions, slicer and navigator styling) are not covered by the JSON schema; anything that looks off can be adjusted in Desktop's Format pane without affecting the data.
* The `.pbix` itself was not produced (see the status note).

If Desktop reports an error on opening or refreshing, send the exact message and the project can be corrected quickly.

## 9. Security

No password, token or connection string with credentials is stored anywhere in this project. `.gitignore` excludes Desktop's local cache and settings (`.pbi/cache.abf`, `localSettings.json`).
