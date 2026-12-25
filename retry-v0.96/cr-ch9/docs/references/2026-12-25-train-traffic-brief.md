# Train traffic management system: brief

Paraphrased from the chapter's opening (the inception material); the book's analysis and design are left out.

## Vision
- Railways carry large volumes of passengers and freight, within cities and across borders, and must stay profitable.
- Operators have to balance cost against safety, and the push for more traffic against efficient, predictable scheduling.
- We want an automated train traffic management system: computer-assisted train routing plus monitoring of every element of the rail system.
- Goals: lower operating costs and better use of resources, with improved safety as an integral by-product.

## What the system must do
- Two primary functions: routing trains, and monitoring the systems on board trains.
- Related functions the customer also wants:
  - planning traffic for a region over a period of time, to guide how individual train routes are drawn up;
  - predicting the likelihood that onboard equipment will fail, relative to the train's planned journey;
  - tracking where every train is, using the system's own resources and the Navstar GPS satellite service;
  - monitoring all train traffic within a region;
  - helping avoid collisions, both automatically and by manual intervention;
  - recording maintenance performed on trains.

## Qualities required
- Transport passengers and cargo safely.
- Support train speeds up to 250 mph.
- Interoperate with the traffic management systems of neighbouring operators at the system's boundary.
- Reuse, and stay compatible with, existing equipment as far as possible.
- Availability of 99.99%, with complete functional redundancy of all capabilities.
- Train position accurate to within 10 yards; train speed accurate to within 1.5 mph.
- Respond to operator input within 1 second.
- Be designed from the outset to be maintained and to evolve.

## Constraints
- Meet national government and industry standards.
- Make maximum use of commercial off-the-shelf hardware and software.
- Build on existing standards for communications, graphics, networking and sensors rather than pioneering new technology.

## Context and expectations
- This is a very large, safety-critical system running across many cooperating computers spread over a wide area.
- Development may take several years, with a central architecture and integration group and much of the work subcontracted to separate teams.
- The requirements given here are incomplete, somewhat vague and will change; hardware will also change during development.
- The customer therefore expects iterative, incremental delivery and an architecture that can absorb new hardware and changing requirements.
