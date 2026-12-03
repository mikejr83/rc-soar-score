# Translating Soar Score

The contest app is machine translated, and volunteers fix what the machine got wrong. You don't need a review step or a toolchain to help: tell us what is wrong and what it should say.

The shipped languages are English (`en-US`), German (`de`), Spanish (`es`), French (`fr`) and Italian (`it`). More of the target list in [ADR 0004](adr/0004-localization-approach.md) will follow.

## Reporting a fix

Open an issue labelled `area:l10n` (or a pull request) with:

- the language,
- the message, either its key (for example `matrixDrawConfirmRounds`) or the English text and where it appears in the app, and
- the wording you'd use instead.

Keep placeholders such as `{count}` or `{name}` exactly as they are, and keep plural and select choices (`{n, plural, one{...} other{...}}`) intact. Move them around the sentence as your language needs.

## Making the fix yourself

Pin the wording in the English source so the machine never overwrites it. Find the key in `apps/soar_score_contest/lib/l10n/arb/arb_en_<section>_<n>.arb` and add your text to its metadata:

```json
"@greeting": {
  "description": "...",
  "@x-translations": { "es": "¡Hola!" }
}
```

A maintainer then runs the translator, which applies the pin to `intl_<lng>.arb`. If you can't run the toolchain, an issue is enough.

## How it works

The English source is split into section files under `apps/soar_score_contest/lib/l10n/arb/`, and each language is assembled into `lib/l10n/intl_<lng>.arb` and compiled by `flutter gen-l10n`. Maintainers translate with a local model and run automated checks on the result; see [Machine Translation Workflow](translation-workflow.md).
