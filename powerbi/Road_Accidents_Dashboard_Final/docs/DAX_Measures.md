# DAX measures

All measures live in table `fact_accidents` (no extra measure table, no duplicate tables). Display folders group them in the field list.
Hidden helper measures are marked *(hidden)*.

| Measure | Format | Purpose |
|---|---|---|
| **Total Accidents** | `#,0` | Number of accident records in the current filter context. |
| **Total Casualties** | `#,0` | Sum of casualties across the selected accidents. |
| **Fatal Accidents** | `#,0` | Accidents with severity = Fatal injury. KEEPFILTERS makes it respect the severity slicer. |
| **Serious Injury Accidents** | `#,0` | Accidents with severity = Serious Injury. |
| **Slight Injury Accidents** | `#,0` | Accidents with severity = Slight Injury. |
| **Fatal %** | `0.0%` | Fatal accidents as a share of selected accidents. |
| **Serious Injury %** | `0.0%` | Serious-injury accidents as a share of selected accidents. |
| **Slight Injury %** | `0.0%` | Slight-injury accidents as a share of selected accidents. |
| **Severe Accident Rate** | `0.0%` | Fatal + serious accidents as a share of selected accidents. |
| **Avg Casualties per Accident** | `0.00` | Average number of casualties per accident. |
| **All Accidents Unfiltered** *(hidden)* | `#,0` | Total accidents ignoring every slicer and filter. |
| **Share of Selected Accidents** | `0.0%` | Share of the accidents currently selected by the slicers (used in tooltips). |
| **Unknown or Unclassified Location Accidents** | `#,0` | Accidents whose location is Unknown, Not recorded or a malformed source value. |
| **Unknown or Unclassified Location %** | `0.0%` | Share of selected accidents with no usable location category. |
| **Selection Summary** | `text` | Text shown next to the slicers so viewers see how many records the filters keep. |
| **Total Accidents Subtitle** | `text` | Dynamic KPI subtitle. |
| **Total Casualties Subtitle** | `text` | Dynamic KPI subtitle. |
| **Fatal Subtitle** | `text` | Dynamic KPI subtitle. |
| **Serious Injury Subtitle** | `text` | Dynamic KPI subtitle. |
| **Slight Injury Subtitle** | `text` | Dynamic KPI subtitle. |

## Definitions

### 1 - KPIs

```dax
Total Accidents =
    COUNTROWS(fact_accidents)
```

```dax
Total Casualties =
    SUM(fact_accidents[number_of_casualties])
```

```dax
Fatal Accidents =
    COALESCE(CALCULATE([Total Accidents], KEEPFILTERS(fact_accidents[accident_severity] = "Fatal injury")), 0)
```

```dax
Serious Injury Accidents =
    COALESCE(CALCULATE([Total Accidents], KEEPFILTERS(fact_accidents[accident_severity] = "Serious Injury")), 0)
```

```dax
Slight Injury Accidents =
    COALESCE(CALCULATE([Total Accidents], KEEPFILTERS(fact_accidents[accident_severity] = "Slight Injury")), 0)
```

### 2 - Rates

```dax
Fatal % =
    DIVIDE([Fatal Accidents], [Total Accidents])
```

```dax
Serious Injury % =
    DIVIDE([Serious Injury Accidents], [Total Accidents])
```

```dax
Slight Injury % =
    DIVIDE([Slight Injury Accidents], [Total Accidents])
```

```dax
Severe Accident Rate =
    DIVIDE([Fatal Accidents] + [Serious Injury Accidents], [Total Accidents])
```

```dax
Avg Casualties per Accident =
    DIVIDE([Total Casualties], [Total Accidents])
```

### 5 - Helpers

```dax
All Accidents Unfiltered =
    CALCULATE([Total Accidents], REMOVEFILTERS())
```

### 2 - Rates

```dax
Share of Selected Accidents =
    DIVIDE([Total Accidents], CALCULATE([Total Accidents], ALLSELECTED()))
```

### 3 - Data quality

```dax
Unknown or Unclassified Location Accidents =
    COALESCE(CALCULATE([Total Accidents], dim_location[accident_area] IN {"Unknown", "Unknown / Not recorded", "Unclassified / malformed source value"}), 0)
```

```dax
Unknown or Unclassified Location % =
    DIVIDE([Unknown or Unclassified Location Accidents], [Total Accidents])
```

### 4 - Labels

```dax
Selection Summary =
    "Showing " & FORMAT(COALESCE([Total Accidents], 0), "#,0") & " of " & FORMAT([All Accidents Unfiltered], "#,0") & " accidents"
```

```dax
Total Accidents Subtitle =
    FORMAT(DIVIDE(COALESCE([Total Accidents], 0), [All Accidents Unfiltered]), "0.0%") & " of all recorded accidents"
```

```dax
Total Casualties Subtitle =
    FORMAT(COALESCE([Avg Casualties per Accident], 0), "0.00") & " casualties per accident"
```

```dax
Fatal Subtitle =
    FORMAT(COALESCE([Fatal %], 0), "0.0%") & " of selected accidents"
```

```dax
Serious Injury Subtitle =
    FORMAT(COALESCE([Serious Injury %], 0), "0.0%") & " of selected accidents"
```

```dax
Slight Injury Subtitle =
    FORMAT(COALESCE([Slight Injury %], 0), "0.0%") & " of selected accidents"
```

## Design notes

* **KEEPFILTERS in the severity measures.** `Fatal Accidents`, `Serious Injury Accidents` and `Slight Injury Accidents` respect the *Accident severity* slicer. If you pick "Fatal injury", the Serious and Slight cards show 0 and the Total card equals the Fatal card, so every number on the page agrees with the active filters. Without KEEPFILTERS, CALCULATE would silently override the slicer.
* **COALESCE(…, 0)** makes cards show 0 instead of (Blank) when a filter combination has no accidents. It is deliberately *not* applied to `Total Accidents`, so charts do not list empty categories.
* **`Share of Selected Accidents`** uses `ALLSELECTED()`, so percentages are relative to the slicer selection, not to the whole database.
* **`All Accidents Unfiltered`** uses `REMOVEFILTERS()` and feeds the "Showing X of Y accidents" label.
* **Counts, not rates.** The dataset has no traffic-exposure data, so nothing here is a risk rate. `Severe Accident Rate` = share of accidents that are fatal or serious.
