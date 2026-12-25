---
uid: 01a2abce-f257-739d-9bd8-42f78150a08e
type: architecture
context: weather
service: the station program
database: the NonVolatileStore (medium not chosen: Choices still open)
updated: 2026-12-25
status: approved
---

# Weather: data

What the station keeps through a power cut (FR-013). What the words mean is in the
[ontology](../../ontology/weather/README.md); this page says how they are kept. There is no database: each record is
saved whole through `weather.StorePort` ([hexagons](../hexagons.md), mechanism "keeping"). Diagram:
[data model](diagrams/weather.puml).

## Rules for the schema

| # | Rule | Here | Why |
|---|---|---|---|
| D1 | Each record belongs to one context. | all records are `ws_` | One context, one store. |
| D5 | A save that runs twice gives the same result. | each save replaces the whole record | A save repeated after a power cut does no harm. |
| D8 | The store holds the truth for what must survive. Anything else can be rebuilt, or lost without harm. | Sensor states, the KeypadMode and the WeatherReport are not kept | They are rebuilt at start-up (FR-014). |
| D11 | Time is kept in UTC. | `takenAt`, `at`, `setAt` | Setting the clock to local time is the Clock adapter's job. |

## Tables

| Table | Stores (concept) | Key | Written once? | Rows a month, est. | Data class |
|---|---|---|---|---|---|
| `ws_sensor` | `Sensor` | `kind` | no | 5 rows in all | internal |
| `ws_daily_extremes` | `DailyExtremes` | one record | no | 1 record; its window holds one Reading a minute per primary, 4 × 1,440 | internal |
| `ws_station_settings` | `StationSettings` | one record | no | 1 record | internal |

- `ws_sensor` holds the Sensor's `kind` and its `Calibration` as columns (`offset`, `setAt`), empty when none. The
  Sensor's state is not kept: every Sensor starts `Unchecked` at power-on ([lifecycle](../../ontology/weather/sensor.md#lifecycle)).
- `ws_daily_extremes` holds the window as one list per primary of (value, takenAt, wind direction for wind), one
  entry a minute, the highest and lowest of each minute kept so no extreme is lost (RULE-003). The Extremes are
  worked out again from the window at load.
- `ws_station_settings` holds `Units` as one column.

## Guards

| Record | Guard | Rule |
|---|---|---|
| `ws_sensor` | `offset` keeps a reference value inside the Sensor's range | RULE-008 |
| `ws_daily_extremes` | entries older than 24 hours are dropped at every save and at load | RULE-003 |
