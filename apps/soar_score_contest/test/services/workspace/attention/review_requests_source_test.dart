import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/workspace/attention/attention_item.dart';
import 'package:soar_score_contest/services/workspace/attention/needs_attention.dart';
import 'package:soar_score_contest/services/workspace/attention/review_requests_source.dart';
import 'package:soar_score_contest/services/workspace/workspace_fact_source.dart';
import 'package:soar_score_contest/services/workspace/workspace_facts.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../support/matrix_test_support.dart';
import '../../../support/workspace_facts_support.dart';

DirectorReviewDto _review(
  MatrixAssignment assignment, {
  int? pilotNumber = 7,
  Id? id,
}) => DirectorReviewDto(
  id: id ?? Id.create(),
  assignmentId: assignment.id,
  round: 0,
  group: assignment.group,
  flight: 1,
  pilotNumber: pilotNumber,
  requestedBy: 'pilot',
  requestedAt: at(0),
  proposedComponents: const {},
  currentComponents: const {},
  scoreRevision: 1,
  baseScoreRevision: 1,
  stale: false,
);

/// A review on the [index]th assignment of the drawn matrix, in [round].
DirectorReviewDto _on(CurrentMatrix matrix, int index, {required int round}) {
  final review = _review(matrix.assignments[index]);
  return DirectorReviewDto.fromJson({...review.toJson(), 'round': round});
}

WorkspaceFacts _facts(
  List<DirectorReviewDto> reviews, {
  Set<WorkspaceFactSource> unavailable = const {},
}) {
  final matrix = drawnMatrix();
  return WorkspaceFacts.derive(
    data: workspaceData(matrix: matrix),
    reviews: reviews,
    unavailable: unavailable,
  );
}

void main() {
  const source = ReviewRequestsSource();

  test('no open request adds no row', () {
    final result = source.read(_facts(const []));

    expect(result.items, isEmpty);
    expect(result.available, isTrue);
  });

  test('open requests become one row that opens the earliest round', () {
    final matrix = drawnMatrix();
    final facts = WorkspaceFacts.derive(
      data: workspaceData(matrix: matrix),
      reviews: [_on(matrix, 0, round: 2), _on(matrix, 1, round: 1)],
    );

    final item = source.read(facts).items.single;

    expect(item.kind, AttentionKind.reviewRequests);
    expect(item.count, 2);
    expect(item.title, '2 review requests are open');
    expect(item.scoringRound, 1);
    expect(item.opensSync, isFalse);
    expect(item.linkLabel, 'Open in Scoring');
    expect(item.detail, contains('round 1'));
    expect(item.detail, contains('round 2'));
    expect(
      item.detail.indexOf('round 1'),
      lessThan(item.detail.indexOf('round 2')),
    );
  });

  test('one request reads in the singular', () {
    final matrix = drawnMatrix();
    final facts = WorkspaceFacts.derive(
      data: workspaceData(matrix: matrix),
      reviews: [_on(matrix, 0, round: 1)],
    );

    expect(source.read(facts).items.single.title, '1 review request is open');
  });

  test('a request on a locked score says so in the detail', () {
    final matrix = drawnMatrix();
    final locked = DirectorReviewDto.fromJson({
      ..._on(matrix, 0, round: 1).toJson(),
      'locked': true,
    });
    final facts = WorkspaceFacts.derive(
      data: workspaceData(matrix: matrix),
      reviews: [locked, _on(matrix, 1, round: 1)],
    );

    final detail = source.read(facts).items.single.detail;

    expect(detail.split('; '), hasLength(2));
    expect(
      detail.split('; ').where((p) => p.endsWith('(locked)')),
      hasLength(1),
    );
    expect(detail.split('; ').first, endsWith('round 1 (locked)'));
  });

  test('the detail names three pilots and counts the rest', () {
    final matrix = drawnMatrix();
    final facts = WorkspaceFacts.derive(
      data: workspaceData(matrix: matrix),
      reviews: [for (var i = 0; i < 4; i++) _on(matrix, i, round: 1)],
    );

    final detail = source.read(facts).items.single.detail;

    expect(detail.split('; '), hasLength(4));
    expect(detail, endsWith('and 1 more'));
  });

  test('a pilot of an unknown assignment is shown by number', () {
    final matrix = drawnMatrix();
    final stray = DirectorReviewDto.fromJson({
      ..._review(matrix.assignments.first).toJson(),
      'assignment_id': Id.create().value,
      'round': 1,
    });

    final item = source.read(_facts([stray])).items.single;

    expect(item.detail, 'pilot 7, round 1');
  });

  test('an unread list is unavailable, never none', () {
    final result = source.read(
      _facts(const [], unavailable: {WorkspaceFactSource.reviews}),
    );

    expect(result.available, isFalse);
    expect(result.items, isEmpty);
  });

  test('the list is not all clear with an open request or an unread list', () {
    final matrix = drawnMatrix();
    final open = NeedsAttention.of(
      WorkspaceFacts.derive(
        data: workspaceData(matrix: matrix),
        reviews: [_on(matrix, 0, round: 1)],
      ),
    );
    final unread = NeedsAttention.of(
      _facts(const [], unavailable: {WorkspaceFactSource.reviews}),
    );
    final clear = NeedsAttention.of(_facts(const []));

    expect(open.hasItems, isTrue);
    expect(open.isAllClear, isFalse);
    expect(unread.complete, isFalse);
    expect(unread.isAllClear, isFalse);
    expect(clear.isAllClear, isTrue);
  });

  test('deciding the request removes the row', () {
    final matrix = drawnMatrix();
    final open = WorkspaceFacts.derive(
      data: workspaceData(matrix: matrix),
      reviews: [_on(matrix, 0, round: 1)],
    );
    final decided = WorkspaceFacts.derive(data: workspaceData(matrix: matrix));

    expect(NeedsAttention.of(open).hasItems, isTrue);
    expect(NeedsAttention.of(decided).hasItems, isFalse);
  });

  test('the empty sentence covers the review requests', () {
    expect(
      AppLocalizationsEn().workspaceAttentionEmptyText,
      contains('no review requests are open'),
    );
  });
}
