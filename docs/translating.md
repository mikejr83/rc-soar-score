# Translating Soar Score

> **Work in progress.** The contest app's translations are moving to a new sectioned-ARB process driven by `smart_arb_translator`. The volunteer flow is being rewritten to match it and is not ready to follow yet.

The shipped languages are English (`en-US`), German (`de`), Spanish (`es`), French (`fr`), and Italian (`it`); more of the target list in [ADR 0004](adr/0004-localization-approach.md) will follow as translations complete.

The English source is split into section files under `apps/soar_score_contest/lib/l10n/arb/`, and each language is assembled into `lib/l10n/intl_<lng>.arb` and compiled by `flutter gen-l10n`. Maintainers translate with a local model (see [Machine Translation Workflow](translation-workflow.md)).

To volunteer, open an issue labelled `area:l10n` naming the language you'd like to help with; a maintainer will follow you through the new flow once this guide is updated.
