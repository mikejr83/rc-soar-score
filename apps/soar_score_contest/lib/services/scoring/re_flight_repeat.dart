import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// Whether creating a re-flight failed because an earlier try, whose answer was
/// lost, had already created it differently. The changed request cannot be
/// saved under that try's id.
bool createdByAnEarlierTry(Object error) =>
    error is ApiHttpError && error.error?.code == 'already_created';

/// The re-flight stored under [id], or null when it cannot be read now. Only
/// this says which group an earlier try made.
Future<ReFlight?> storedReFlight(ApiClient client, Id contestId, Id id) async {
  try {
    final all = await client.reFlights(contestId);
    return all.where((r) => r.id == id).firstOrNull;
  } on Object {
    return null;
  }
}
