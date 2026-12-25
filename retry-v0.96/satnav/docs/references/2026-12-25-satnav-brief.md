# Satellite navigation system: brief

Paraphrased from the chapter's opening (the inception material) plus requirement-level facts stated later; the book's analysis and design are left out.

## Vision
- Satellite-based navigation lets anyone with a receiver know their position on the earth, whatever the location, time of day or weather.
- Comparable services exist today (the U.S. GPS and Russia's GLONASS), and the European Union is developing a third (Galileo).
- We want a new satellite navigation system that will "Provide effective and affordable Satellite Navigation System services for our customers."
- Focus on navigation services of the most general use, not a system that tries to be everything for everybody.

## What the system must do
- Three high-level functions, as the customer states them:
  - provide navigation services to users;
  - operate the system;
  - maintain the system.
- Operation runs around the clock, 24 hours a day.
- Getting satellites into service is part of operating it: a satellite must be prepared, launched, placed in its correct orbit, checked out, and then begin transmitting position information to users.
- When a satellite fails, the customer wants to be able to launch a replacement and have it operational within a week of need.

## Users and outside systems
- Users: anyone who uses the navigation information the system broadcasts (military and civilian, on land, at sea and in the air).
- Operators: the people who run the system.
- Maintainers: the people who keep it in service.
- The customer's view is that operators and maintainers sit outside the system being built; the system serves them, it does not include them.
- External power: a purchased power service is the primary supply; the system must be able to generate its own power as a backup for its ground-based parts.
- External communications: purchased communications services, primary in some cases and a backup to the system's own communications in others.
- Atmosphere and space: the medium for communications between ground-based and space-based assets; its state affects communication quality, and its use is governed by regulation.

## Quality targets
- Reliability high enough to back "adequate service guarantees".
- Accuracy sufficient for current and future user needs.
- Functional redundancy in critical system capabilities.
- Extensive automation, to keep operating costs down.
- Easy to maintain, to keep maintenance costs down.
- Extensible, so system functionality can be enhanced later.
- Long service life, especially for the space-based elements.
- Time from the start of launch preparation to the new satellite beginning to transmit navigation information: less than 7 days (168 hours).

## Constraints
- Compatibility with international standards.
- Maximal use of commercial off-the-shelf (COTS) hardware and software.
- Satellite transmissions must comply with the national and international regulations and treaties that govern them.
- Interfaces for power and communications should follow the existing standards for those services.

## Context and expectations
- This is a very large system with ground-based and space-based assets; a small central team would set the overall architecture, with most development subcontracted to other companies or teams.
- The requirements given are a highly simplified starting statement; detailed requirements will come only after many person-months of analysis with domain experts, users and clients.
- The customer expects the architecture to evolve over time, and the implementation to rely on existing standards as far as practical.

## Out of scope or unknown
- The customer has not yet decided the coverage area, so the number of satellites needed is open.
- Numeric targets for reliability and accuracy are not given.
- Failure and exception handling is not specified, though in a real-time system of this kind much of the behaviour lies there.
