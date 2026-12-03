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
4. **Commit** `lib/l10n/arb/`, `lib/l10n_cache/`, `lib/l10n/intl_*.arb`, and the generated `app_localizations_*.dart`.

To set or pin a specific translation (so the model never overwrites a hand wording, or to keep a term consistent), add an override to the key's metadata in the English source:

```json
"@greeting": {
  "description": "...",
  "@x-translations": { "es": "¡Hola!", "fr": "Salut!" }
}
```

Useful extras: `--dry-run` previews what would change without writing; `--validate_only` checks ARB syntax and locale metadata offline; `--clean-corrupted-cache` removes only known-bad cached entries (run `--dry-run` first, then a normal run refills them).

## Releasing a language

Adding a language means adding its code to `language_codes` in `pubspec.yaml` and to `SupportedLocales.ids` in `soar_score_core`, running the translator and `flutter gen-l10n`, and, for date layouts, calling `initializeDateFormatting` at start-up. [ADR 0004](adr/0004-localization-approach.md) offers a language only once it is complete enough to ship. Before merging a translation to `master`:

- [ ] A speaker of the language has reviewed the wording.
- [ ] The app has been run in that language and long labels fit.
- [ ] `flutter gen-l10n` succeeds and `intl_<lng>.arb` matches `intl_en.arb` key-for-key, with no leaked `SMART_ARB_PH_n__` markers (the translator's internal stand-in for a placeholder, `n` being the zero-based position in the message's `placeholders` metadata).

## Known limitations

- The merged output is effectively `intl_` (the files and `l10n.yaml`'s `intl_en.arb` template); the `output_file_name: app` value in `pubspec.yaml` is a known quirk of the tool and is ignored.
- The old `tool/l10n.dart` template/validate script and `lib/l10n/app_en.arb` are retired; use `--validate_only` and `flutter gen-l10n` instead.
