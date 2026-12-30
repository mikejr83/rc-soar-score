import 'package:soar_score_core/soar_score_core.dart';

/// A discipline card in step 2 of the New Contest wizard.
///
/// The text summarizes `plan/business-requirements/disciplines/`. Only the
/// disciplines the system ships a profile for can be selected; the others are
/// listed as not supported yet.
enum WizardDiscipline {
  ales(
    name: 'ALES',
    task:
        'Altitude-limited electric soaring. Fly a set target time, then land '
        'on the spot.',
    time: 'Target time with overflight allowance',
    landing: '10m landing circle: 50 to 0 pts in steps of 5 per each meter',
    rules: [
      'Flying past the target loses 1 pt per second over',
      'Motor restart or over-flight of more than 1 min scores 0',
      'Out of bounds: >75 m from the landing marker',
    ],
  ),
  f3j(
    name: 'F3J',
    task: 'Thermal duration. Fly as long as possible within the working time.',
    time: '10:00 Working time · 1 decimal place',
    landing: 'FAI F3J landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Late landing: no landing bonus and a 30 pt penalty',
      'Time can’t exceed the working time',
      'Out of bounds: >75 m from the landing marker',
    ],
  ),
  f5j(
    name: 'F5J',
    task:
        'Electric-launch thermal duration within a working time, with a '
        'launch height penalty.',
    time: '10:00 Working time · 1 pt per second',
    landing: '10m landing circle: 50 to 0 pts in steps of 5 per each meter',
    rules: [
      'Height penalty 0.5 pt/m, 3 pt/m above 200m launch height',
      'Motor restart: Allowed, Non-droppable 0, or Not allowed',
      'Late landing forfeits the landing bonus',
    ],
  ),
  thermalDuration(
    name: 'Thermal Duration',
    task: 'Traditional thermal duration.Fly a set target time, then land on the spot.',
    time: 'Target time with overflight allowance',
    landing: '100 inch landing tape: 1 pt per inch, 100 to 0',
    rules: [
      'Flying past the target loses 1 pt per second over',
      'Over-flight of more than 1 min scores 0',
      'Out of bounds: >75 m from the landing marker',
    ],
  ),
  f3l(
    name: 'F3L',
    task:
        '2 m wooden (RES) gliders with a hi-start launch. Fly a set maximum '
        'time within the working time, then land on the spot.',
    time: '6:00 Maximum flight time · 9:00 Working time',
    landing: 'RES landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Flying past the maximum flight time loses 2 pts per second over',
      'Late landing forfeits the landing bonus; over 30 s late scores 0',
      'Out of bounds: outside the landing zone set by the contest director',
    ],
  ),
  f5l(
    name: 'F5L',
    task:
        '2 m wooden (RES) gliders with a limited electric launch. Fly a set '
        'maximum time within the working time, then land on the spot.',
    time: '6:30 Maximum flight time · 9:00 Working time',
    landing: 'RES landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Flying past the maximum flight time loses 2 pts per second over',
      'Late landing forfeits the landing bonus; over 30 s late scores 0',
      'Invalid launch limiter settings score 0; no launch height penalty',
    ],
  ),
  f3b(name: 'F3B', task: 'Multi-task: duration, distance and speed'),
  f3k(name: 'F3K');

  const WizardDiscipline({
    required this.name,
    this.task,
    this.time,
    this.landing,
    this.rules = const [],
  });

  final String name;

  /// The task type; `null` when the card's text is translated (see
  /// `wizard_discipline_text.dart`).
  final String? task;

  /// The default target or working time; `null` when not supported or
  /// translated.
  final String? time;

  /// The landing-bonus summary; `null` when not supported or when the
  /// discipline has no landing bonus.
  final String? landing;

  final List<String> rules;

  static const String unsupportedLabel = 'Not supported yet';

  /// Whether the system ships a profile for this discipline.
  bool get supported => profileId != null;

  /// Whether each round is flown for a task the director chooses.
  bool get usesTasks => this == f3k;

  /// Whether pilots can be given launch lanes. F3K is flown without them.
  bool get usesLanes => this != f3k;

  /// The system discipline profile behind this card.
  Id? get profileId => switch (this) {
    ales => SystemDisciplineProfiles.alesId,
    f3j => SystemDisciplineProfiles.f3jId,
    f5j => SystemDisciplineProfiles.f5jId,
    thermalDuration => SystemDisciplineProfiles.thermalId,
    f3l => SystemDisciplineProfiles.f3lId,
    f5l => SystemDisciplineProfiles.f5lId,
    f3k => SystemDisciplineProfiles.f3kId,
    f3b => null,
  };

  /// The card for the system profile [id], if it is one of the supported
  /// disciplines.
  static WizardDiscipline? forProfile(Id id) {
    for (final discipline in values) {
      if (discipline.profileId == id) {
        return discipline;
      }
    }
    return null;
  }
}
