# Validation checklist

Use this after the first refresh in Power BI Desktop. The expected values were **computed independently** (pandas, replicating the DAX/Power Query logic) from the Gold data embedded in your original `Road_Accidents_Dashboard.pbix`, and cross-checked with `sql/06_dashboard_reconciliation.sql` run on a PostgreSQL 16 database rebuilt from your own `01_create_gold_schema.sql`. If your live database has changed since you built the PBIX, the numbers will differ: run the SQL script to get the current expected values.

## 1. KPI cards (no slicer active)

| Card | Expected |
|---|---:|
| Total accidents | 12,316 |
| Total casualties | 19,067 |
| Fatal accidents | 158 (1.3%) |
| Serious injury accidents | 1,743 (14.2%) |
| Slight injury accidents | 10,415 (84.6%) |
| Avg casualties per accident | 1.55 |
| Unknown / unclassified location | 281 accidents (2.3%) |

Sanity rule: 158 + 1,743 + 10,415 = 12,316. **Every chart's bars must also sum to 12,316** (hover or use *Show as a table*).

## 2. Slicer scenarios

Set the slicers, check the cards, then clear them. This proves the slicers filter the KPIs and every chart.

| Slicer setting | Total | Casualties | Fatal | Serious | Slight |
|---|---:|---:|---:|---:|---:|
| severity = Fatal injury | 158 | 370 | 158 | 0 | 0 |
| weather = Raining | 1,331 | 2,219 | 23 | 158 | 1150 |
| vehicle_type = Motorcycle | 177 | 280 | 3 | 29 | 145 |
| location = Residential areas + light = Darkness - lights lit | 585 | 929 | 18 | 100 | 467 |
| severity=Fatal + location=Unknown | 2 | 6 | 2 | 0 | 0 |

Also check: with *Accident severity = Fatal injury*, the header label reads "Showing 158 of 12,316 accidents".

Slicers are **synced across all four pages**: choose a value on page 1, switch page, the same selection must still be active.

## 3. Chart values (no slicer active)

### Accidents by location

| Location | Accidents |
|---|---:|
| Other | 3,819 |
| Office areas | 3,451 |
| Residential areas | 2,060 |
| Church areas | 1,060 |
| Industrial areas | 456 |
| School areas | 415 |
| Recreational areas | 328 |
| Unknown / Not recorded | 239 |
| Outside rural areas | 218 |
| Hospital areas | 121 |
| Market areas | 63 |
| Rural village areas | 44 |
| Unknown | 22 |
| Unclassified / malformed source value | 20 |

### Accidents by weekday (Monday to Sunday order)

| Weekday | Accidents |
|---|---:|
| Monday | 1,681 |
| Tuesday | 1,770 |
| Wednesday | 1,840 |
| Thursday | 1,851 |
| Friday | 2,041 |
| Saturday | 1,666 |
| Sunday | 1,467 |

### Accidents by period of the day

| Period | Accidents |
|---|---:|
| Night (00-05) | 675 |
| Morning (06-11) | 3,236 |
| Afternoon (12-17) | 5,125 |
| Evening (18-23) | 3,280 |

### Accidents by hour (peak and trough)

Peak hour **17** with 1,228; lowest hours **05** (76), **02** and **03** (84 each).

### Accidents by weather conditions

| Weather | Accidents |
|---|---:|
| Normal | 10,063 |
| Raining | 1,331 |
| Other | 296 |
| Unknown | 292 |
| Cloudy | 125 |
| Windy | 98 |
| Snow | 61 |
| Raining and Windy | 40 |
| Fog or mist | 10 |

### Accidents by light conditions

| Light | Accidents |
|---|---:|
| Daylight | 8,798 |
| Darkness - lights lit | 3,286 |
| Darkness - no lighting | 192 |
| Darkness - lights unlit | 40 |

### Accidents by road surface type

| Road surface | Accidents |
|---|---:|
| Asphalt roads | 11,296 |
| Earth roads | 358 |
| Gravel roads | 242 |
| Not recorded | 172 |
| Other | 167 |
| Asphalt roads with some distress | 81 |

### Accidents by vehicle type

| Vehicle type | Accidents |
|---|---:|
| Automobile | 3,205 |
| Lorry (41?100Q) | 2,186 |
| Other | 1,208 |
| Not recorded | 950 |
| Pick up upto 10Q | 811 |
| Public (12 seats) | 711 |
| Stationwagen | 687 |
| Lorry (11?40Q) | 541 |
| Public (13?45 seats) | 532 |
| Public (> 45 seats) | 404 |
| Long lorry | 383 |
| Taxi | 265 |
| Motorcycle | 177 |
| Special vehicle | 84 |
| Ridden horse | 76 |
| Turbo | 46 |
| Bajaj | 29 |
| Bicycle | 21 |

### Accidents by junction type

| Junction | Accidents |
|---|---:|
| Y Shape | 4,543 |
| No junction | 3,837 |
| Crossing | 2,177 |
| Not recorded | 887 |
| Other | 445 |
| Unknown | 191 |
| O Shape | 164 |
| T Shape | 60 |
| X Shape | 12 |

## 4. Things to confirm visually

* Weekday chart reads Monday → Sunday (not alphabetical). Hour chart reads 00 → 23. Period chart reads Night → Evening.
* Severity donut: red = Fatal, amber = Serious, teal = Slight; the slicer lists severities in that same order.
* Hovering any bar shows *Accidents, Share of Selected Accidents, Total Casualties, Fatal Accidents, Avg Casualties per Accident*.
* No visual shows an error icon; the four pages fit 1920×1080 with no overlap.
