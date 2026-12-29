import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

/// Contest options the platform defines; a profile can only suggest their
/// defaults, so they are not discipline config fields.
const _coreOptions = {'group_score_mode', 'rounding_mode', 'decimal_places'};

/// Core options a profile can suggest that the engine never reads: the
/// contest passes them to the totals.
const _contestOnlyOptions = {'drop_after_rounds', 'tiebreaker_enabled'};

/// The data rows in `SystemDisciplineProfiles` against the scoring engine
/// profiles in `ScoringProfileRegistry`.
void main() {
  final registry = ScoringProfileRegistry([
    F5jProfile(),
    F3jProfile(),
    AlesProfile(),
    ThermalProfile(),
    F3lProfile(),
    F5lProfile(),
    F3kProfile(),
  ]);

  for (final shipped in SystemDisciplineProfiles.all) {
    final data = shipped.profile;
    group(data.name, () {
      late ScoringProfile engine;
      setUp(() => engine = registry.resolve(data.type, data.version));

      test('resolves in the registry by type and version', () {
        expect(engine.discipline, data.type);
        expect(engine.rulesVersion, data.version);
      });

      test('the score fields are the fields the engine accepts', () {
        final accepted = engine.fields
            .where((f) => f.acceptedInSubmission)
            .map((f) => f.id)
            .toSet();

        expect(
          accepted.difference(
            shipped.scoreFields.map((f) => f.fieldKey).toSet(),
          ),
          isEmpty,
        );
        // A derived field is stored as a row too, but is never submitted.
        expect(
          shipped.scoreFields
              .where((f) => f.fieldKind != ScoreFieldKind.derived)
              .map((f) => f.fieldKey)
              .toSet()
              .difference(accepted),
          isEmpty,
        );
      });

      test('each score field has the type the engine expects', () {
        for (final field in shipped.scoreFields) {
          expect(
            engine.field(field.fieldKey)?.type,
            field.fieldType,
            reason: field.fieldKey,
          );
        }
      });

      test('the profile default options are the engine defaults', () {
        for (final MapEntry(:key, :value)
            in (data.defaultOptions ?? const <String, Object?>{}).entries) {
          if (_contestOnlyOptions.contains(key)) continue;
          expect(engine.defaultOptions[key], value, reason: key);
        }
      });

      test('the config fields are the discipline options of the engine', () {
        expect(
          shipped.configFields
              .map((f) => f.fieldKey)
              .where(engine.defaultOptions.containsKey)
              .toSet(),
          engine.defaultOptions.keys.toSet().difference(_coreOptions),
        );
      });

      test('the config field defaults are the engine defaults', () {
        for (final field in shipped.configFields) {
          if (field.defaultValue == null) continue;
          expect(
            engine.defaultOptions[field.fieldKey],
            field.defaultValue,
            reason: field.fieldKey,
          );
        }
      });
    });
  }
}
