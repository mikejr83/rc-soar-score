Future<({String conflictId, String mutationId})> createDiscardSyncFixture({
  required String contestId,
  required String assignmentId,
  required int scoreRevision,
}) =>
    throw UnsupportedError('The sync fixture requires a native installation.');

Future<void> setFirstUploadInDoubt(
  String contestName, {
  required bool inDoubt,
}) =>
    throw UnsupportedError('The sync fixture requires a native installation.');

Future<void> removeDiscardSyncFixture(String conflictId, String mutationId) =>
    throw UnsupportedError('The sync fixture requires a native installation.');
