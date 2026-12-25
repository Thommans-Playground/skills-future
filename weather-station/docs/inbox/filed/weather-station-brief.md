# Weather monitoring station: brief

Paraphrased from Booch et al., *Object-Oriented Analysis and Design with Applications*, 3rd ed., chapter 11 (the
opening and the requirements in 11.1). The book's analysis and design are left out.

- Measure wind speed and direction, temperature, barometric pressure and humidity, automatically.
- Derive wind chill, dew point, the temperature trend and the barometric pressure trend.
- Know the current time and date, so it can report the highest and lowest value of each of the four primary
  measurements over the previous 24 hours.
- A display shows all eight measurements, and the time and date, all the time.
- With a keypad, the user asks for the 24-hour high or low of one primary measurement, with the time it happened.
- The user can calibrate the sensors against known values, and set the time and date.
- Sensors and devices should be added or replaced without disturbing the rest of the software.

Hardware assumed: a PC or handheld; a clock; remote sensors for temperature, pressure and humidity; a wind boom with a
vane (16 directions) and cups that advance a counter each turn; a keypad; an off-the-shelf LCD graphic display; a
timer that interrupts every 1/60 second.
