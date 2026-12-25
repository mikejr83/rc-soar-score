# Plan: #1265 Public results for F3L and F5L

Ticket: [#1265](https://github.com/mikejr83/rc-soar-score/issues/1265), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md).

**This plan has two parts.** Steps 1 to 5 are the pull request of this ticket. The [release-day section](#release-day-section-public-texts) at the end is **not** part of it: it says in public that F3L and F5L are supported, so it goes out with the release (#1267). Do not run it now.

## Goal

A published F3L or F5L contest shows standings, landings and readable zero conditions, and no launch height.

|                 |                                                |
| --------------- | ---------------------------------------------- |
| Branch          | `feat/f3l-f5l-1265-public-results`             |
| Branch from     | `feature/f3l-f5l`                              |
| Pull request to | `feature/f3l-f5l`                              |
| Depends on      | #1260 and #1263, merged into `feature/f3l-f5l` |
| Next tickets    | #1266; #1267 for the release-day section       |

### What is already there

The site takes the class name and the names of the flags from the published data, so "F3L", "F5L", "Out of Bounds", "Over 30 Seconds Late" and "Launch Limiter Invalid" need no list of names in the site. The only thing missing is the landing column. The tests of this plan prove both.

The flag names come from the server in English, on every language of the site and for every discipline. This ticket does not change that.

### Out of scope

- `README.md`, `PRODUCT.md`, `src/messages/*.json`, the help pages and the sitemap. They belong to the release-day section.
- Demo contests (#1266).

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step says otherwise. Commands are for Bash (Git Bash on Windows), unless a block says PowerShell.
3. Do not type the **Create** and **Edit** blocks. A script from step 1 applies all blocks of one step. It writes nothing unless every text to find occurs exactly once.
4. If the script prints `NOTHING WAS CHANGED. STOP AND REPORT.`, do that. Do not make the edit by hand.
5. Run the script once for each step. A second run of the same step reports an error, which is correct.
6. Do not change a test or an expected number to make a test pass.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1265-public-results feature/f3l-f5l
git grep -n '"ThermalDuration"\]' -- apps/soar_score_web/src/lib/results/paths.ts
git ls-files apps/soar_score_server/test/api_slice/res_slice_test.dart
git ls-files apps/soar_score_web/src/components/results/flight-group-table.test.ts
node --version
```

Expected, in order: nothing; no error from the next two; one line; one line; nothing; `v24.` and more.

**Stop and report** if any of these differs.

```bash
flutter pub get
(cd apps/soar_score_web && npm ci)
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
git status --short
```

Expected at the end: nothing. `npm ci` can print warnings about install scripts; ignore them.

## Step 1: create the script

Create the file `.dart_tool/apply_plan.dart` with this content. The folder is ignored by Git, so the script is never committed.

```dart
import 'dart:io';

/// Applies the "#### Create" and "#### Edit" blocks of one section of a plan.
///
/// Usage: dart run .dart_tool/apply_plan.dart PLAN "Step 2"
///
/// Nothing is written unless every text to find occurs exactly once.
void main(List<String> args) {
  final lines = File(args[0]).readAsLinesSync();
  final files = <String, String>{};
  final windows = <String>{};
  final problems = <String>[];
  String? mode;
  String? path;
  String? find;
  var inSection = false;
  var blocks = 0;

  String read(String path) => files[path] ??= () {
    final text = File(path).readAsStringSync();
    if (text.contains('\r\n')) windows.add(path);
    return text.replaceAll('\r\n', '\n');
  }();

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final fence = RegExp('^`{3,}').stringMatch(line);
    if (fence != null) {
      final end = lines.indexOf(fence, i + 1);
      final text = lines.sublist(i + 1, end).join('\n');
      i = end;
      if (!inSection || path == null) continue;
      if (mode == 'Create') {
        files[path] = '$text\n';
        blocks++;
        mode = null;
      } else if (mode == 'Find') {
        find = text;
      } else if (mode == 'Replace') {
        final before = read(path);
        final count = find!.allMatches(before).length;
        if (count != 1) {
          problems.add('$path: found $count times:\n$find');
        } else if (text.contains(find) && before.contains(text)) {
          problems.add('$path: already changed:\n$find');
        } else {
          files[path] = before.replaceFirst(find, text);
        }
        blocks++;
      }
      continue;
    }
    if (line.startsWith('## ')) {
      inSection = line.startsWith('## ${args[1]}:');
      path = null;
    }
    final heading = RegExp(r'^#### (Create|Edit) `(.+)`$').firstMatch(line);
    if (heading != null) {
      mode = heading[1];
      path = heading[2];
    } else if (line == 'Find:') {
      mode = 'Find';
    } else if (line == 'Replace with:') {
      mode = 'Replace';
    }
  }

  if (problems.isNotEmpty || blocks == 0) {
    stdout.writeln('NOTHING WAS CHANGED. STOP AND REPORT.');
    problems.forEach(stdout.writeln);
    exitCode = 1;
    return;
  }
  files.forEach((path, text) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        windows.contains(path) ? text.replaceAll('\n', '\r\n') : text,
      );
    stdout.writeln('wrote $path');
  });
  stdout.writeln('$blocks blocks applied to ${files.length} files.');
}
```

There is nothing to run yet.

## Step 2: the site

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1265-public-results.md "Step 2"
```

Expected last line: `3 blocks applied to 3 files.`

```bash
(cd apps/soar_score_web && npm test && npm run lint && npx tsc --noEmit)
```

Expected: no failed test (`flight-group-table.test.ts` has 6 tests), no lint error (warnings in files you did not change are fine), and nothing from `tsc`.

#### Edit `apps/soar_score_web/src/lib/results/paths.ts`

Find:

```text
  ["F5J", "F3J", "ALES", "ThermalDuration"].includes(disciplineType);
```

Replace with:

```text
  ["F5J", "F3J", "ALES", "ThermalDuration", "F3L", "F5L"].includes(disciplineType);
```

#### Create `apps/soar_score_web/src/lib/results/__fixtures__/fake-res-publication.ts`

```text
import type { JsonMap, PublicPublication } from "../publication";

/**
 * One F3L or F5L round, in the shape the server publishes it: a flight carries
 * only the components that were entered, and a zero flight has no landing score.
 *
 * - Smith flies the best flight; Adams lands late, so the landing scores 0.
 * - Baker is out of bounds and Waters lands more than 30 seconds late.
 * - In F5L, Young's launch limiter is invalid.
 */
export function fakeResPublication(discipline: "F3L" | "F5L"): PublicPublication {
  const flights = [
    flight("smith", 812, 1000, 100, { time_flown: discipline === "F3L" ? 364 : 424 }),
    flight("adams", 600, 739, 0, { time_flown: 300, late_landing: true }),
    flight("baker", 0, 0, null, { out_of_bounds: true }),
    flight("waters", 0, 0, null, { overflight_gt_30s: true }),
    ...(discipline === "F5L" ? [flight("young", 0, 0, null, { limiter_invalid: true })] : []),
  ];
  return {
    publication_id: "019c0000-0000-7000-8000-000000000035",
    visibility: "Public",
    projection_revision: 1,
    published_at: "2026-10-17T14:00:00Z",
    contest: {
      name: `${discipline} Open`,
      start: "2026-10-17T14:00:00Z",
      end: "2026-10-18T22:00:00Z",
      timezone: "America/Denver",
      discipline,
    },
    discipline_type: discipline,
    calculation_version: `${discipline.toLowerCase()}-1`,
    results_hidden_through_round: null,
    participants: flights.map((f) => pilot(String(f.pilot_key))),
    teams: [],
    matrix: { rounds: [{ round: 1, re_flights: [] }] },
    scores: flights,
    standings: {
      rounds: [{ as_of_round: 1, pilots: flights.map((f, i) => standing(f, i)), teams: [] }],
    },
    calculation: {
      as_of_round: 1,
      computed_at: "2026-10-17T18:00:00Z",
      score_fields: [
        field("time_flown", "Time Flown", "time"),
        field("late_landing", "Late Landing"),
        field("out_of_bounds", "Out of Bounds"),
        field("overflight_gt_30s", "Over 30 Seconds Late"),
        ...(discipline === "F5L" ? [field("limiter_invalid", "Launch Limiter Invalid")] : []),
        field("flight_penalty", "Flight Penalty", "int"),
        field("cumulative_penalty", "Cumulative Penalty", "int"),
      ],
    },
  };
}

const field = (key: string, name: string, type = "bool"): JsonMap => ({ key, name, type, unit: null, precision: null });

function pilot(key: string): JsonMap {
  return {
    pilot_key: key,
    classification: null,
    number: null,
    retired_at_round: null,
    team_key: null,
    details: {
      first_name: "Pat",
      last_name: key[0].toUpperCase() + key.slice(1),
      club: null,
      city: null,
      state: null,
      country: "USA",
    },
  };
}

function flight(key: string, raw: number, score: number, landing: number | null, components: JsonMap): JsonMap {
  return {
    round: 1,
    group: 1,
    re_flight: null,
    flight_kind: "original",
    flight_sequence: 1,
    claimed: false,
    granted: false,
    pilot_key: key,
    outcome: landing === null ? "zero" : "scored",
    raw_points: raw,
    landing_points: landing,
    penalty_points: 0,
    group_score: score,
    selected: true,
    selection: "only",
    preliminary: false,
    raw_components: components,
  };
}

/** The flights come best first; the zero flights share the place after them. */
function standing(f: JsonMap, index: number): JsonMap {
  return {
    pilot_key: f.pilot_key,
    place: Math.min(index + 1, 3),
    tied: index >= 2,
    raw_total: f.group_score,
    dropped_rounds: [],
    penalty_total: 0,
    overall_score: f.group_score,
    preliminary: false,
  };
}
```

#### Create `apps/soar_score_web/src/components/results/flight-group-table.test.ts`

```text
import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { NextIntlClientProvider } from "next-intl";
import { describe, expect, test } from "vitest";

import { fakeResPublication } from "@/lib/results/__fixtures__/fake-res-publication";
import { disciplineHasLanding } from "@/lib/results/paths";
import { PublishedContest } from "@/lib/results/published-contest";
import en from "@/messages/en.json";

import { FlightGroupTable } from "./flight-group-table";

/** Round 1 of the class as the flight groups view shows it. */
function render(discipline: "F3L" | "F5L"): string {
  const contest = new PublishedContest(fakeResPublication(discipline));
  const [group] = contest.flightGroupsOf(1);
  return renderToStaticMarkup(
    createElement(
      NextIntlClientProvider,
      { locale: "en", messages: en, children: undefined } as never,
      createElement(FlightGroupTable, {
        group,
        hasLanding: disciplineHasLanding(contest.disciplineType),
        fields: contest.scoreFields,
      }),
    ),
  );
}

const text = (html: string) => html.replace(/<[^>]+>/g, "").trim();
const headings = (html: string) => [...html.matchAll(/<th [^>]*>(.*?)<\/th>/g)].map((m) => text(m[1]));

/** The cells of the row of [name], by column heading. */
function row(html: string, name: string): Record<string, string> {
  const body = html.split("<tbody>")[1];
  const line = body.split("<tr").find((r) => r.includes(name))!;
  const cells = [...line.matchAll(/<td[^>]*>(.*?)<\/td>/g)].map((m) => text(m[1]));
  return Object.fromEntries(headings(html).map((h, i) => [h, cells[i]]));
}

describe("the flight groups of F3L and F5L", () => {
  test("F3L shows time, landing and its flags, and no launch height", () => {
    expect(headings(render("F3L"))).toEqual([
      "Name",
      "Country",
      "Time",
      "Landing",
      "Late Landing",
      "Out of Bounds",
      "Over 30 Seconds Late",
      "Points",
      "Score",
      "Penalty",
    ]);
  });

  test("F5L adds the launch limiter", () => {
    const html = render("F5L");
    expect(headings(html)).toContain("Launch Limiter Invalid");
    expect(html).not.toContain("Launch Height");
    expect(html).not.toContain("Motor Restart");
  });

  test("a normal flight shows its landing score", () => {
    const smith = row(render("F3L"), "Smith");
    expect(smith.Landing).toBe("100");
    expect(smith.Points).toBe("812");
    expect(smith.Score).toBe("1000");
    expect(smith["Late Landing"]).toBe("-");
  });

  test("a late landing keeps its points and scores no landing", () => {
    const adams = row(render("F3L"), "Adams");
    expect(adams.Landing).toBe("0");
    expect(adams.Points).toBe("600");
    expect(adams["Late Landing"]).toBe("✓Late Landing: yes");
  });

  test("each zero condition reads as words", () => {
    const f3l = render("F3L");
    expect(row(f3l, "Baker")["Out of Bounds"]).toBe("✓Out of Bounds: yes");
    expect(row(f3l, "Waters")["Over 30 Seconds Late"]).toBe("✓Over 30 Seconds Late: yes");
    const f5l = render("F5L");
    expect(row(f5l, "Young")["Launch Limiter Invalid"]).toBe("✓Launch Limiter Invalid: yes");
    for (const html of [f3l, f5l]) {
      expect(row(html, "Baker").Score).toBe("0");
      expect(html).not.toContain("overflight_gt_30s");
    }
  });

  test("the contest names its class and has standings", () => {
    for (const discipline of ["F3L", "F5L"] as const) {
      const contest = new PublishedContest(fakeResPublication(discipline));
      expect(contest.header.discipline).toBe(discipline);
      expect(contest.rowsAsOf(1).map((r) => r.lastName).slice(0, 2)).toEqual(["Smith", "Adams"]);
    }
  });
});
```

## Step 3: the server test

This test publishes a contest of each class and reads it from the public endpoint.

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1265-public-results.md "Step 3"
```

Expected last line: `1 blocks applied to 1 files.`

```bash
dart format apps/soar_score_server/test
(cd apps/soar_score_server && dart analyze --fatal-infos && dart test test/api_slice/res_slice_test.dart)
```

Expected: `0 changed`, `No issues found!` and `All tests passed!`. The PostgreSQL groups say `Skip` when no database is configured.

#### Edit `apps/soar_score_server/test/api_slice/res_slice_test.dart`

Find:

```dart
  test('a correction recalculates the stored results of the group', () async {
```

Replace with:

```dart
  test('a published contest shows landings and zero reasons', () async {
    await open();
    for (var n = 1; n <= examples.length; n++) {
      await directorEnters(1, n, examples[n - 1].components);
    }
    await directorEnters(2, 1, {'overflight_gt_30s': true});
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'publish-1',
        'source_contest_revision': contest['revision'],
      },
    );
    final publicationId = published['publication_id']! as String;
    final answer = await api.publicGet('/publications/$publicationId');
    expect(answer.status, 200);
    final projection = answer.body;
    expect(projection['discipline_type'], resClass.name);
    expect((projection['contest']! as Map)['discipline'], resClass.name);

    // The names the public site shows for the flags.
    final fields =
        ((projection['calculation']! as Map)['score_fields']! as List)
            .cast<Map<String, Object?>>();
    final names = {for (final f in fields) f['key']: f['name']};
    expect(names, containsPair('late_landing', 'Late Landing'));
    expect(names, containsPair('out_of_bounds', 'Out of Bounds'));
    expect(names, containsPair('overflight_gt_30s', 'Over 30 Seconds Late'));
    if (resClass.name == 'F5L') {
      expect(names, containsPair('limiter_invalid', 'Launch Limiter Invalid'));
    } else {
      expect(names.keys, isNot(contains('limiter_invalid')));
    }
    expect(names.keys, isNot(contains('launch_height')));
    expect(names.keys, isNot(contains('motor_restart')));

    final pilots = await repository.publicationParticipantRepository
        .listForPublication(core.Id.parse(publicationId));
    final keyOf = {
      for (final p in pilots) p.sourceParticipationId!.value: p.pilotKey,
    };
    final scores = (projection['scores']! as List).cast<Map<String, Object?>>();
    Map<String, Object?> scoreOf(int round, int pilot) => scores.singleWhere(
      (s) =>
          s['round'] == round &&
          s['pilot_key'] == keyOf[_participationId(pilot)],
    );
    for (var n = 1; n <= examples.length; n++) {
      final (:components, :raw, :group, :zero) = examples[n - 1];
      final score = scoreOf(1, n);
      expect(score['raw_points'], raw, reason: 'pilot $n');
      expect(score['group_score'], group, reason: 'pilot $n');
      final landing = components['landing'] as String?;
      expect(
        score['landing_points'],
        // A zero flight has no landing score, a late landing scores 0.
        landing != null
            ? int.parse(landing.split('_').last)
            : (zero == null ? 0 : isNull),
        reason: 'pilot $n',
      );
      final shown = score['raw_components']! as Map<String, Object?>;
      expect(shown.keys, isNot(contains('launch_height')));
      if (zero != null) expect(shown[zero], isTrue, reason: 'pilot $n');
      if (components['late_landing'] == true) {
        expect(shown['late_landing'], isTrue);
      }
    }
    final late = scoreOf(2, 1)['raw_components']! as Map<String, Object?>;
    expect(late['overflight_gt_30s'], isTrue);

    final standings =
        (((projection['standings']! as Map)['rounds']! as List).first
                as Map)['pilots']!
            as List;
    expect(standings, hasLength(examples.length));
  });

  test('a correction recalculates the stored results of the group', () async {
```

## Step 4: final checks

```bash
melos test --scope="soar_score_server"
(cd apps/soar_score_web && npm run build)
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
git status --short
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no failed test, a build without errors, and these files and no others:

```text
apps/soar_score_server/test/api_slice/res_slice_test.dart
apps/soar_score_web/src/components/results/flight-group-table.test.ts
apps/soar_score_web/src/lib/results/__fixtures__/fake-res-publication.ts
apps/soar_score_web/src/lib/results/paths.ts
```

PostgreSQL, if Docker is running (`scripts/test-postgres.ps1` in PowerShell):

```bash
./scripts/test-postgres.sh -- test/seeding
```

Expected: `postgres tests PASSED`. If the script says that Docker is missing or not running, do not install or start anything; write "PostgreSQL not run locally" in the pull request.

Do not commit anything under `graphify-out/`. Restore it if a hook changed it.

## Step 5: commit and pull request

Make one commit: `feat(web): show F3L and F5L landings in public results`. It has all files of step 4.

End each message with the attribution lines your own session gives you. Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(web): F3L and F5L public results`
- **Body:**

```text
Part of #1265 and #1258.

- F3L and F5L flight groups show the landing column.
- Tests prove that the class name and the zero conditions read as words, and that no launch height appears. The names come from the published data, so the site needs no list of its own.
- A server test publishes a contest of each class and reads it from the public endpoint.

Not here, on purpose: README.md, PRODUCT.md, the discipline lists and the help pages. They must not claim support before the release. The plan has them ready as its release-day section, for #1267. Keep #1265 open until then.

PostgreSQL: <ran locally and passed, or not run locally>
```

End the body with the attribution line your own session gives you. CI runs on pull requests to `feature/**`. Wait for it and report the result.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or the script reports a problem;
- `paths.ts` is not where the plan says, or `flight-group-table.test.ts` fails;
- you are about to change a file of the release-day section.

## Mistakes to avoid

- Running the release-day section with this pull request.
- Adding a list of discipline or flag names to the site. The published data has them.
- Expecting a landing score of 0 for a zero flight in the published data. It is `null` there, and the page shows 0. A late landing is 0 in both.

## Acceptance criteria

| Criterion                                                                           | Where                                                                                                                                                            |
| ----------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A published contest in each class shows standings, landings and zero reasons (data) | `res_slice_test.dart`: "a published contest shows landings and zero reasons"                                                                                     |
| The same on the page, and no launch height                                          | `flight-group-table.test.ts`: "F3L shows time, landing and its flags, and no launch height", "F5L adds the launch limiter", "each zero condition reads as words" |
| Display names                                                                       | `flight-group-table.test.ts`: "the contest names its class and has standings"                                                                                    |
| Public text claims nothing before the release                                       | The file list of step 4                                                                                                                                          |

## Contract for later tickets

| What                    | Value                                                                                                |
| ----------------------- | ---------------------------------------------------------------------------------------------------- |
| Column headings, F3L    | Name, Country, Time, Landing, then only the flags that happened in the group, Points, Score, Penalty |
| Flag headings           | `Late Landing`, `Out of Bounds`, `Over 30 Seconds Late`, `Launch Limiter Invalid`                    |
| Text for screen readers | `Over 30 Seconds Late: yes`, and the same form for the others                                        |
| Route                   | `/results/contests/:id/rounds/:round/flight-groups`, unchanged                                       |

## Difficulty and model

**Low.** One line of product code and two test files.

- **Recommended: Haiku, low reasoning** for steps 1 to 5.
- **Release-day section: Sonnet, low reasoning**, and a person reads the texts. The edits are mechanical, but the public pages can have changed by then.

### What was tried before this plan was written

All blocks were applied by the script of step 1, from this document, to a clean copy of the repository at `1e2f7cd5` with the changes of the earlier tickets #1259, #1260, #1263 and #1264. The result was the same as the code that was tested.

- **Passed:** all 114 tests of the public site, lint, type check and build; `res_slice_test.dart` on SQLite. Three of the six new site tests fail without the change to `paths.ts`, as they should.
- **Release-day section:** applied to `master` at `22322ad2`, which contains #1288. Tests, lint, type check and build of the site passed. Nobody looked at the pages in a browser.
- **Not run:** anything on PostgreSQL, the complete `melos test`, and the site against a real server.

## Release-day section: public texts

**Not part of the pull request above.** #1267 decides when this goes out. The texts say that F3L and F5L can be scored, so they may only reach the live site together with the release.

- **Base:** the branch that #1267 names, and it must contain pull request #1288, which rewrote the participant scoring pages. `feature/f3l-f5l` does not contain it until `master` is merged into it. Check with `git grep -n "disciplines/td" -- apps/soar_score_web/src/app/sitemap.ts`: one line means yes.
- **Script:** the one from step 1, with another section name:

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1265-public-results.md "Release-day section"
```

Expected last line: `42 blocks applied to 12 files.` If it reports a problem, a public page changed after this plan was written. Compare the text by hand then; do not force it.

```bash
(cd apps/soar_score_web && npm ci && npm test && npm run lint && npm run build)
```

Expected: no failed test, no lint error, and `/docs/participant-scoring/disciplines/f3l` and `/f5l` in the list of built pages.

Before it goes out, a person must:

- read the German, Spanish, French and Italian texts. They were written with this plan and no native speaker has read them. The switch names in them equal the labels that #1262 adds to the contest app;
- check that the New Contest wizard still lists F3K and F3B as not supported, because the texts say so;
- change the status line in `f3l.md` and `f5l.md` of `plan/business-requirements/disciplines/`, if #1266 or #1267 did not do it.

The two quick reference pages are English only, as the existing ones are.

Commit: `docs(web): announce F3L and F5L support`. The pull request body says "Completes #1265".

#### Edit `README.md`

Find:

```text
ALES, F5J, F3J and Thermal can be scored end to end today:
```

Replace with:

```text
ALES, F5J, F3J, Thermal, F3L and F5L can be scored end to end today:
```

Find:

```text
F3K and F3L have rule specifications only, and the New Contest wizard lists them as "Not supported yet".
```

Replace with:

```text
F3K has a rule specification only, and the New Contest wizard lists it as "Not supported yet".
```

Find:

```text
| **F3L**     | RES (Rudder, Elevator, Spoiler) 2m Gliders      | [`plan/business-requirements/disciplines/f3l.md`](plan/business-requirements/disciplines/f3l.md)         |
```

Replace with:

```text
| **F3L**     | RES (Rudder, Elevator, Spoiler) 2m Gliders      | [`plan/business-requirements/disciplines/f3l.md`](plan/business-requirements/disciplines/f3l.md)         |
| **F5L**     | RES 2m Gliders with an Electric Motor Launch    | [`plan/business-requirements/disciplines/f5l.md`](plan/business-requirements/disciplines/f5l.md)         |
```

#### Edit `PRODUCT.md`

Find:

```text
F5J, F3J, ALES and Thermal Duration can be scored today (director entry, self-scoring and public results); F3K, F3L and F3B cannot be selected yet.
```

Replace with:

```text
F5J, F3J, ALES, Thermal Duration, F3L and F5L can be scored today (director entry, self-scoring and public results); F3K and F3B cannot be selected yet.
```

Find:

```text
separates the four scoreable disciplines from F3K and F3L; for public copy, treat the four as available
```

Replace with:

```text
separates the six scoreable disciplines from F3K; for public copy, treat the six as available
```

#### Edit `apps/soar_score_web/src/messages/en.json`

Find:

```text
ALES, Thermal"
```

Replace with:

```text
ALES, Thermal, F3L, F5L"
```

Find:

```text
ALES, F3J, F5J or Thermal Duration.
```

Replace with:

```text
ALES, F3J, F5J, Thermal Duration, F3L or F5L.
```

Find:

```text
scores F5J, F3J, ALES and Thermal Duration today. F3B, F3K and F3L are listed
```

Replace with:

```text
scores F5J, F3J, ALES, Thermal Duration, F3L and F5L today. F3B and F3K are listed
```

Find:

```text
scores F5J, F3J, ALES and Thermal Duration. The fields
```

Replace with:

```text
scores F5J, F3J, ALES, Thermal Duration, F3L and F5L. The fields
```

Find:

```text
F3B, F3K and F3L are not available yet.
```

Replace with:

```text
F3B and F3K are not available yet.
```

Find:

```text
        "outro": "For ALES and Thermal Duration, the entry b
```

Replace with:

```text
        "f3l": "F3L: time in whole seconds (below the working time) and landing. A flight over the maximum flight time loses two points for every second over. Late landing and No landing bonus keep the flight points and give no landing bonus. Out of bounds (outside the landing zone set by the contest director) and Over 30 seconds late score zero. There is no launch height or motor restart.",
        "f5l": "F5L: the same fields as F3L, and Launch limiter invalid, which scores zero. The launch height is not recorded and does not change the score.",
        "outro": "For ALES and Thermal Duration, the entry b
```

#### Edit `apps/soar_score_web/src/messages/de.json`

Find:

```text
ALES, Thermik"
```

Replace with:

```text
ALES, Thermik, F3L, F5L"
```

Find:

```text
ALES, F3J, F5J oder Thermal Duration.
```

Replace with:

```text
ALES, F3J, F5J, Thermal Duration, F3L oder F5L.
```

Find:

```text
wertet heute F5J, F3J, ALES und Thermikdauerflug. F3B, F3K und F3L werden
```

Replace with:

```text
wertet heute F5J, F3J, ALES, Thermikdauerflug, F3L und F5L. F3B und F3K werden
```

Find:

```text
wertet F5J, F3J, ALES und Thermikdauerflug. Die Felder
```

Replace with:

```text
wertet F5J, F3J, ALES, Thermikdauerflug, F3L und F5L. Die Felder
```

Find:

```text
F3B, F3K und F3L sind noch nicht verfügbar.
```

Replace with:

```text
F3B und F3K sind noch nicht verfügbar.
```

Find:

```text
        "outro": "Bei ALES und Thermikdauerflug schlägt der
```

Replace with:

```text
        "f3l": "F3L: Zeit in ganzen Sekunden (unter der Arbeitszeit) und Landung. Ein Flug über der maximalen Flugzeit verliert für jede Sekunde darüber zwei Punkte. Bei einer verspäteten Landung und bei Kein Landebonus bleiben die Flugpunkte erhalten, und es gibt keinen Landebonus. Außerhalb der Grenzen (außerhalb der vom Wettkampfleiter festgelegten Landezone) und Mehr als 30 Sekunden zu spät ergeben null Punkte. Es gibt weder Starthöhe noch Motorneustart.",
        "f5l": "F5L: dieselben Felder wie F3L und zusätzlich Startbegrenzer ungültig, was null Punkte ergibt. Die Starthöhe wird nicht erfasst und ändert die Wertung nicht.",
        "outro": "Bei ALES und Thermikdauerflug schlägt der
```

#### Edit `apps/soar_score_web/src/messages/es.json`

Find:

```text
ALES, Térmica"
```

Replace with:

```text
ALES, Térmica, F3L, F5L"
```

Find:

```text
ALES, F3J, F5J o Thermal Duration.
```

Replace with:

```text
ALES, F3J, F5J, Thermal Duration, F3L o F5L.
```

Find:

```text
puntúa hoy F5J, F3J, ALES y Duración térmica. F3B, F3K y F3L aparecen
```

Replace with:

```text
puntúa hoy F5J, F3J, ALES, Duración térmica, F3L y F5L. F3B y F3K aparecen
```

Find:

```text
puntúa F5J, F3J, ALES y Duración térmica. Los campos
```

Replace with:

```text
puntúa F5J, F3J, ALES, Duración térmica, F3L y F5L. Los campos
```

Find:

```text
F3B, F3K y F3L todavía no están disponibles.
```

Replace with:

```text
F3B y F3K todavía no están disponibles.
```

Find:

```text
        "outro": "En ALES y Duración térmica, el panel de en
```

Replace with:

```text
        "f3l": "F3L: tiempo en segundos enteros (por debajo del tiempo de trabajo) y aterrizaje. Un vuelo que pasa del tiempo máximo de vuelo pierde dos puntos por cada segundo de más. Un aterrizaje tardío y Sin bonificación de aterrizaje conservan los puntos de vuelo y no dan bonificación de aterrizaje. Fuera de límites (fuera de la zona de aterrizaje fijada por el director de la competición) y Más de 30 segundos tarde puntúan cero. No hay altura de lanzamiento ni reinicio del motor.",
        "f5l": "F5L: los mismos campos que F3L y, además, Limitador de lanzamiento no válido, que puntúa cero. La altura de lanzamiento no se registra y no cambia la puntuación.",
        "outro": "En ALES y Duración térmica, el panel de en
```

#### Edit `apps/soar_score_web/src/messages/fr.json`

Find:

```text
ALES, Thermique"
```

Replace with:

```text
ALES, Thermique, F3L, F5L"
```

Find:

```text
l'une des disciplines ALES, F3J, F5J ou Thermal Duration.
```

Replace with:

```text
l'une des disciplines ALES, F3J, F5J, Thermal Duration, F3L ou F5L.
```

Find:

```text
note aujourd'hui F5J, F3J, ALES et Durée thermique. F3B, F3K et F3L sont
```

Replace with:

```text
note aujourd'hui F5J, F3J, ALES, Durée thermique, F3L et F5L. F3B et F3K sont
```

Find:

```text
note F5J, F3J, ALES et Durée thermique. Les champs
```

Replace with:

```text
note F5J, F3J, ALES, Durée thermique, F3L et F5L. Les champs
```

Find:

```text
F3B, F3K et F3L ne sont pas encore disponibles.
```

Replace with:

```text
F3B et F3K ne sont pas encore disponibles.
```

Find:

```text
        "outro": "En ALES et Durée thermique, le panneau de
```

Replace with:

```text
        "f3l": "F3L : temps en secondes entières (sous le temps de travail) et atterrissage. Un vol au-delà du temps de vol maximal perd deux points par seconde de dépassement. Un atterrissage tardif et Pas de bonus d'atterrissage gardent les points de vol et ne donnent aucun bonus d'atterrissage. Hors limites (hors de la zone d'atterrissage fixée par le directeur du concours) et Plus de 30 secondes de retard valent zéro. Il n'y a ni hauteur de lancement ni redémarrage du moteur.",
        "f5l": "F5L : les mêmes champs que F3L, plus Limiteur de lancement non valide, qui vaut zéro. La hauteur de lancement n'est pas enregistrée et ne change pas le score.",
        "outro": "En ALES et Durée thermique, le panneau de
```

#### Edit `apps/soar_score_web/src/messages/it.json`

Find:

```text
ALES, Termica"
```

Replace with:

```text
ALES, Termica, F3L, F5L"
```

Find:

```text
ALES, F3J, F5J e Thermal Duration.
```

Replace with:

```text
ALES, F3J, F5J, Thermal Duration, F3L e F5L.
```

Find:

```text
calcola F5J, F3J, ALES e Durata termica. F3B, F3K e F3L sono elencate
```

Replace with:

```text
calcola F5J, F3J, ALES, Durata termica, F3L e F5L. F3B e F3K sono elencate
```

Find:

```text
calcola F5J, F3J, ALES e Durata termica. I campi
```

Replace with:

```text
calcola F5J, F3J, ALES, Durata termica, F3L e F5L. I campi
```

Find:

```text
F3B, F3K e F3L non sono ancora disponibili.
```

Replace with:

```text
F3B e F3K non sono ancora disponibili.
```

Find:

```text
        "outro": "In ALES e Durata termica, il pannello di i
```

Replace with:

```text
        "f3l": "F3L: tempo in secondi interi (sotto il tempo di lavoro) e atterraggio. Un volo oltre il tempo di volo massimo perde due punti per ogni secondo in più. Un atterraggio in ritardo e Nessun bonus di atterraggio mantengono i punti di volo e non danno bonus di atterraggio. Fuori limiti (fuori dalla zona di atterraggio stabilita dal direttore di gara) e Oltre 30 secondi di ritardo valgono zero. Non ci sono altezza di lancio né riavvio del motore.",
        "f5l": "F5L: gli stessi campi di F3L, più Limitatore di lancio non valido, che vale zero. L'altezza di lancio non viene registrata e non cambia il punteggio.",
        "outro": "In ALES e Durata termica, il pannello di i
```

#### Edit `apps/soar_score_web/src/app/[locale]/docs/scoring/page.tsx`

Find:

```text
        <li>{t('entering.byDiscipline.thermal')}</li>
```

Replace with:

```text
        <li>{t('entering.byDiscipline.thermal')}</li>
        <li>{t('entering.byDiscipline.f3l')}</li>
        <li>{t('entering.byDiscipline.f5l')}</li>
```

#### Edit `apps/soar_score_web/src/app/sitemap.ts`

Find:

```text
  '/docs/participant-scoring/disciplines/f3j',
```

Replace with:

```text
  '/docs/participant-scoring/disciplines/f3j',
  '/docs/participant-scoring/disciplines/f3l',
```

Find:

```text
  '/docs/participant-scoring/disciplines/f5j',
```

Replace with:

```text
  '/docs/participant-scoring/disciplines/f5j',
  '/docs/participant-scoring/disciplines/f5l',
```

#### Edit `apps/soar_score_web/src/app/[locale]/docs/participant-scoring/page.tsx`

Find:

```text
        <Link href="/docs/participant-scoring/disciplines/f3j">F3J</Link> and{' '}
        <Link href="/docs/participant-scoring/disciplines/td">
          Thermal duration
        </Link>
        .
```

Replace with:

```text
        <Link href="/docs/participant-scoring/disciplines/f3j">F3J</Link>,{' '}
        <Link href="/docs/participant-scoring/disciplines/td">
          Thermal duration
        </Link>
        , <Link href="/docs/participant-scoring/disciplines/f3l">F3L</Link> and{' '}
        <Link href="/docs/participant-scoring/disciplines/f5l">F5L</Link>.
```

Find:

```text
          <strong>Over-flight of more than one minute</strong> case.
```

Replace with:

```text
          <strong>Over-flight of more than one minute</strong> case. F3L and F5L
          contests have <strong>Over 30 seconds late</strong> instead, F5L also
          has <strong>Launch limiter invalid</strong>, and their out of bounds
          means outside the landing zone set by the contest director.
```

#### Create `apps/soar_score_web/src/app/[locale]/docs/participant-scoring/disciplines/f3l/page.tsx`

```text
import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Callout } from '@/components/docs/bits';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'F3L score entry quick reference',
);

/** F3L quick reference (`/docs/participant-scoring/disciplines/f3l`).
 *  Source: plan/business-requirements/disciplines/f3l.md. */
export default function F3lScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>F3L</b> · Quick reference
      </p>
      <h1>F3L score entry</h1>
      <p className="lede">
        The fields on the F3L form with the default configuration, and how they
        turn into points.
      </p>

      <h2>The fields</h2>
      <table>
        <thead>
          <tr>
            <th scope="col">Field</th>
            <th scope="col">What to enter</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Time flown</td>
            <td>
              Your last flight, in whole seconds, from release to landing or to
              the end of the working time. Type digits, not a colon: 555 for
              5:55. Aim for the maximum flight time (6:00 by default): each second
              over it is taken off. The time must stay under the working time
              (9:00 by default).
            </td>
          </tr>
          <tr>
            <td>Landing</td>
            <td>
              Pick from the contest&apos;s landing table. Depending on the
              director it reads as distance from the spot or as points.
            </td>
          </tr>
          <tr>
            <td>Late landing</td>
            <td>
              You landed up to 30 seconds after the working time ended. The
              flight points stay, and the landing scores zero.
            </td>
          </tr>
          <tr>
            <td>Out of bounds</td>
            <td>
              Landed outside the landing zone set by the contest director.
              Scores zero.
            </td>
          </tr>
          <tr>
            <td>Over 30 seconds late</td>
            <td>
              Landed more than 30 seconds after the working time ended. Scores
              zero.
            </td>
          </tr>
          <tr>
            <td>Flight penalty</td>
            <td>
              Whole points for an infraction on this flight. Deducted before the
              group score and dropped with the round if the round is dropped.
            </td>
          </tr>
        </tbody>
      </table>
      <p>
        F3L has no launch height and no motor restart. Only one zero condition
        can be on at a time, and it clears the time, the landing and Late
        landing.
      </p>

      <h2>How the score is worked out</h2>
      <ol>
        <li>
          <strong>Counted time</strong> = the time flown, up to the maximum
          flight time. Past it, each second over is taken off the maximum: 6:05
          {' '}counts as 5:55.
        </li>
        <li>
          <strong>Flight points</strong> = counted seconds &times; points per
          second (2 by default).
        </li>
        <li>
          <strong>Raw score</strong> = flight points + landing bonus &minus;
          flight penalty, never below zero.
        </li>
        <li>
          <strong>Group score</strong>: the best raw score in the group becomes
          1000 and the others scale to it, rounded to a whole number.
        </li>
      </ol>
      <Callout label="Worked example">
        <p>
          A pilot flies 6:04, which counts as 5:56 (356 seconds), and lands for
          100: 712 + 100 = 812 raw, the best in the group, so 1000. Another
          flies 5:00 and lands 10 seconds after the working time ended: 600 + 0
          = 600 raw. 600 &divide; 812 &times; 1000 = 739.
        </p>
      </Callout>
      <p>
        Re-flights, drop rules and ties are the director&apos;s side of the
        rules; results pages show them as described in{' '}
        <Link href="/docs/contests-and-scores">
          Finding Contests and Results
        </Link>
        .
      </p>
    </>
  );
}
```

#### Create `apps/soar_score_web/src/app/[locale]/docs/participant-scoring/disciplines/f5l/page.tsx`

```text
import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Callout } from '@/components/docs/bits';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'F5L score entry quick reference',
);

/** F5L quick reference (`/docs/participant-scoring/disciplines/f5l`).
 *  Source: plan/business-requirements/disciplines/f5l.md. */
export default function F5lScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>F5L</b> · Quick reference
      </p>
      <h1>F5L score entry</h1>
      <p className="lede">
        The fields on the F5L form with the default configuration, and how they
        turn into points.
      </p>

      <h2>The fields</h2>
      <table>
        <thead>
          <tr>
            <th scope="col">Field</th>
            <th scope="col">What to enter</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Time flown</td>
            <td>
              Your last flight, in whole seconds, from release to landing or to
              the end of the working time. Type digits, not a colon: 555 for
              5:55. Aim for the maximum flight time (6:30 by default): each second
              over it is taken off. The time must stay under the working time
              (9:00 by default).
            </td>
          </tr>
          <tr>
            <td>Landing</td>
            <td>
              Pick from the contest&apos;s landing table. Depending on the
              director it reads as distance from the spot or as points.
            </td>
          </tr>
          <tr>
            <td>Late landing</td>
            <td>
              You landed up to 30 seconds after the working time ended. The
              flight points stay, and the landing scores zero.
            </td>
          </tr>
          <tr>
            <td>Out of bounds</td>
            <td>
              Landed outside the landing zone set by the contest director.
              Scores zero.
            </td>
          </tr>
          <tr>
            <td>Over 30 seconds late</td>
            <td>
              Landed more than 30 seconds after the working time ended. Scores
              zero.
            </td>
          </tr>
          <tr>
            <td>Launch limiter invalid</td>
            <td>
              The launch limiter was not set as the rules require. Scores zero.
              The director normally sets this after an inspection.
            </td>
          </tr>
          <tr>
            <td>Flight penalty</td>
            <td>
              Whole points for an infraction on this flight. Deducted before the
              group score and dropped with the round if the round is dropped.
            </td>
          </tr>
        </tbody>
      </table>
      <p>
        F5L has no launch height and no motor restart. Only one zero condition
        can be on at a time, and it clears the time, the landing and Late
        landing.
      </p>

      <h2>How the score is worked out</h2>
      <ol>
        <li>
          <strong>Counted time</strong> = the time flown, up to the maximum
          flight time. Past it, each second over is taken off the maximum: 6:35
          {' '}counts as 6:25.
        </li>
        <li>
          <strong>Flight points</strong> = counted seconds &times; points per
          second (2 by default).
        </li>
        <li>
          <strong>Raw score</strong> = flight points + landing bonus &minus;
          flight penalty, never below zero.
        </li>
        <li>
          <strong>Group score</strong>: the best raw score in the group becomes
          1000 and the others scale to it, rounded to a whole number.
        </li>
      </ol>
      <Callout label="Worked example">
        <p>
          A pilot flies exactly 6:30 (390 seconds) and lands for 99: 780 + 99 =
          879 raw, the best in the group, so 1000. Another flies 6:37, which
          counts as 6:23 (383 seconds), and lands for 91: 766 + 91 = 857 raw.
          857 &divide; 879 &times; 1000 = 975.
        </p>
      </Callout>
      <p>
        Re-flights, drop rules and ties are the director&apos;s side of the
        rules; results pages show them as described in{' '}
        <Link href="/docs/contests-and-scores">
          Finding Contests and Results
        </Link>
        .
      </p>
    </>
  );
}
```
