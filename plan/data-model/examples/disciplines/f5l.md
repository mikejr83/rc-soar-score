# F5L Discipline Example

F5L is a provisional FAI class: 2 m RES gliders launched by a limited electric motor, flying for 6 minutes 30 seconds within a 9 minute working time, then landing on a spot. Rules: [f5l.md](../../../business-requirements/disciplines/f5l.md).

The app ships these rows. A test compares this document with `system_f5l_profile.dart`, so change both together.

## DisciplineProfile

```json
{
  "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
  "type": "F5L",
  "version": 1,
  "name": "F5L",
  "description": "F5L is a provisional FAI class: 2 m RES gliders launched by a limited electric motor, flying for 6 minutes 30 seconds within a 9 minute working time, then landing on a spot.",
  "category": "duration",
  "default_landing_table_id": "019a3c52-8f2a-7b1c-9d4e-6f5a3b2c1a01",
  "default_options": {
    "decimal_places": 0,
    "drop_after_rounds": [6]
  },
  "status": "published",
  "superseded_by": null,
  "created_by": "019a3c40-0000-7000-8000-000000000001",
  "created_at": "2026-12-22T00:00:00Z",
  "updated_by": null,
  "updated_at": null
}
```

## LandingTable

F5L uses the same two system tables as F3L. See [f3l.md](f3l.md#landingtable).

## DisciplineConfigField

```json
[
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a02",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "target_time",
    "field_type": "int",
    "name": "Maximum Flight Time",
    "description": "Flight time to aim for, in seconds. Longer flights lose the excess",
    "required": true,
    "default_value": 390,
    "validation": {
      "gt": 0,
      "lt": 3600
    },
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a03",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "working_time",
    "field_type": "int",
    "name": "Working Time",
    "description": "Duration of the working time window, in seconds. Must not be shorter than the maximum flight time",
    "required": true,
    "default_value": 540,
    "validation": {
      "gt": 0,
      "lt": 3600
    },
    "display_order": 2,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a04",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "fractional_seconds",
    "field_type": "int",
    "name": "Fractional Secs",
    "description": "Number of decimal places to count (0-3)",
    "required": true,
    "default_value": 0,
    "validation": {
      "gte": 0,
      "lte": 3
    },
    "display_order": 3,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a05",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "points_per_second",
    "field_type": "float",
    "name": "Points Per Second",
    "description": "Raw points awarded for each second of flight time",
    "required": true,
    "default_value": 2.0,
    "validation": {
      "gt": 0
    },
    "display_order": 4,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a06",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "landing_table",
    "field_type": "landing",
    "name": "Landing Bonus Table",
    "description": "Table mapping landing quality indicators to bonus points. Defaults to the RES Standard Landing Table.",
    "required": true,
    "display_order": 5,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineScoreField

```json
[
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a07",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "time_flown",
    "field_type": "time",
    "name": "Time Flown",
    "description": "Time of the last flight (MM:SS), ending at touchdown or at the end of the working time",
    "required": true,
    "display_order": 1,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a08",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "landing",
    "field_type": "landing",
    "name": "Landing",
    "description": "Landing bonus selection. Empty when the landing scores zero",
    "required": false,
    "display_order": 2,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a09",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "late_landing",
    "field_type": "bool",
    "name": "Late Landing",
    "description": "The model was still flying when the working time ended and landed within 30 seconds",
    "required": false,
    "default_value": false,
    "display_order": 3,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a19",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "no_landing_bonus",
    "field_type": "bool",
    "name": "No Landing Bonus",
    "description": "The rules give the landing no bonus: a lost part, or the model touched before measuring",
    "required": false,
    "default_value": false,
    "display_order": 4,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a0a",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "out_of_bounds",
    "field_type": "bool",
    "name": "Out of Bounds",
    "description": "The model came to rest outside the landing zone set by the contest director",
    "required": false,
    "default_value": false,
    "display_order": 5,
    "is_zero_reason": true,
    "zero_reason_code": "out_of_bounds",
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a0b",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "overflight_gt_30s",
    "field_type": "bool",
    "name": "Over 30 Seconds Late",
    "description": "The model landed more than 30 seconds after the working time ended",
    "required": false,
    "default_value": false,
    "display_order": 6,
    "is_zero_reason": true,
    "zero_reason_code": "overflight_gt_30s",
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a0c",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "limiter_invalid",
    "field_type": "bool",
    "name": "Launch Limiter Invalid",
    "description": "The logger settings differed from the required motor time and altitude",
    "required": false,
    "default_value": false,
    "display_order": 7,
    "is_zero_reason": true,
    "zero_reason_code": "limiter_invalid",
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a0d",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "flight_penalty",
    "field_type": "int",
    "name": "Flight Penalty",
    "description": "Points deducted from the flight, entered with the score by anyone who enters it",
    "required": false,
    "default_value": 0,
    "validation": {
      "gte": 0
    },
    "display_order": 8,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a0e",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "cumulative_penalty",
    "field_type": "int",
    "name": "Cumulative Penalty",
    "description": "Points the director applies by judgement to the total. Absent means never applied; 0 means applied then removed",
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 9,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineValidation

```json
[
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a0f",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_keys": ["out_of_bounds", "overflight_gt_30s", "limiter_invalid"],
    "constraint_type": "mutually_exclusive",
    "description": "Only one zero condition can be selected",
    "message": "Select only one zero condition",
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a10",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_keys": [
      "late_landing",
      "out_of_bounds",
      "overflight_gt_30s",
      "limiter_invalid"
    ],
    "constraint_type": "mutually_exclusive",
    "description": "A late landing cannot be combined with a zero condition",
    "message": "Late Landing cannot be combined with a zero condition",
    "display_order": 2,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a1a",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_keys": [
      "no_landing_bonus",
      "late_landing",
      "out_of_bounds",
      "overflight_gt_30s",
      "limiter_invalid"
    ],
    "constraint_type": "mutually_exclusive",
    "description": "No landing bonus cannot be combined with a late landing or a zero condition",
    "message": "No Landing Bonus cannot be combined with a late landing or a zero condition",
    "display_order": 3,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineFormula

```json
[
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a11",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "formula_key": "counted_time",
    "formula_type": "intermediate",
    "description": "Time over the maximum is deducted from the maximum",
    "formula_text": "max(0, time_flown <= target_time ? time_flown : 2 * target_time - time_flown)",
    "inputs": {
      "time_flown": "score:time_flown",
      "target_time": "config:target_time"
    },
    "outputs": {
      "counted_time": "calc:counted_time"
    },
    "depends_on": [],
    "is_primary": false,
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a12",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "formula_key": "flight_score",
    "formula_type": "intermediate",
    "description": "Counted time * PPS",
    "formula_text": "counted_time * points_per_second",
    "inputs": {
      "counted_time": "calc:counted_time",
      "points_per_second": "config:points_per_second"
    },
    "outputs": {
      "flight_score": "calc:flight_score"
    },
    "depends_on": ["counted_time"],
    "is_primary": false,
    "display_order": 2,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a13",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "formula_key": "raw_score",
    "formula_type": "intermediate",
    "description": "Flight score + landing bonus (if not late or lost) - entered flight penalty, never below zero",
    "formula_text": "max(0, flight_score + (late_landing || no_landing_bonus ? 0 : landing_bonus) - flight_penalty)",
    "inputs": {
      "flight_score": "calc:flight_score",
      "late_landing": "score:late_landing",
      "no_landing_bonus": "score:no_landing_bonus",
      "landing_bonus": "lookup:landing_table(landing)",
      "flight_penalty": "score:flight_penalty"
    },
    "outputs": {
      "raw_score": "calc:raw_score"
    },
    "depends_on": ["flight_score"],
    "is_primary": false,
    "display_order": 3,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a14",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "formula_key": "normalization",
    "formula_type": "final",
    "description": "Normalize raw scores to 1000",
    "formula_text": "raw_score / max_group_raw_score * 1000",
    "inputs": {
      "raw_score": "calc:raw_score",
      "max_group_raw_score": "group:raw_score_max"
    },
    "outputs": {
      "normalized": "final:normalized"
    },
    "depends_on": ["raw_score"],
    "is_primary": true,
    "display_order": 4,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineRule

```json
[
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a15",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "rule_key": "out_of_bounds",
    "rule_type": "zero",
    "condition": "out_of_bounds == true",
    "effect": "score = 0",
    "applies_to": ["out_of_bounds"],
    "depends_on": [],
    "display_name": "Out of Bounds",
    "description": "The model came to rest outside the landing zone set by the contest director.",
    "auto_score_zero": true,
    "affects_other_fields": [
      "time_flown",
      "landing",
      "late_landing",
      "no_landing_bonus"
    ],
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a16",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "rule_key": "overflight_gt_30s",
    "rule_type": "zero",
    "condition": "overflight_gt_30s == true",
    "effect": "score = 0",
    "applies_to": ["overflight_gt_30s"],
    "depends_on": [],
    "display_name": "Over 30 Seconds Late",
    "description": "The model landed more than 30 seconds after the working time ended.",
    "auto_score_zero": true,
    "affects_other_fields": [
      "time_flown",
      "landing",
      "late_landing",
      "no_landing_bonus"
    ],
    "display_order": 2,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a17",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "rule_key": "limiter_invalid",
    "rule_type": "zero",
    "condition": "limiter_invalid == true",
    "effect": "score = 0",
    "applies_to": ["limiter_invalid"],
    "depends_on": [],
    "display_name": "Launch Limiter Invalid",
    "description": "The logger settings differed from the required motor time and altitude.",
    "auto_score_zero": true,
    "affects_other_fields": [
      "time_flown",
      "landing",
      "late_landing",
      "no_landing_bonus"
    ],
    "display_order": 3,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a18",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "rule_key": "late_landing",
    "rule_type": "interaction",
    "condition": "late_landing == true",
    "effect": "landing_bonus = 0",
    "applies_to": ["late_landing"],
    "depends_on": [],
    "display_name": "Late landing",
    "description": "Flight points are kept and the landing bonus is lost.",
    "auto_score_zero": false,
    "affects_other_fields": ["landing", "no_landing_bonus"],
    "display_order": 4,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a1b",
    "discipline_profile_id": "019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "rule_key": "no_landing_bonus",
    "rule_type": "interaction",
    "condition": "no_landing_bonus == true",
    "effect": "landing_bonus = 0",
    "applies_to": ["no_landing_bonus"],
    "depends_on": [],
    "display_name": "No landing bonus",
    "description": "Flight points are kept and the landing bonus is lost.",
    "auto_score_zero": false,
    "affects_other_fields": ["landing"],
    "display_order": 5,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```
