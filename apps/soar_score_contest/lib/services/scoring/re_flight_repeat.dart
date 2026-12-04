import 'package:soar_score_api/soar_score_api.dart';

/// Whether creating a re-flight failed because an earlier try, whose answer was
/// lost, had already created it differently. The changed request cannot be
/// saved under that try's id.
bool createdByAnEarlierTry(Object error) =>
    error is ApiHttpError && error.error?.code == 'already_created';
