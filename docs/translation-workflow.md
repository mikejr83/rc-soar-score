# Machine Translation Workflow

How maintainers translate the contest app with a local model and check the result. Volunteer translators should start with [Translating Soar Score](translating.md) instead.

Commands are for PowerShell and run from the repository root unless a step says otherwise.

## The pieces

| Piece                   | Where                                                           | What it does                                                                        |
| ----------------------- | --------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| English source sections | `apps/soar_score_contest/lib/l10n/arb/arb_en_<section>_<n>.arb` | Every message, split by section (max 250 keys per file)                             |
| Translation cache       | `apps/soar_score_contest/lib/l10n_cache/`                       | Per-language translation plus provenance; the change-detection baseline (committed) |
| Merged ARB              | `apps/soar_score_contest/lib/l10n/intl_<lng>.arb`               | Reassembled per language; `intl_en.arb` is the `gen-l10n` template                  |
| Translator              | `dart run smart_arb_translator` (config in `pubspec.yaml`)      | Translates only new or changed keys with the local model, reassembles `intl_*.arb`  |

## What you need

- Flutter and Dart, as in [Environment Setup](environment-setup.md).
- Ollama running locally with the model `qwen3.8-27b-ista-translate:latest` (or another in `local_llm_model` in `pubspec.yaml`).
- `smart_arb_translator`, available through `dart run` (a dev dependency; run `dart pub get` once).

No paid translation service is involved. All configuration lives in the `smart_arb_translator` section of `apps/soar_score_contest/pubspec.yaml`; `dart run smart_arb_translator` uses it as-is (CLI flags override it).

## How a run works

`dart run smart_arb_translator` (run from `apps/soar_score_contest`):

1. Reads the English sections in `lib/l10n/arb/`.
2. For each language in `language_codes`, reuses `lib/l10n_cache/<lng>/` for unchanged keys (the cache stores a source + context fingerprint per key) and sends only new or changed keys to the local model.
3. Rewrites the merged `lib/l10n/intl_<lng>.arb` for every language.

Because the cache is committed, a fresh checkout reproduces the same translations and only new or changed text is sent to the model. The merged `intl_en.arb` is then the template `flutter gen-l10n` reads (`l10n.yaml`).

## When English strings change

1. **Edit the source.** Add or change the message in the matching `lib/l10n/arb/arb_en_<section>_<n>.arb` with a `description`. If a section would pass 250 keys, start a new `arb_en_<section>_<n+1>.arb`.
2. **Translate + reassemble.** `dart run smart_arb_translator`. Changed English is detected automatically via the fingerprint, so only the affected keys re-translate; the rest come from the cache.
3. **Generate Dart.** `flutter gen-l10n`.
4. **Check.** `dart run tool/check_l10n.dart` (see [Checking translations](#checking-translations)). Fix any error before committing.
5. **Commit** `lib/l10n/arb/`, `lib/l10n_cache/`, `lib/l10n/intl_*.arb`, and the generated `app_localizations_*.dart`.

To set or pin a specific translation (so the model never overwrites a hand wording, or to keep a term consistent), add an override to the key's metadata in the English source:

```json
"@greeting": {
  "description": "...",
  "@x-translations": { "es": "¡Hola!", "fr": "Salut!" }
}
```

Useful extras: `--dry-run` previews what would change without writing; `--validate_only` checks ARB syntax and locale metadata offline; `--clean-corrupted-cache` removes only known-bad cached entries (run `--dry-run` first, then a normal run refills them).

## Checking translations

The translator can produce text that looks fine in a diff and breaks at run time, for example a placeholder dropped from a message such as `{count} {rounds}` leaves a literal `SMART_ARB_PH_1__` on screen. These checks catch that.

| Check                                                                         | Where it runs                                | Fails on                                                                                                                                       |
| ----------------------------------------------------------------------------- | -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| `dart run tool/check_l10n.dart [--warnings]` (from `apps/soar_score_contest`) | By hand after a translator run               | Any error below; `--warnings` also lists messages identical to English                                                                         |
| `test/l10n/translations_test.dart`                                            | `melos test`, `scripts/verify.ps1`, CI       | The same errors, plus `SupportedLocales.ids` or `AppLocalizations.supportedLocales` naming different languages than the `intl_<lng>.arb` files |
| `flutter gen-l10n` then `git diff --exit-code -- lib/l10n`                    | CI (`quick-checks`) and `scripts/verify.ps1` | Generated Dart that is stale against the ARBs                                                                                                  |

What the project check verifies:

- The English section files have at most 250 messages each, no message in two sections, and a `description` on every message, and together they equal `intl_en.arb`.
- `lib/l10n_cache/arb/` matches `lib/l10n/arb/`, and each `lib/l10n_cache/<lng>/app_<lng>.arb` holds the same text as `intl_<lng>.arb`.
- Every `intl_<lng>.arb` has every message, a correct `@@locale`, no empty text, no leaked marker, the same placeholders as English, balanced braces and the same plural and select choices (a plural may add the categories its language needs).
- Every `@x-translations` pin is what the language holds.

Fixing an error: rerun the translator for the key, reword the English so no placeholder stands alone as a grammar helper (`{count} {rounds}`), or pin the wording with `@x-translations`. A warning (identical to English) is fine for names, units and abbreviations.

The checks need no local model, so CI does not need Ollama.

## Releasing a language

Adding a language means adding its code to `language_codes` in `pubspec.yaml` and to `SupportedLocales.ids` in `soar_score_core`, running the translator and `flutter gen-l10n`, and, for date layouts, calling `initializeDateFormatting` at start-up. [ADR 0004](adr/0004-localization-approach.md) offers a language only once it is complete enough to ship. Before merging a translation to `master`:

- [ ] `dart run tool/check_l10n.dart` reports no errors. It fails on a leaked `SMART_ARB_PH_n__` marker (the translator's internal stand-in for a placeholder, `n` being the zero-based position in the message's `placeholders` metadata), a changed placeholder, a broken plural or select, or a missing message.
- [ ] `flutter gen-l10n` succeeds and changes nothing.
- [ ] The app has been run in that language and long labels fit.

Machine translation ships without a native-speaker review. Volunteers report and pin fixes as described in [Translating Soar Score](translating.md), and a speaker's review is welcome but not required.

## Known limitations

- The merged output is effectively `intl_` (the files and `l10n.yaml`'s `intl_en.arb` template); the `output_file_name: app` value in `pubspec.yaml` is a known quirk of the tool and is ignored.
- The old `tool/l10n.dart` template/validate script and `lib/l10n/app_en.arb` are retired. `tool/check_l10n.dart` replaces the validation; the translator's own `--validate_only` checks only ARB syntax and locale metadata.
