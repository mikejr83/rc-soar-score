# F3K Discipline Example

F3K is an FAI class: gliders launched by hand, flying a different task in each round. Rules: [f3k.md](../../../business-requirements/disciplines/f3k.md). Design: [ADR 0009](../../../../docs/adr/0009-f3k-tasks-and-attempts.md).

**Planned, not shipped.** These rows define the data to add. When the profile is implemented, this document and the shipped profile must match. `F3K` is already an allowed discipline type.

## DisciplineProfile

```json
{
  "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
  "type": "F3K",
  "version": 1,
  "name": "F3K",
  "description": "F3K is an FAI class: gliders launched by hand, flying a different task in each round. Each score holds up to five attempts, scored by time alone.",
  "category": "multiple",
  "default_landing_table_id": null,
  "default_options": {
    "decimal_places": 1,
    "drop_after_rounds": [6],
    "tiebreaker_enabled": true
  },
  "status": "published",
  "superseded_by": null,
  "created_by": "019a3c40-0000-7000-8000-000000000001",
  "created_at": "2026-12-22T00:00:00Z",
  "updated_by": null,
  "updated_at": null
}
```

F3K has no landing score field, so it has no landing table.

## Task catalogue

The tasks are part of the profile in code and are not stored as rows. A code and its meaning never change within a rules version. A contest stores the code of each round in [`round_tasks`](../../contest-options.md#round-tasks).

| Code  | Task | `selection` | `attempt_count` | `attempt_max` (s)       | `working_time` (s) |
| ----- | ---- | ----------- | --------------- | ----------------------- | ------------------ |
| `A10` | A    | `last`      | 1               | 300                     | 600                |
| `A7`  | A    | `last`      | 1               | 300                     | 420                |
| `B10` | B    | `last`      | 2               | 240, 240                | 600                |
| `B7`  | B    | `last`      | 2               | 180, 180                | 420                |
| `C3`  | C    | `all`       | 3               | 180, 180, 180           | None               |
| `C4`  | C    | `all`       | 4               | 180, 180, 180, 180      | None               |
| `C5`  | C    | `all`       | 5               | 180, 180, 180, 180, 180 | None               |
| `D`   | D    | `all`       | 2               | 300, 300                | 600                |
| `E10` | E    | `targets`   | 3               | None                    | 600                |
| `E15` | E    | `targets`   | 3               | None                    | 900                |
| `F`   | F    | `longest`   | 3               | 180, 180, 180           | 600                |
| `G`   | G    | `longest`   | 5               | 120, 120, 120, 120, 120 | 600                |
| `H`   | H    | `longest`   | 4               | 240, 180, 120, 60       | 600                |
| `I`   | I    | `longest`   | 3               | 200, 200, 200           | 600                |
| `J`   | J    | `last`      | 3               | 180, 180, 180           | 600                |
| `K`   | K    | `all`       | 5               | 60, 90, 120, 150, 180   | 600                |
| `L10` | L    | `all`       | 1               | 599                     | 600                |
| `L7`  | L    | `all`       | 1               | 419                     | 420                |
| `M`   | M    | `all`       | 3               | 180, 300, 420           | 900                |
| `N`   | N    | `longest`   | 1               | 599                     | 600                |

- `selection` says which attempts the scorer records: the `last`, the `longest`, `all`, or `targets` met in poker. It drives labels and help text. The calculation uses it only for `H`, which has different maximums for the longest attempts and so sorts first.
- `attempt_max` is applied by position. Poker has none, because each entry is already a credited time.
- Task C has no single working time, so its total is not limited.

## DisciplineConfigField

```json
[
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a02",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "fractional_seconds",
    "field_type": "int",
    "name": "Fractional Secs",
    "description": "Number of decimal places in a time (0-1)",
    "required": true,
    "default_value": 1,
    "validation": {
      "gte": 0,
      "lte": 1
    },
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineScoreField

`attempt_N_*` fields hold the flight attempts. A score may only contain those up to the `attempt_count` of its round's task. A time of 0 is an attempt that scored zero, and an absent field was not flown. No zero reason is stored. There is no `flight_penalty`.

```json
[
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a03",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "attempt_1_time",
    "field_type": "time",
    "name": "Attempt 1",
    "description": "Time of counting attempt 1. In poker, the credited time of target 1. 0 is an attempt that scored zero; empty was not flown",
    "field_kind": "input",
    "unit": "seconds",
    "precision": 1,
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 1,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a05",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "attempt_2_time",
    "field_type": "time",
    "name": "Attempt 2",
    "description": "Time of counting attempt 2. In poker, the credited time of target 2. 0 is an attempt that scored zero; empty was not flown",
    "field_kind": "input",
    "unit": "seconds",
    "precision": 1,
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 2,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a07",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "attempt_3_time",
    "field_type": "time",
    "name": "Attempt 3",
    "description": "Time of counting attempt 3. In poker, the credited time of target 3. 0 is an attempt that scored zero; empty was not flown",
    "field_kind": "input",
    "unit": "seconds",
    "precision": 1,
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 3,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a09",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "attempt_4_time",
    "field_type": "time",
    "name": "Attempt 4",
    "description": "Time of counting attempt 4. In poker, the credited time of target 4. 0 is an attempt that scored zero; empty was not flown",
    "field_kind": "input",
    "unit": "seconds",
    "precision": 1,
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 4,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a0b",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "attempt_5_time",
    "field_type": "time",
    "name": "Attempt 5",
    "description": "Time of counting attempt 5. In poker, the credited time of target 5. 0 is an attempt that scored zero; empty was not flown",
    "field_kind": "input",
    "unit": "seconds",
    "precision": 1,
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 5,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a10",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "cumulative_penalty",
    "field_type": "int",
    "name": "Cumulative Penalty",
    "description": "Points the director deducts from the final score. Absent means never applied; 0 means applied then removed",
    "field_kind": "input",
    "required": false,
    "validation": {
      "gte": 0
    },
    "display_order": 6,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a11",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "field_key": "raw_score",
    "field_type": "float",
    "name": "Raw Score",
    "description": "Points for the counted seconds of the round, after the limit on the total",
    "field_kind": "derived",
    "unit": "points",
    "precision": 1,
    "required": false,
    "display_order": 7,
    "is_zero_reason": false,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineValidation

None. The profile checks its rules in code, because they depend on the round's task: the number of attempts, no gap before a filled attempt, no 0 in poker, and the time limits.

## DisciplineFormula

`task:` inputs come from the catalogue entry of the round's task.

```json
[
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a18",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "formula_key": "attempt_sum",
    "formula_type": "intermediate",
    "description": "Each attempt up to the most it can score, added together. Task H sorts the attempts from longest to shortest first",
    "formula_text": "sum(min(attempt_time[i], task.attempt_max[i]))",
    "inputs": {
      "attempt_time": "score:attempt_*_time",
      "attempt_max": "task:attempt_max"
    },
    "outputs": {
      "attempt_sum": "calc:attempt_sum"
    },
    "depends_on": [],
    "is_primary": false,
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a19",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "formula_key": "raw_score",
    "formula_type": "raw",
    "description": "The sum, limited to the working time less one second for each attempt with a time above 0. One second is one point. Task C has no limit",
    "formula_text": "task.working_time == null ? attempt_sum : min(attempt_sum, task.working_time - scored_attempts)",
    "inputs": {
      "attempt_sum": "calc:attempt_sum",
      "working_time": "task:working_time",
      "scored_attempts": "calc:scored_attempts"
    },
    "outputs": {
      "raw_score": "calc:raw_score"
    },
    "depends_on": ["attempt_sum"],
    "is_primary": false,
    "display_order": 2,
    "created_at": "2026-12-22T00:00:00Z"
  },
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a1a",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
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
    "display_order": 3,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## DisciplineRule

```json
[
  {
    "id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a1e",
    "discipline_profile_id": "019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01",
    "rule_key": "attempt_zero",
    "rule_type": "interaction",
    "condition": "attempt_*_time == 0",
    "effect": "attempt counts as 0 and keeps its place",
    "applies_to": [
      "attempt_1_time",
      "attempt_2_time",
      "attempt_3_time",
      "attempt_4_time",
      "attempt_5_time"
    ],
    "depends_on": [],
    "display_name": "Zero attempt",
    "description": "Only the attempt scores zero. Later attempts keep their own targets.",
    "auto_score_zero": false,
    "affects_other_fields": [],
    "display_order": 1,
    "created_at": "2026-12-22T00:00:00Z"
  }
]
```

## Example score

Task K, attempt 3 landed outside the field. The raw score is 60 + 88.5 + 0 + 140 + 180 = 468.5.

```json
{
  "attempt_1_time": 61.0,
  "attempt_2_time": 88.5,
  "attempt_3_time": 0,
  "attempt_4_time": 140.0,
  "attempt_5_time": 185.0
}
```
