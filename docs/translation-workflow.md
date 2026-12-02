# Machine Translation Workflow

How maintainers translate the contest app with a local model and check the result. Volunteer translators should start with [Translating Soar Score](translating.md) instead.

Commands are for PowerShell and run from the repository root unless a step says otherwise.

## The pieces

| Piece               | Where                                         | What it does                                                         |
| ------------------- | --------------------------------------------- | -------------------------------------------------------------------- |
| English source      | `apps/soar_score_contest/lib/l10n/app_en.arb` | Every message of the contest app, with descriptions and placeholders |
| Spanish translation | `.../lib/l10n/app_es.arb`                     | The translation, with `app_es.arb.provenance.json` beside it         |
| Translation runner  | `apps/soar_score_contest/translate-arb.ps1`   | Translates one key at a time with a local Ollama model               |
| ARB checker         | `apps/soar_score_contest/tool/l10n.dart`      | The structural check of a translated ARB                             |

## What you need

- Flutter and Dart, as in [Environment Setup](environment-setup.md).
- Ollama running locally, the model `qwen3.8-27b-ista-translate:latest` (or another passed with `-Model`), and `smart_arb_translator` on `PATH`.

No paid translation service is involved.

## When English strings change

### 1. Find what needs translating

New messages show up as `is missing` warnings from the ARB checker (see step 4).

Messages whose English text **changed** are not detected by any tool: the old translation stays and looks complete. Compare the English file against the commit where the translation was last brought up to date:

```powershell
git diff <last-translation-commit> -- apps/soar_score_contest/lib/l10n/app_en.arb
```

Update those messages, and delete from the translation any key that no longer exists in English (the checker reports it as `is not a message of the app`).

### 2. Run the local translator

The runner reads `lib/l10n/app_en.arb` and writes to `generated_translations/key_output/`, which is git-ignored. Seed that folder with the committed translation first, or it starts from nothing. This overwrites whatever an earlier run left there, so copy back or save that work before you do it, and never while a run is active.

```powershell
New-Item -ItemType Directory -Force apps/soar_score_contest/generated_translations/key_output
```

```powershell
Copy-Item apps/soar_score_contest/lib/l10n/app_es.arb, apps/soar_score_contest/lib/l10n/app_es.arb.provenance.json apps/soar_score_contest/generated_translations/key_output/
```

Without switches it is a test run of 10 new keys:

```powershell
apps/soar_score_contest/translate-arb.ps1
```

```powershell
apps/soar_score_contest/translate-arb.ps1 -FullRun
```

Other parameters: `-MaxNewTranslations`, `-MaxAttempts`, `-RetryDelaySeconds`, `-Model`, `-OllamaUrl`. Errors go to `generated_translations/logs/translation-errors.log`. A key that fails every attempt is skipped.

How the runner decides what is done: a key counts as translated only when it is in the output file **and** has a provenance record. Consequences:

- Hand-written translations have no provenance record, so the runner sends those keys to the translator again, which may replace your wording. Check them in the diff before copying back.
- A changed English message that already has a translation and a record is treated as done. Edit it by hand, or remove both its entry and its record from the output folder so it is pending again.

### 3. Copy the result back

```powershell
Copy-Item apps/soar_score_contest/generated_translations/key_output/app_es.arb, apps/soar_score_contest/generated_translations/key_output/app_es.arb.provenance.json apps/soar_score_contest/lib/l10n/
```

Review `git diff` before committing.

### 4. Regenerate and check

```powershell
cd apps/soar_score_contest; flutter gen-l10n; dart run tool/l10n.dart validate lib/l10n/app_es.arb; cd ../..
```

Fix every `error` before committing. Errors include a changed placeholder, broken braces, a lost plural or select option, and a leaked `SMART_ARB_PH_n__` marker. That marker is the translator's internal stand-in for a placeholder; `n` is the zero-based position in the message's `placeholders` metadata. Warnings are reminders of what is untranslated or identical to English.

## Releasing a language

Adding `app_es.arb` to `lib/l10n/` makes Spanish one of the app's supported locales, so a device set to Spanish can show it. [ADR 0004](adr/0004-localization-approach.md) offers a language only once it is complete enough to ship. Before merging a translation to `master`:

- [ ] The ARB checker reports no errors.
- [ ] A speaker of the language has reviewed the wording.
- [ ] The app has been run in that language and long labels fit.
- [ ] The maintainer steps in [Translating Soar Score](translating.md#for-maintainers) are done, including `SupportedLocales.ids` and date formatting.

## Tests

```powershell
cd apps/soar_score_contest; flutter test test/tool/l10n_check_test.dart; cd ../..
```

## Known limitations

As of 2026-12-02:

- Spanish repairs and additions made without the local model have not had a native speaker's review.
- `configCloseAndDiscard`, `participantEditorWere` and `scorePenaltyFlightHelp2` are still English.
- Some messages are assembled from English words that Dart code passes into placeholders (for example `{verb}` or `{word}`). No translation can fix these; they need to become ICU `plural` or `select` messages.
- Changed English text is not detected automatically.
- The provenance file is not checked against the English text.
