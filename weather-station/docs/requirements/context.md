# Context

```mermaid
flowchart LR
  U["Weather watcher"] -- "keypad" --> S["Weather station"]
  M["Maintainer"] -- "keypad, start-up" --> S
  T["Timer, 1/60 s"] --> S
  S -- "reads" --> X["Sensors: temperature, pressure, humidity"]
  S -- "reads" --> W["Wind boom: vane, cups"]
  S -- "reads, sets" --> C["Clock"]
  S -- "draws" --> D["LCD display"]
```

- **In scope:** measuring, deriving, keeping 24-hour extremes, showing, calibrating, setting the clock, start-up checks ([brief](../notes/2026-12-25-weather-station-brief.md)).
- **Who runs it**: the weather watcher uses it; a maintainer installs it, restarts it and replaces sensors (OPEN-008). Nothing is backed up: the station keeps one day.
- **Constraints:** a PC or a handheld; off-the-shelf devices; a timer every 1/60 second.
- **Data:** weather readings only; no personal data.
- Open: OPEN-001 to OPEN-008.
