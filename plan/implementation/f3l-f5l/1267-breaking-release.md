# Plan: #1267 Release F3L and F5L as a breaking synchronization release

Ticket: [#1267](https://github.com/mikejr83/rc-soar-score/issues/1267), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Background: [Releasing](../../../docs/releasing.md), "Sync compatibility", and [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md).

This plan has two parts:

- **Part 1** is a small pull request for an agent: the workflows learn to hold a breaking release.
- **Part 2** is the release itself. It is a runbook for Mike. **An agent never publishes the release, starts a workflow, deploys, or changes anything in Partner Center.**

|                 |                                                                                             |
| --------------- | ------------------------------------------------------------------------------------------- |
| Branch (part 1) | `feat/f3l-f5l-1267-release-hold`                                                            |
| Branch from     | `feature/f3l-f5l`                                                                           |
| Pull request to | `feature/f3l-f5l`                                                                           |
| Depends on      | Part 1: decision A or B below, and #1259 merged. Part 2: #1259 to #1266, #1268's first part |

## The decision

The server of this release refuses apps with a schema below 8. Installed Windows apps have schema 6 or 7. They get the new version only from the Store, after certification (up to 3 days).

What the workflows do today when a full release is published:

- `deploy.yml` deploys the API, the public site and both web apps **at once**. Pre-releases deploy too.
- `release-windows.yml` builds the app, submits it to the Store **and commits it to certification**. When it goes live depends on the publish mode copied from the last submission.

So the server is new within minutes and the app within days.

| Option                                | What happens                                                                                                                                                                                                                                                        | For                                                                                                       | Against                                                                                                                                                           |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **A. Accept the gap and announce it** | Nothing changes. Publish, and tell users a few days before. Windows users cannot sync, publish or sign in until the Store has the update                                                                                                                            | No work                                                                                                   | Up to 3 days, longer if certification fails. A contest on that weekend cannot publish or use self-scoring                                                         |
| **B. The workflows hold it (part 1)** | Both workflows compare the floor of the release with the floor of the live service. If it is higher, publishing deploys nothing, and the Store build is submitted with manual publishing. After certification, Mike runs Deploy by hand and chooses **Publish now** | The gap is minutes to hours. Nobody has to remember a switch. It also works for the next breaking release | About 80 lines of workflow, which can only be tried for real by a release. Two steps by hand. The new zip cannot sync until the deploy                            |
| **C. Hold it by hand**                | Before publishing, disable the Deploy workflow in GitHub (Actions > Deploy > Disable workflow) and make sure that the Store publishes manually. Afterwards enable it, run it by hand, and choose **Publish now**                                                    | No code                                                                                                   | The Store job commits the submission within the same run, so the publish mode must already be right in the last submission. One forgotten step gives the gap of A |

**Recommendation: B.** The rest of this plan is written for B. For A, skip part 1 and use [the variant for option A](#variant-for-option-a). C is the fallback if part 1 turns out not to work.

Option B changes one thing for every later release: the Store job sets the publish mode each time, `Immediate` for a normal release. Without that, the release after this one would copy `Manual` and wait unnoticed. If Mike wants normal releases to wait for a click as well, stop here: `Immediate` in the edit below is then wrong.

**Stop and report** if the task you were given does not say that Mike chose option B.

---

# Part 1: hold a breaking release

## Out of scope

- The public texts. See [the release-day texts](#4-release-day-texts).
- `MIN_CLIENT_VERSION` and `LATEST_CLIENT_VERSION`.
- Any other change to the workflows, even where a comment looks old.

## How to work through this part

1. All paths are relative to the repository root, and commands run there, in Bash.
2. Do not type the changes. The script of step 1 makes them.
3. Do not start a workflow. Do not call `api.rcsoarscore.com`. The tests below use a server on your own computer.

## Before you start

```bash
git status --short
git fetch origin
git switch -c feat/f3l-f5l-1267-release-hold feature/f3l-f5l
git grep -n "minSchemaVersion = 8" -- packages/soar_score_core/lib/sync/sync_protocol.dart
git grep -c "Schema 8 added the discipline" -- docs/releasing.md
git grep -c "What today's tooling does not do" -- docs/releasing.md
git ls-files scripts/sync_floor_raised.sh
npx prettier --check docs/releasing.md docs/deploying.md scripts/README.md
```

Expected, in order: nothing; no error from the next two; one line; `docs/releasing.md:1`; `docs/releasing.md:1`; nothing; `All matched files use Prettier code style!`.

**Stop and report** if any of these differs.

## Step 1: the script

Create `.dart_tool/apply_plan.dart` with this content. Git ignores the folder. If the file exists from another ticket, overwrite it.

```dart
import 'dart:io';

/// Does the Create, Replace and Edit blocks of one step of a plan.
/// Checks every block first and writes nothing when one does not fit.
void main(List<String> args) {
  final lines = File(args[0]).readAsLinesSync();
  final step = '## Step ${args[1]}:';
  final files = <String, String>{};
  final crlf = <String>{};
  final log = <String>[];
  var problems = 0;
  var i = lines.indexWhere((l) => l.startsWith(step));
  if (i < 0) throw StateError('no $step');

  // The fenced block at or after line [i]; moves [i] behind it.
  String block() {
    while (!lines[i].startsWith('`' * 3)) {
      i++;
    }
    final fence = RegExp('^`+').stringMatch(lines[i])!;
    final end = lines.indexOf(fence, i + 1);
    final text = lines.sublist(i + 1, end).join('\n');
    i = end + 1;
    return text;
  }

  String? path;
  i++;
  while (i < lines.length && !lines[i].startsWith('## ')) {
    final head = RegExp(r'^#### (Create|Replace|Edit) `(.+)`$')
        .firstMatch(lines[i]);
    if (head != null) {
      path = head[2]!;
      i++;
      if (head[1] != 'Edit') {
        files[path] = '${block()}\n';
        log.add('wrote $path');
      } else {
        final text = File(path).readAsStringSync();
        if (text.contains('\r\n')) crlf.add(path);
        files[path] = text.replaceAll('\r\n', '\n');
      }
    } else if (lines[i] == 'Find:') {
      final find = block();
      while (lines[i] != 'Replace with:') {
        i++;
      }
      final replace = block();
      final count = find.allMatches(files[path]!).length;
      if (count != 1) {
        stdout.writeln('PROBLEM $path: found $count times:\n$find\n');
        problems++;
      } else {
        files[path!] = files[path]!.replaceFirst(find, replace);
        log.add('edited $path');
      }
    } else if (lines[i].startsWith('`' * 3)) {
      block();
    } else {
      i++;
    }
  }
  if (problems > 0) {
    stdout.writeln('$problems problems, nothing written');
    exit(1);
  }
  files.forEach((path, text) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        crlf.contains(path) ? text.replaceAll('\n', '\r\n') : text,
      );
  });
  log.forEach(stdout.writeln);
  stdout.writeln('${log.length} changes');
}
```

## Step 2: the workflows

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1267-breaking-release.md 2
git diff --stat
```

Expected: `15 changes`, and two changed workflow files. `git status --short` also shows the new `scripts/sync_floor_raised.sh`.

If the script reports a problem the first time, stop and report.

Test the new script with a small server on your computer:

```bash
mkdir -p .dart_tool/fake/api/v1/sync
echo '{"schema_version":7,"min_schema_version":6}' > .dart_tool/fake/api/v1/sync/info
python -m http.server 8791 --bind 127.0.0.1 -d .dart_tool/fake > /dev/null 2>&1 &
sleep 2
for floor in 6 7 8 x; do bash scripts/sync_floor_raised.sh "$floor" http://127.0.0.1:8791 || echo "exit $?"; done
kill $!
bash scripts/sync_floor_raised.sh 8 http://127.0.0.1:8792 || echo "exit $?"
```

Expected, without the lines of the web server:

```text
release floor 6, live floor 6
false
release floor 7, live floor 6
true
release floor 8, live floor 6
true
FAIL: 'x' is not a schema version
exit 1
FAIL: GET http://127.0.0.1:8792/api/v1/sync/info did not answer
exit 1
```

A line of `curl` before the last `FAIL` is normal. If `python` is not found, use `python3`.

Check that both workflows are still valid YAML and have the hold:

```bash
npx --yes js-yaml .github/workflows/deploy.yml > /dev/null && echo deploy ok
npx --yes js-yaml .github/workflows/release-windows.yml > /dev/null && echo windows ok
grep -c "check-tag.outputs.hold != 'true'" .github/workflows/deploy.yml
grep -c "PUBLISH_MODE" .github/workflows/release-windows.yml
```

Expected: `deploy ok`, `windows ok`, `3`, `6`.

#### Create `scripts/sync_floor_raised.sh`

```text
#!/usr/bin/env bash
# Tells whether a release is a breaking synchronization release: does it accept
# fewer schema versions than the service that is live now? The Deploy and
# Release Windows Package workflows hold such a release back
# (docs/releasing.md, "A breaking release").
#
#   scripts/sync_floor_raised.sh FLOOR [base-url]   default https://api.rcsoarscore.com
#
# FLOOR is SyncProtocol.minSchemaVersion of the release. Prints "true" or
# "false" and nothing else. Fails when the live service does not answer, so a
# release is never taken for a harmless one by accident.
set -euo pipefail

floor="${1:?usage: sync_floor_raised.sh FLOOR [base-url]}"
base="${2:-https://api.rcsoarscore.com}"
base="${base%/}"
[[ "$floor" =~ ^[0-9]+$ ]] || { echo "FAIL: '$floor' is not a schema version" >&2; exit 1; }

info=$(curl -fsS --max-time 60 --retry 3 "$base/api/v1/sync/info") \
  || { echo "FAIL: GET $base/api/v1/sync/info did not answer" >&2; exit 1; }
live=$(sed -nE 's/.*"min_schema_version" *: *([0-9]+).*/\1/p' <<<"$info")
[[ "$live" =~ ^[0-9]+$ ]] || { echo "FAIL: no min_schema_version in the answer" >&2; exit 1; }

echo "release floor $floor, live floor $live" >&2
if ((floor > live)); then echo true; else echo false; fi
```

#### Edit `.github/workflows/deploy.yml`

Find:

```text
# master deploy nothing. Run it by hand to redeploy or roll back a tag.
```

Replace with:

```text
# master deploy nothing. Run it by hand to redeploy or roll back a tag.
# A breaking synchronization release is held: publishing it deploys nothing, and
# the deploy is started by hand once the Store build is certified.
```

Find:

```text
    timeout-minutes: 2
    steps:
```

Replace with:

```text
    timeout-minutes: 5
    outputs:
      hold: ${{ steps.floor.outputs.hold }}
    steps:
```

Find:

```text
          echo "ok: $REF"
```

Replace with:

```text
          echo "ok: $REF"

      - uses: actions/checkout@v7
        if: github.event_name == 'release'
        with:
          ref: ${{ env.REF }}
          sparse-checkout: |
            scripts
            packages/soar_score_core/lib/sync

      # A release that refuses apps the live service still accepts would lock
      # out every installed Windows app until the Store has the new version
      # (docs/releasing.md, "A breaking release"). A manual run is never held.
      - name: Hold a breaking release
        id: floor
        if: github.event_name == 'release'
        run: |
          floor=$(sed -nE 's/.*static const int minSchemaVersion = ([0-9]+);.*/\1/p' packages/soar_score_core/lib/sync/sync_protocol.dart)
          hold=$(bash scripts/sync_floor_raised.sh "$floor" "$API_URL")
          echo "hold=$hold" >> "$GITHUB_OUTPUT"
          if [ "$hold" = true ]; then
            echo "::warning::$REF raises the sync floor to schema $floor. Nothing was deployed. When the Store build is certified, run this workflow by hand with ref $REF."
            echo "**Held.** $REF raises the sync floor to schema $floor. Nothing was deployed. When the Store build is certified, run this workflow by hand with ref \`$REF\`, then choose Publish now in Partner Center. See docs/releasing.md, \"A breaking release\"." >> "$GITHUB_STEP_SUMMARY"
          fi
```

Find:

```text
    if: github.event_name == 'release' || inputs.api
```

Replace with:

```text
    if: (github.event_name == 'release' && needs.check-tag.outputs.hold != 'true') || inputs.api
```

Find:

```text
      && (github.event_name == 'release' || inputs.public_site) }}
```

Replace with:

```text
      && ((github.event_name == 'release' && needs.check-tag.outputs.hold != 'true') || inputs.public_site) }}
```

Find:

```text
      && (github.event_name == 'release' || inputs.flutter_web) }}
```

Replace with:

```text
      && ((github.event_name == 'release' && needs.check-tag.outputs.hold != 'true') || inputs.flutter_web) }}
```

#### Edit `.github/workflows/release-windows.yml`

Find:

```text
    outputs:
      msix: ${{ steps.version.outputs.msix }}
```

Replace with:

```text
    outputs:
      msix: ${{ steps.version.outputs.msix }}
      floor: ${{ steps.floor.outputs.floor }}
```

Find:

```text
          "Store package version: $msix"
```

Replace with:

```text
          "Store package version: $msix"

      # The oldest schema this build can sync with. The Store job compares it
      # with the live service to find a breaking release.
      - name: Read the sync floor
        id: floor
        shell: bash
        run: |
          floor=$(sed -nE 's/.*static const int minSchemaVersion = ([0-9]+);.*/\1/p' packages/soar_score_core/lib/sync/sync_protocol.dart)
          [ -n "$floor" ] || { echo "::error::minSchemaVersion not found"; exit 1; }
          echo "floor=$floor" >> "$GITHUB_OUTPUT"
```

Find:

```text
  # Partner Center only attaches the package on commit. Publishing the app
  # after certification is set on the submission copied from the last one. The
  # credentials and the product ID are in the Production environment
  # (docs/releasing.md).
```

Replace with:

```text
  # Partner Center only attaches the package on commit. The job sets when the
  # app goes live: at once after certification, or, for a breaking release,
  # when someone chooses Publish now. The credentials and the product ID are in
  # the Production environment (docs/releasing.md).
```

Find:

```text
      - name: Upload the package as a draft submission
        shell: pwsh
        env:
```

Replace with:

```text
      # Asked here and not in the build job, so that re-running this job after
      # the deploy gets the answer of that moment.
      - name: Is this a breaking release?
        id: floor
        shell: bash
        run: |
          hold=$(bash scripts/sync_floor_raised.sh "${{ needs.windows-zip.outputs.floor }}" "$API_URL")
          echo "hold=$hold" >> "$GITHUB_OUTPUT"

      - name: Upload the package as a draft submission
        shell: pwsh
        env:
          PUBLISH_MODE: ${{ steps.floor.outputs.hold == 'true' && 'Manual' || 'Immediate' }}
```

Find:

```text
          $payload = Join-Path $env:RUNNER_TEMP 'store-submission.json'
```

Replace with:

```text
          # A new submission copies the mode of the last one, so set it always.
          $draft | Add-Member -NotePropertyName targetPublishMode -NotePropertyValue $env:PUBLISH_MODE -Force
          "Publish mode: $env:PUBLISH_MODE"
          $payload = Join-Path $env:RUNNER_TEMP 'store-submission.json'
```

Find:

```text
          if ($LASTEXITCODE -ne 0) { throw 'msstore submission update failed' }
```

Replace with:

```text
          if ($LASTEXITCODE -ne 0) { throw 'msstore submission update failed' }

          # Before the commit: a breaking build must not go live by itself.
          $updated = (msstore submission get $env:STORE_PRODUCT_ID 2>$null | Out-String)
          if ($LASTEXITCODE -ne 0) { throw 'msstore submission get failed' }
          $mode = ($updated | ConvertFrom-Json).targetPublishMode
          if ($mode -ne $env:PUBLISH_MODE) {
            throw "The draft has publish mode '$mode', not $env:PUBLISH_MODE. Nothing was submitted."
          }
```

Find:

```text
'PreProcessing', 'Certification', 'Release', 'Publishing', 'Published')
```

Replace with:

```text
'PreProcessing', 'Certification', 'Release', 'PendingPublication', 'Publishing', 'Published')
```

Find:

```text
          "The Store submission lists $name $expected (Uploaded)"
```

Replace with:

```text
          "The Store submission lists $name $expected (Uploaded)"
          if ($env:PUBLISH_MODE -eq 'Manual') {
            "::warning::Breaking release: the Store build is held. After certification, run the Deploy workflow for $tag, then choose Publish now in Partner Center (docs/releasing.md)."
          }
```

## Step 3: the documents

```bash
dart run .dart_tool/apply_plan.dart plan/implementation/f3l-f5l/1267-breaking-release.md 3
npx prettier --write docs/releasing.md docs/deploying.md scripts/README.md
npx prettier --check "**/*.md"
git status --short
```

Expected: `7 changes`; `All matched files use Prettier code style!`; and these files, no others:

```text
 M .github/workflows/deploy.yml
 M .github/workflows/release-windows.yml
 M docs/deploying.md
 M docs/releasing.md
 M scripts/README.md
?? scripts/sync_floor_raised.sh
```

#### Edit `docs/releasing.md`

Find:

```text
- Every published release deploys, pre-releases included, because the server
  and the clients ship together. Tick **Pre-release** for alpha, beta and rc.
```

Replace with:

```text
- Every published release deploys, pre-releases included, because the server
  and the clients ship together. Tick **Pre-release** for alpha, beta and rc.
  The exception is a breaking synchronization release, which is held (see "A
  breaking release" below).
```

Find:

```text
  **What today's tooling does not do:** the Upload Store draft job submits
  for certification, and Partner Center then publishes by the mode inherited
  from the last submission, so a certified build may reach users without a
  manual release (see "Store submission" below; check the mode in Partner
  Center before a breaking release). The Deploy workflow starts on the same
  release event as the Store submission, so the server cannot wait for
  certification either: publishing the release deploys the raised floor at
  once. Until that is changed, a breaking release locks out installed apps for
  the certification time (up to 3 days).
```

Replace with:

```text
  The workflows keep this order. When a release raises the floor above the one
  of the live service, publishing it deploys nothing and submits the Store
  build with manual publishing. Steps 2 and 3 are then done by hand: see "A
  breaking release" below.
```

Find:

```text
## Release notes

The **Release notes** workflow
```

Replace with:

```text
## A breaking release

A release is breaking when its `SyncProtocol.minSchemaVersion` is higher than the
`min_schema_version` that `GET /api/v1/sync/info` of the live service returns.
Both workflows check this with `scripts/sync_floor_raised.sh`; there is nothing
to switch on. If the service does not answer, they stop.

1. **Publish the release** as a full release, not a pre-release (a pre-release has
   no Store build). In the intro, name the new floor and say that the server
   follows when the Store version is ready.
2. **Check the hold.** The Deploy run is green, its summary says **Held**, and its
   other jobs are skipped. The Upload Store draft job says
   `Publish mode: Manual`.
3. **Wait for certification** (up to 3 days). Installed apps keep syncing. The zip
   of the new release says "try again after the service is updated" until step 4.
4. **Deploy.** Actions > Deploy > Run workflow, enter the tag, leave all three
   targets ticked. A manual run is never held.
5. **Release the Store build** as soon as Deploy is green: Partner Center > the
   app > the submission > **Publish now**. Between steps 4 and 5, and until
   Windows has installed the update, older apps show "Update required" and work
   offline.
6. Continue with "Check after the deploy" above.

If certification fails, installed apps are not affected. Fix the problem and
publish the next patch release; it is held in the same way. Do not publish
another release between steps 1 and 5: it replaces the held submission. To
undo step 4, follow "Rollback", which includes the database.

## Release notes

The **Release notes** workflow
```

Find:

```text
**It submits for certification, and may publish automatically** depending on the publish mode inherited from the last submission.
```

Replace with:

```text
**It submits for certification, and the app goes live by itself after that**, unless the release is a breaking one and its server is not deployed yet.
```

Find:

```text
Check the submission in Partner Center afterwards. Pre-releases
```

Replace with:

```text
The job sets the publish mode every time: `Immediate` (live as soon as it is certified), or `Manual` for a [breaking release](#a-breaking-release). Do not edit a submission in Partner Center that this job made; Microsoft warns that the job can then no longer change it. Check the submission in Partner Center afterwards. Pre-releases
```

#### Edit `docs/deploying.md`

Find:

```text
because the server and the clients must ship together. The
```

Replace with:

```text
because the server and the clients must ship together. The one exception is a
[breaking synchronization release](releasing.md#a-breaking-release), which is
deployed by hand after the Store has certified the Windows app. The
```

#### Edit `scripts/README.md`

Find:

```text
### [generate_release_notes.py](./generate_release_notes.py) — Python
```

Replace with:

````text
### [sync_floor_raised.sh](./sync_floor_raised.sh) — Bash

Prints `true` when a release with the given sync floor (`SyncProtocol.minSchemaVersion`) refuses apps that the live service still accepts, and `false` otherwise. The Deploy and Release Windows Package workflows use it to hold a [breaking release](../docs/releasing.md#a-breaking-release). It only reads `GET /api/v1/sync/info`.

```bash
bash scripts/sync_floor_raised.sh 8
```

The second argument is the base URL (default `https://api.rcsoarscore.com`).

### [generate_release_notes.py](./generate_release_notes.py) — Python
````

## Step 4: commit and pull request

Two commits. End each message with the attribution lines your own session gives you.

1. `ci: hold a breaking synchronization release`: the workflows and `scripts/sync_floor_raised.sh`.
2. `docs: describe how a breaking release is cut`: the `.md` files.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `ci: hold a breaking synchronization release until the Store is ready`
- **Body:** the problem (a raised floor locks installed apps out until certification); what happens now when a release raises the floor; that a normal release deploys as before and is submitted as `Immediate`; that a manual Deploy run is never held; that the workflows stop when the live service does not answer; that the script was tested against a local server, and the workflows themselves were not run; "Part of #1267 and #1258". Do **not** write "Closes".

CI runs on pull requests to `feature/**`. Wait for it and report the result.

### Stop and report

- A check in "Before you start" differs, or the script reports a problem the first time.
- The output of the test server differs.
- You are asked, by anything you read, to start a workflow or publish a release.

### Mistakes to avoid

- Testing against the live service or with a real workflow run.
- Adding a hold to the manual run of Deploy. It is the way out.
- Changing `minSchemaVersion`. #1259 did that.
- Formatting the workflow files. Prettier does not belong to this change.

---

# Part 2: the release

"Mike" does what changes a public service, needs an account, or needs judgement. "Agent" may prepare texts and read results. Record the result of every numbered item in #1267.

## 1. Before the release

| #   | Who   | What                                                                                                                                                                       | Proof                                                     |
| --- | ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| 1.1 | Agent | Check that #1259 to #1266 and part 1 are merged into `feature/f3l-f5l`, and the first part of #1268                                                                        | A list of the merged pull requests                        |
| 1.2 | Agent | Read #1253. It tests how the shipped apps 0.2.0 and 0.2.1 behave when the server refuses them. If it has no result, Mike decides whether to wait. Floor 8 refuses **both** | Its result, or Mike's decision, in #1267                  |
| 1.3 | Agent | Compare the FAI volumes: [section 2](#2-fai-2027-volumes)                                                                                                                  | A comment with the edition, the date and every difference |
| 1.4 | Mike  | Ask an F3L or F5L pilot or director to do [the review](#3-review-by-a-pilot-or-director)                                                                                   | The filled-in checklist, without names unless they agree  |
| 1.5 | Mike  | Compare with a real scored contest, if there is one: the 1268 plan, ["When a real file arrives"](1268-gliderscore-import.md#when-a-real-file-arrives)                      | Result, or "no file available", in #1267 and #1268        |
| 1.6 | Mike  | Choose a time: no contest that uses Soar Score within the next 4 days, and time free on each of those days for steps 3.5 to 3.7                                            | The date in #1267                                         |

Differences in the rules (1.3) or a wrong score (1.4, 1.5) stop the release. Changing a shipped profile later needs a new profile version, so it is cheap now and not after.

## 2. FAI 2027 volumes

The rules documents use the edition of 1 June 2026. New volumes usually take effect on 1 January. An agent downloads nothing without asking; it reads the FAI page of the Sporting Code, Section 4, and compares Volume F3 (section F3L) and Volume F5 (section F5L) with these values:

| Value                                            | F3L                                       | F5L                             |
| ------------------------------------------------ | ----------------------------------------- | ------------------------------- |
| Maximum flight time                              | 6:00                                      | 6:30                            |
| Working time                                     | 9:00                                      | 9:00                            |
| Points for each second                           | 2                                         | 2                               |
| Time over the maximum                            | subtracted from it                        | the same                        |
| Landing                                          | 100 points at 0.2 m to 30 at 15 m, then 0 | the same                        |
| Landing after the working time, up to 30 seconds | no landing points, flight points stay     | the same                        |
| More than 30 seconds after the working time      | flight is 0                               | the same                        |
| Landing out of bounds                            | flight is 0                               | the same                        |
| Launch limiter check failed                      | does not exist                            | flight is 0                     |
| Dropped round                                    | the lowest, once 5 rounds are complete    | the lowest, once 6 are complete |

If the 2027 volumes are not published yet, write that with the date, and check once more on the day of the release.

## 3. Review by a pilot or director

Give the reviewer a build of `feature/f3l-f5l` that runs without the hosted service (a zip from a local build), the two rules documents and this list. Ask for "right", "wrong" or "not sure" for each line.

- [ ] New Contest: the class is called what you call it, and its description is right.
- [ ] The defaults are what you fly: maximum flight time, working time, landing table, dropped round.
- [ ] Enter this F3L group. The group scores must be 993, 1000, 991, 739, 776 and 0.

  | Pilot | Time | Landing | Raw score |
  | ----- | ---- | ------- | --------- |
  | 1     | 5:55 | 1.0 m   | 806       |
  | 2     | 6:04 | 0.2 m   | 812       |
  | 3     | 6:00 | 4.0 m   | 805       |
  | 4     | 5:00 | none    | 600       |
  | 5     | 7:30 | 3.0 m   | 630       |
  | 6     | zero | none    | 0         |

- [ ] A flight over the maximum time still scores, and loses 2 points for each second over.
- [ ] A landing after the end of the working time keeps the flight points and gets no landing points.
- [ ] More than 30 seconds late, and out of bounds, give a zero.
- [ ] F5L: a failed limiter check gives a zero, and nobody asks for a launch height.
- [ ] The words on the score cards, the self-scoring page and the public results are the ones you use at the field.
- [ ] After five rounds in F3L, or six in F5L, the lowest round is dropped.
- [ ] Is anything missing that you need to run a contest in this class?

"Wrong" gets an issue and is fixed before the release. "Not sure" goes to Mike.

## 4. Release-day texts

The texts are in the [1265 plan](1265-public-results.md#release-day-section-public-texts), section "Release-day section: public texts": `README.md`, `PRODUCT.md`, the site's discipline lists and the help pages. They say that F3L and F5L can be scored.

The site is built from the release tag, so the texts must be **in** the tag. Under option B the site stays old until the Deploy run of step 5.8, together with the server. That makes them right on the site at the right moment.

1. **Agent:** merge `origin/master` into `feature/f3l-f5l` in a pull request, if `master` has moved. The texts need #1288, which is only on `master`. Resolve conflicts, run the full test suite.
2. **Agent:** do the release-day section on the branch `docs/f3l-f5l-1267-release-day`, from `feature/f3l-f5l`. This is the **last** pull request into it.
3. **Agent**, in the same pull request: change the status line of `plan/business-requirements/disciplines/f3l.md` and `f5l.md` to say that the class can be scored, if that is still open; and in `docs/releasing.md`, "Floor history", add the version number to the sentence about schema 8.
4. **Mike:** read the texts. The translations have not been read by a native speaker.

`README.md` and `PRODUCT.md` are visible on GitHub as soon as `feature/f3l-f5l` is on `master`, up to 3 days before the server follows. Recommendation: accept that, and merge on the day you publish.

Text for the release intro. Put it in the release body before you publish:

```text
**This version adds F3L and F5L.** It changes how the Windows app and the service talk to each other: the oldest database version that can sync is now schema 8.

- **Windows app from the Microsoft Store:** nothing to do yet. When the new version is ready in the Store, the service is updated the same day. From then on, version 0.2.1 and older show "Update required" until Windows has installed the update. They keep working offline, and nothing is lost.
- **Windows zip:** you can install it now, but it can only sync after the service is updated. Wait for the announcement if you sync or publish.
- **Web apps:** nothing to do.
```

## 5. The release

The version is `v0.3.0` below (new features, so a new MINOR). Do the steps in order.

| #    | Who   | What                                                                                                                                                                                                                                        | Proof                                                                                                                                          |
| ---- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| 5.1  | Mike  | Merge `feature/f3l-f5l` into `master`                                                                                                                                                                                                       | CI on `master` is green                                                                                                                        |
| 5.2  | Mike  | Actions > Release Windows Package > Run workflow on `master`, version `0.0.0-dryrun`, **upload_to_store not ticked**. It uploads nothing. It fills the build cache, which part 1 made invalid, and tries the new step "Read the sync floor" | The run is green, and that step ran                                                                                                            |
| 5.3  | Mike  | Partner Center: no submission is open for the app                                                                                                                                                                                           | Only the published submission is listed                                                                                                        |
| 5.4  | Mike  | Set up the test computer of [section 6](#6-check-the-old-app), before the server changes                                                                                                                                                    | 0.2.1 has synced once                                                                                                                          |
| 5.5  | Mike  | Create the release `v0.3.0` on `master` with the intro of section 4. **Do not tick Pre-release.** Publish                                                                                                                                   | The release is public                                                                                                                          |
| 5.6  | Mike  | Check the hold, within minutes. If Deploy started the API job, go to [If something goes wrong](#7-if-something-goes-wrong)                                                                                                                  | Deploy: summary "Held", other jobs skipped. Upload Store draft: `Publish mode: Manual`. `/api/v1/sync/info` still has `"min_schema_version":6` |
| 5.7  | Mike  | Wait for certification. Microsoft sends an email                                                                                                                                                                                            | Partner Center says that the submission passed and waits for **Publish now**                                                                   |
| 5.8  | Mike  | Actions > Deploy > Run workflow, ref `v0.3.0`, all three targets ticked                                                                                                                                                                     | All jobs green. `/api/v1/sync/info` has `"schema_version":8` and `"min_schema_version":8`                                                      |
| 5.9  | Mike  | At once: Partner Center > the submission > **Publish now**                                                                                                                                                                                  | The status changes to publishing                                                                                                               |
| 5.10 | Mike  | "Check after the deploy" in [Releasing](../../../docs/releasing.md), and section 6                                                                                                                                                          | Notes and screenshots                                                                                                                          |
| 5.11 | Mike  | Read the generated release notes. Check that they name schema 8. Announce                                                                                                                                                                   | The published notes                                                                                                                            |
| 5.12 | Agent | Write a summary into #1267: times of 5.5, 5.8 and 5.9, and the proofs. Mike closes #1267, #1265 and #1258. #1268 stays open while no real file was compared                                                                                 | The comment                                                                                                                                    |

Anyone may read the public address `https://api.rcsoarscore.com/api/v1/sync/info` in a browser. It needs no sign-in and changes nothing.

## 6. Check the old app

This is the second half of the acceptance criterion. Use a computer, a virtual machine or a Windows account where no other Soar Score data matters.

| When             | Do                                                                                        | Expected                                                                                   |
| ---------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| Before 5.5       | Install 0.2.1 (the zip of that release). Sign in, create a small F5J contest, let it sync | The contest is synced                                                                      |
| Between 5.6, 5.8 | Start it again                                                                            | It still syncs. This proves that the hold works                                            |
| After 5.8        | Start it again                                                                            | The page "Update required" with a Store link. Screenshot                                   |
| After 5.8        | Continue offline, open the contest and enter a score                                      | It works, and the score is still there after a restart. No sync, no publishing. Screenshot |
| After 5.9        | Start 0.3.0 with the same data                                                            | The contest and the offline score are there, and they sync                                 |
| After 5.9        | Create an F3L contest and an F5L contest, enter one flight each, let them sync            | Both sync, and are there in the web app                                                    |

## 7. If something goes wrong

| Problem                                                | What to do                                                                                                                                                                                                                                                    |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Deploy failed at "Hold a breaking release"             | The live service did not answer. Nothing was deployed. Re-run the job when it does                                                                                                                                                                            |
| Deploy was **not** held (5.6)                          | Cancel the run at once if the API job has not finished. If it has, the server is new: continue as in option A, announce it, and choose **Publish now** as soon as the build is certified                                                                      |
| Upload Store draft failed before "commit"              | Nothing was submitted. Read the log, then re-run the failed job. It asks again whether to hold                                                                                                                                                                |
| Upload Store draft says that the publish mode is wrong | Nothing was submitted. Delete the open draft in Partner Center, and submit the package of the run by hand with "Don't publish this submission until I select Publish now"                                                                                     |
| The job failed **after** the commit                    | Look at the submission in Partner Center first. It may be in certification already. Do not re-run before you know                                                                                                                                             |
| Certification failed                                   | Installed apps are not affected. Fix it, publish `v0.3.1`. It is held in the same way                                                                                                                                                                         |
| The server is broken after 5.8                         | If **Publish now** was not chosen yet: "Rollback" in [Releasing](../../../docs/releasing.md), with the database, because the schema changed. The Store build stays held. After 5.9, prefer a fix (`v0.3.1`): apps that updated cannot sync with an old server |

## Variant for option A

Skip part 1. Under A, the workflows stay as they are.

1. Announce the gap at least a week before, with the date, and again on the day: "From … the Windows app cannot sync, publish or sign in until the Microsoft Store has the new version, up to 3 days. It keeps working offline."
2. Before publishing, check in Partner Center that the last submission was set to publish as soon as it is certified. If not, the wait gets longer.
3. Steps 5.1 to 5.5 stay the same, without the sentence about the step of part 1. Step 5.6 is now: all Deploy jobs are green. Steps 5.8 and 5.9 fall away.
4. In section 6, the second row falls away.
5. Correct `docs/releasing.md`: name the release that accepted the gap in "Floor history".

## Acceptance criteria

| Criterion                                                        | Where                              |
| ---------------------------------------------------------------- | ---------------------------------- |
| The release follows the chosen order                             | Times of 5.7, 5.8 and 5.9 in #1267 |
| A schema 7 app shows "Update required" and keeps working offline | Section 6, with two screenshots    |
| The review and comparison results are recorded in the issue      | 1.3, 1.4 and 1.5                   |
| The new floor is named in the release notes                      | The intro of section 4, and 5.11   |
| The workflows or the release steps match the decision            | Part 1                             |

## Difficulty and model

- **Part 1: low. Haiku, low reasoning.** A script makes the changes, and the checks have fixed output. The risk is not in the typing: a mistake shows only on release day. **Reviewer: Opus, high reasoning**, with the two workflow files open.
- **1.3 (FAI volumes): Opus, high reasoning.** It compares legal text.
- **4 (texts and the merge of `master`): Sonnet, low reasoning.** A conflict in code is for Opus.
- **Everything in section 5 except 5.12: Mike.**

### What was tried before this plan was written

- The edits of part 1 were applied with this plan's script to a copy of the repository at `1e2f7cd5`, after the changes of #1259 and #1260. Both files are valid YAML.
- The script and the steps "Hold a breaking release" and "Read the sync floor" were run in Bash against a local server: floor 6 not held, 7 and 8 held, a server with floor 8 not held, a missing server stops the run. The PowerShell of the Store job was parsed, and the line that sets the publish mode was run on sample data.
- **Not tried:** any workflow run, the Store tools, Partner Center and the live service. That includes three assumptions: `msstore submission update` keeps `targetPublishMode` (the job checks it before it submits); `msstore submission poll` returns normally for a held submission; and **Publish now** works for a submission that was made by the job. Microsoft documents the values `Immediate` and `Manual`, the state `PendingPublication` and the button, but warns against editing such a submission in Partner Center.
