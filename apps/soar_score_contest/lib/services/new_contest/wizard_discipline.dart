import 'package:soar_score_core/soar_score_core.dart';

import 'wizard_discipline_info.dart';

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
    position: 6,
    additionalInfo: [
      DisciplineAdditionalInfo(
        header: 'Scoring',
        items: [
          'Group score is Time, so flight time is normalized to 1000 and the '
              'landing bonus is added afterwards.',
          'Flying over the target loses points per second; the target time is '
              'still the base the points are taken from.',
          'The system landing table selects the points awarded directly, from '
              '50 down to 0 in steps of 5.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Zero scores',
        items: [
          'An out-of-bounds landing is more than 75 m from the landing marker.',
          'A motor restart scores 0.',
          'Over-flying the target by more than one minute scores 0.',
          'Only one of the three may be selected; the choice says how the zero '
              'happened for reporting.',
        ],
      ),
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
    position: 5,
    additionalInfo: [
      DisciplineAdditionalInfo(
        header: 'Scoring',
        items: [
          'Group score is Normalized and the total score is truncated to 1 '
              'decimal place.',
          'A late landing keeps the flight time but takes away the landing '
              'bonus and adds a 30 point penalty to the round.',
          'The system landing table selects the points awarded directly; the '
              'official table by distance from the landing spot is also '
              'shipped.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Zero scores',
        items: [
          'An out-of-bounds landing is more than 75 m from the landing marker '
              'and scores 0.',
          'A recorded time may never reach the working time.',
        ],
      ),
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
    position: 0,
    additionalInfo: [
      DisciplineAdditionalInfo(
        header: 'Launching',
        items: [
          'Prior to launch all AMRTs must be initialised on the designated launch/landing spots, at ground '
              'level and the initialisation observed by the Timekeeper.',
          'The general direction of the launch must be set by the Contest Director.  All launches must be made '
              'in this general direction even in zero or variable light wind conditions. A penalty of 100 points will be '
              'applied for any breach of this rule.',
          'The motor must not be run before the start signal is given. A penalty of 100 points will be applied '
              'for any breach of this rule.',
          'Model must be launched inside the access corridor not more than two (2) meters from starting '
              'position mark (number) at general direction of the launch line of the access corridor. An attempt is '
              'annulled and recorded as zero, if the model aircraft is not launched within the above specified '
              'distance.',
          'The launches must be straight ahead for at least three (3) seconds, with the motor running. Model '
              'must be launched as soon as the motor starts running. Any other type of launch is not allowed. A '
              'penalty of 100 points will be applied for any breach of this rule.',
          'An attempt is annulled and recorded as zero, if the model aircraft is launched before the start of a '
              'Group\'s Working Time.',
          'Timekeepers must be in a position behind the pilot to observe the launch but must not impede the '
              'pilot or his helper.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Landing',
        items: [
          'Before the contest commences, Organisers must allocate a launch/landing spot to each '
              'competitor for each round. It is the competitor\'s responsibility to ensure that he always uses the '
              'correct spot for landing.',
          'The direction of the final approach to landing can be set by the Contest Director.  All final '
              'approaches must be made in this direction even in zero or variable light wind conditions. A penalty '
              'of 100 points will be applied for any breach of this rule. Taking into account the actual distance between the landing points, the distance to the safety '
              'corridor and the prevailing wind conditions, the contest director may leave the choice of the '
              'landing direction to the Pilots.',
          'Timekeepers must be in a position behind the pilot to observe the landing but must not impede the '
              'pilot or his helper.',
          'Timekeepers, helpers and competitors must not hinder other competitors or their helpers on '
              'adjacent spots.',
          'After landing, competitors may retrieve their model aircraft before the end of their Working Time '
              'providing, they do not impede other competitors or model aircraft in their Group.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Scoring',
        items: [
          'The attempt must be timed from the moment of motor ON.',
          'The flight time in seconds, must be truncated to the nearest second.',
          'One point will be awarded for each full second of flight within the Working Time, up to a '
              'maximum of 600 points (ie 10 minutes maximum) for the preliminary rounds or 900 points (ie 15 '
              'minutes maximum) for the Fly-off rounds. ',
          'The recorded Start Height in metres shall be truncated to the nearest metre.',
          'Where the score is negative (below zero), a zero score will be recorded.  Note that any penalty '
              'points applied in the round will remain effective.',
          'A zero score will be recorded for overflying the end of the Group\'s Working Time by more than '
              'one (1) minute.',
        ],
      ),
    ],
  ),
  thermalDuration(
    name: 'Thermal Duration',
    task: 'Traditional thermal duration. Fly a set target time, perform a precision landing for a bonus.',
    time: 'Target time with overflight allowance',
    landing: '100 inch landing tape: 1 pt per inch, 100 to 0',
    rules: [
      'Flying past the target loses 1 pt per second over',
      'Over-flight of more than 1 min scores 0',
      'Out of bounds: >75 m from the landing marker',
    ],
    position: 7,
    additionalInfo: [
      DisciplineAdditionalInfo(
        header: 'Scoring',
        items: [
          'The group score is rounded to whole points.',
          'Flying over the target loses points per second, over the same base '
              'as ALES.',
          'The landing table models a 100 inch tape: one point per inch from '
              'the marker, down to 0 past 100 inches.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Zero scores',
        items: [
          'An out-of-bounds landing is more than 75 m from the landing marker.',
          'Over-flying the target by more than one minute scores 0.',
          'Only one of the two may be selected.',
        ],
      ),
    ],
  ),
  f3l(
    name: 'F3L',
    task:
        '2m rudder-elevator-spoiler (RES) gliders with a hi-start launch. Fly a set '
        'time within the working time and precision landing for bonus.',
    time: '6:00 target flight time · 9:00 Working time',
    landing: 'RES landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Each second of flight is 2 pts; flying over the target loses 2 pts per second',
      'Late landing forfeits the landing bonus; over 30 s late scores 0',
      'Out of bounds: outside the landing zone set by the contest director',
    ],
    position: 2,
    additionalInfo: [
      DisciplineAdditionalInfo(
        header: 'The task',
        items: [
          'Two times: the 6:00 maximum flight time to aim for, and the 9:00 '
              'working time the group flies in.',
          'Flying over the maximum flight time loses 2 points per second; the '
              'counted time is taken off the maximum.',
          'Only the last flight within the working time counts.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Scoring',
        items: [
          'Group score is Normalized and the total score is rounded to whole '
              'points.',
          'The landing table equals the official F3J table, by points or by '
              'distance.',
          'Out of bounds means outside the landing zone set by the contest '
              'director, not the fixed 75 m other disciplines use.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Landing bonus',
        items: [
          'A late landing keeps the flight time and takes away the bonus.',
          'A nose stuck in the ground, a part shed on landing, or a touch '
              'during landing takes away the bonus too.',
          'Over 30 seconds late, or out of bounds, scores 0 for the flight.',
        ],
      ),
    ],
  ),
  f5l(
    name: 'F5L',
    task:
        '2m rudder-elevator-spoiler (RES) gliders with a limited electric launch. Fly a set '
        'time within the working time and precision landing for bonus.',
    time: '6:30 target flight time · 9:00 Working time',
    landing: 'RES landing circle: 100 - 30 pts within 15 m',
    rules: [
      'Each second of flight is 2 pts; flying over the target loses 2 pts per second',
      'Late landing forfeits the landing bonus; over 30 s late scores 0',
      'Maximum motor run time of 30s and start height of 90m',
    ],
    position: 4,
    additionalInfo: [
      DisciplineAdditionalInfo(
        header: 'General Rules',
        text:
            'The models feature a maximum two (2) meter span, are primarily of wooden construction and are controlled '
            'by rudder, elevator and spoiler(s). For launching, the electric motor may run 30 sec. Due to the restrictions '
            'on construction and equipment, it will be possible to participate in competitions at low costs and with average '
            'skills. One key aspect of this class is to inspire young modellers and integrate them into the sport. The rules '
            'that follow shall be understood and interpreted with this in mind.',
        items: [
          'The F3L task flown with an electric motor instead of a hi-start.',
          'The maximum flight time is 6:30; the working time stays 9:00.',
          'The logger cuts the motor at 90 m or 30 seconds, whichever comes '
              'first.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Scoring',
        items: [
          'F5L uses the F3L scoring model; everything in the F3L rules applies '
              'except what is listed here.',
          'The height reached does not change the score, so no launch height '
              'is asked for.',
          'Relaunching with the motor is allowed without limit within the '
              'working time; the last flight counts.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Zero scores',
        items: [
          'A launch limiter invalid, where the logger settings differed from '
              'the required ones, scores 0 for the flight.',
          'The F3L out-of-bounds and over-30-seconds-late zeros apply.',
        ],
      ),
      DisciplineAdditionalInfo(
        header: 'Landing',
        items: [
          'Each competitor will be assigned a start/landing spot before each flight. The competitor shall be '
              'responsible for using the correct assigned landing spot.',
          'During the landing process, only the pilot and his assistant are allowed within 10 meters of the '
              'landing spot. Any other helpers and timekeepers shall stay at a distance. ',
          'After landing, competitors may retrieve their model aircraft before the end of their working time, '
              'providing they do not impede other competitors or model aircraft in their group. A model thus '
              'retrieved may be relaunched during the working time. No landing score may be recorded for a '
              'model touched before scoring the landing.',
        ],
      ),
    ],
  ),
  f3b(
    name: 'F3B',
    task: 'Multi-task: duration, distance and speed',
    position: 7,
  ),
  f3k(
    name: 'F3K',
    task: 'Hand launch, a different task each round',
    position: 8,
  );

  const WizardDiscipline({
    required this.name,
    required this.task,
    this.position = 0,
    this.time,
    this.landing,
    this.rules = const [],
    this.additionalInfo = const [],
  });

  final String name;
  final String task;

  final int position;

  /// The default target or working time; `null` when not supported.
  final String? time;

  /// The landing-bonus summary; `null` when not supported.
  final String? landing;

  final List<String> rules;

  /// The detailed notes a contest director can open from the card; empty
  /// when the discipline has none.
  final List<DisciplineAdditionalInfo> additionalInfo;

  static const String unsupportedLabel = 'Not supported yet';

  /// Whether the system ships a profile for this discipline.
  bool get supported => profileId != null;

  /// The system discipline profile behind this card.
  Id? get profileId => switch (this) {
    ales => SystemDisciplineProfiles.alesId,
    f3j => SystemDisciplineProfiles.f3jId,
    f5j => SystemDisciplineProfiles.f5jId,
    thermalDuration => SystemDisciplineProfiles.thermalId,
    f3l => SystemDisciplineProfiles.f3lId,
    f5l => SystemDisciplineProfiles.f5lId,
    f3b || f3k => null,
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
