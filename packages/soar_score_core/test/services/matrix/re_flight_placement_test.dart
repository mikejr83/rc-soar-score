import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  final contest = Id.create();
  final round = Round(
    id: Id.create(),
    contestId: contest,
    matrixRevisionId: Id.create(),
    ordinal: 1,
    groupCount: 3,
  );

  ReFlight reFlight({
    required int source,
    required int flown,
    ReFlightType type = ReFlightType.reflyEntireGroup,
    ReFlight? after,
    ReFlightStatus status = ReFlightStatus.proposed,
  }) => ReFlight(
    id: Id.create(),
    contestId: contest,
    creditedRoundId: round.id,
    sourceRoundId: round.id,
    sourceGroup: source,
    type: type,
    previousReflightId: after?.id,
    status: status,
    reason: 'Interference',
    scheduledRoundId: round.id,
    flownGroup: flown,
    configRevisionId: Id.create(),
    createdBy: Id.create(),
    createdAt: DateTime.utc(2026, 12, 3),
    cancelledBy: status == ReFlightStatus.cancelled ? Id.create() : null,
    cancelledAt: status == ReFlightStatus.cancelled
        ? DateTime.utc(2026, 12, 3)
        : null,
    cancelReason: status == ReFlightStatus.cancelled ? 'Withdrawn' : null,
  );

  List<int> order(List<ReFlight> all) =>
      ReFlightPlacement.groupOrder(round, all.reversed);

  test('a re-flown group follows its source and earlier re-flights', () {
    final first = reFlight(source: 1, flown: 4);
    final second = reFlight(source: 1, flown: 5);

    expect(order([first, second]), [1, 4, 5, 2, 3]);
  });

  test('a drawn group is last, even when another group is re-flown later', () {
    final drawn = reFlight(source: 1, flown: 4, type: ReFlightType.randomDraw);
    final refly = reFlight(source: 3, flown: 5);

    expect(order([drawn, refly]), [1, 2, 3, 5, 4]);
  });

  test('a re-flight of a re-flight follows the one it follows', () {
    final drawn = reFlight(source: 1, flown: 4, type: ReFlightType.randomDraw);
    final first = reFlight(source: 2, flown: 5);
    final next = reFlight(source: 1, flown: 6, after: drawn);
    final again = reFlight(source: 2, flown: 7, after: first);

    expect(order([drawn, first, next, again]), [1, 2, 5, 7, 3, 4, 6]);
  });

  test('a cancelled re-flight and a move add nothing', () {
    final cancelled = reFlight(
      source: 1,
      flown: 4,
      status: ReFlightStatus.cancelled,
    );
    final move = reFlight(source: 1, flown: 2, type: ReFlightType.moveToGroup);

    expect(order([cancelled, move]), [1, 2, 3]);
  });
}
