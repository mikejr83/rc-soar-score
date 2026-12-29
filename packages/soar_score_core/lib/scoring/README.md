# scoring

Pure-Dart scoring engine. It depends on no data layer.

- `profile/` holds the profile framework: field definitions, validation, the
  profile registry and contest option overrides.
- `duration/` holds the time-to-points rules shared by duration disciplines.
- `group/` holds the group score modes (`Raw`, `Normalized`, `Time`) and the
  single final rounding or truncation step.
- `f5j/` holds the official F5J profile: field definitions, option parsing, the
  height penalty, zero reasons and the flight calculation.
- `thermal/` holds the official Thermal Duration profile: field definitions,
  option parsing, zero reasons and the flight calculation on top of the shared
  target-time rules in `duration/`.
- `f3j/` holds the official F3J profile: field definitions, option parsing, zero
  reasons and the flight calculation with the fixed late landing penalty.
- `task/` holds the general part of a round's task (`TaskDefinition`), the only
  part shared code uses.
- `f3k/` holds the catalogue of the 20 F3K task codes. F3K has no scoring
  profile yet.
- `res/` holds the scoring F3L and F5L share (`ResProfile`): a target time
  inside a longer working time. `F3lProfile` and `F5lProfile` supply the
  defaults, versions and zero conditions.
- `totals/` holds the contest total: dropped rounds (never a non-droppable
  zero), cumulative penalties applied after drops, and the preliminary flag.
- `standings/` holds the pilot places (shared places, optional tie-breaker) and
  the team totals with the team fallback tie-breakers.
- `recalculation/` holds the change classifier (which option changes force a
  full recalculation, and which the contest lifecycle forbids) and the
  calculation version stamped on stored results, the recalculation scope
  (everything, or from a round onward) and the deterministic F5J recompute from
  official data to flights, group scores, totals and places.
