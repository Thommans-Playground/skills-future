---
id: RULE-004
name: Wind chill follows the standard formula, in cold and wind only
context: weather
status: approved
statement: "Wind chill is computed by the North American wind chill index when the temperature is at most 10 °C and the wind speed above 4.8 km/h; otherwise it equals the temperature."
applies_to: [WeatherCalculator]
satisfies: [FR-002, NFR-003]
enforced_in: []
proved_by: []
open_questions: []
---

# RULE-004: Wind chill follows the standard formula, in cold and wind only

Outside that range the formula gives meaningless values.
