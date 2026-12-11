import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/platform/native_bootstrap.dart';

/// Arms the embedded server in process: the test runs inside the app.
Future<void> armFailNextWrite() async {
  final fault = NativeBootstrap.failNextWrite;
  if (fault == null) {
    fail(
      'Build with --dart-define=SOAR_SCORE_DEMO=true '
      '--dart-define=SOAR_SCORE_E2E_FAULTS=true.',
    );
  }
  fault.arm();
}
