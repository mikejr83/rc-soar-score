# F3L and F5L: implementation plans

One plan for each ticket of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). A strong model wrote and tried them, so that a small model can carry them out literally. Each plan is complete: the implementer needs the plan and the repository, nothing else.

## The tickets, in order

All branches start from `feature/f3l-f5l` and go back into it. "Size" is the plan's own rating.

| #   | Plan                                                               | Branch                                      | Needs                 | Size                         | Implementer | If it gets stuck                                                           |
| --- | ------------------------------------------------------------------ | ------------------------------------------- | --------------------- | ---------------------------- | ----------- | -------------------------------------------------------------------------- |
| 1   | [#1259 Type and schema 8](1259-f5l-type-and-schema-v8.md)          | `feat/f3l-f5l-1259-f5l-type-and-schema-v8`  | nothing               | Medium                       | Haiku, low  | A failing PostgreSQL test: Opus, high                                      |
| 2   | [#1260 Scoring profiles](1260-scoring-profiles-and-system-data.md) | `feat/f3l-f5l-1260-scoring-profiles`        | #1259                 | Low to medium                | Haiku, low  | Steps 3 and 6: Sonnet, low. A wrong number: Opus, high                     |
| 3   | [#1261 Create contests](1261-create-contests.md)                   | `feat/f3l-f5l-1261-create-contests`         | #1260                 | Low                          | Haiku, low  | Step 3: Sonnet, low                                                        |
| 4   | [#1262 Director entry](1262-director-entry-and-standings.md)       | `feat/f3l-f5l-1262-director-entry`          | #1261                 | Medium in size, no decisions | Haiku, low  | Step 2 (translator): Sonnet, low. A wrong score: Opus, high                |
| 5   | [#1263 Participant API](1263-participant-scoring-api.md)           | `feat/f3l-f5l-1263-participant-scoring-api` | #1262                 | Low                          | Haiku, low  | A wrong number: Opus, high                                                 |
| 6   | [#1264 Self-scoring forms](1264-self-scoring-forms.md)             | `feat/f3l-f5l-1264-self-scoring-forms`      | #1263                 | Low to medium                | Haiku, low  | A widget test: Sonnet, medium                                              |
| 7   | [#1265 Public results](1265-public-results.md), steps 1 to 5       | `feat/f3l-f5l-1265-public-results`          | #1263                 | Low                          | Haiku, low  | Its release-day section belongs to #1267: Sonnet, low                      |
| 8   | [#1266 Demo and journeys](1266-demo-and-e2e.md)                    | `feat/f3l-f5l-1266-demo-and-e2e`            | #1259 to #1265        | Low to edit, medium to run   | Haiku, low  | Step 7 (browser runs): Sonnet, low. A journey that fails twice: Opus, high |
| 9   | [#1267 Release](1267-breaking-release.md)                          | `docs/f3l-f5l-1267-release-day`             | #1259 to #1266, #1268 | Low                          | Sonnet, low | Release-day texts only. The release itself is for Mike                     |
| 10  | [#1268 GliderScore import](1268-gliderscore-import.md)             | `feat/f3l-f5l-1268-gliderscore-import`      | #1260                 | Low                          | Haiku, low  | Step 5 (translator): Sonnet, low. Reviewer: Opus, high                     |

#1268 comes before #1267: the release should contain the import.

### Two tickets have parts only Mike can do

- **#1267:** the release itself. Mike chose to accept the gap and announce it (option A), so the workflows do not change. An agent never publishes, deploys or changes anything in Partner Center.
- **#1268:** the pull request does not close the ticket. A real scored F3L or F5L GliderScore file is needed for that, and only Mike can get one.

Mike also does the Windows run of #1266 and agrees to its new standalone journey file.

## Once, before the first ticket

Commit this folder to `feature/f3l-f5l`. Every plan starts with a check that `git status` is empty, and every new branch needs its plan file.

## For each ticket

1. **Sync.** Update `feature/f3l-f5l` from `origin`, and merge `master` into it if `master` moved.
2. **Check that the plan still fits.** Run its "Before you start" checks. Review fixes of an earlier ticket can change a text that a later plan looks for. If a check differs, or the plan's script says `NOTHING WAS CHANGED` or reports a problem, a strong model (Opus, high) corrects the plan file first. The implementer never repairs a plan.
3. **Mike chooses** the model and the reasoning level, and says start.
4. **Implement** in a new session with an empty context: "Carry out `plan/implementation/f3l-f5l/<file>` literally. Stop and report where it says so."
5. **Check.** The last checks of the plan pass, and the list of changed files is exactly the one in the plan.
6. **Commit and open the pull request** into `feature/f3l-f5l`, with the texts from the plan.
7. **Review** in a separate session, with the ticket, the plan and the diff. Fix and review again until nothing is found. A finding that also concerns a later plan is corrected in that plan, in the same pull request.
8. **Merge**, then start the next ticket at 1.

## Good to know

- All plans use a script in `.dart_tool/`, which step 1 of each plan creates. Overwrite the one of the ticket before: they are not all the same.
- On Windows, Git prints "LF will be replaced by CRLF". That is harmless. The scripts handle both.
- `test/sync/sync_payload_contract_test.dart` in `packages/soar_score_core` fails in a Windows checkout when Git has given its `.txt` file Windows line endings: every line of the message has `\r`. CI is not affected. #1259, #1260 and #1263 write the file again.
- Use `dart run melos` if `melos` is not on the PATH.
