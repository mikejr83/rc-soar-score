// Scenario runner for the monorepo's Dart and Flutter tests.
//
// Wraps `dart test` / `flutter test` per project with named scenarios,
// PostgreSQL backend modes, a per-run timing report, a skip guard, and
// best-effort cleanup of stale test databases. Design and rationale:
// research/unit-test-audit/PLAN-test-scenario-runner.md.
//
//   dart scripts/test_scenarios.dart               everything, fast
//   dart scripts/test_scenarios.dart server        one project
//   dart scripts/test_scenarios.dart server --pg sensitive
//   dart scripts/test_scenarios.dart list          scenarios and registries
//
// Wrappers: scripts/test-scenarios.ps1 and scripts/test-scenarios.sh.
// Needs only the Dart SDK (no pub packages) and a prior `melos bootstrap`.
// Run from anywhere; exit code 0 means every selected test passed.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Skip-reason fragment the test harnesses use when no PostgreSQL server is
/// configured (slice tests, sync slice tests, data backends, handler wiring).
/// A run in a PostgreSQL mode must not produce it: a skip is not a pass.
const _pgSkipMarker = 'no PostgreSQL instance configured';

/// Environment variables that make `PostgresConfig.fromEnvironment` resolve
/// (packages/soar_score_data/lib/postgres_config.dart). Stripped in `--pg
/// off` mode so the fast scenarios are fast even in a shell that already has
/// PostgreSQL configured.
const _pgEnvVars = [
  'DATABASE_URL',
  'POSTGRES_PASSWORD',
  'POSTGRES_HOST',
  'POSTGRES_PORT',
  'POSTGRES_DB',
  'POSTGRES_USER',
  'POSTGRES_SSLMODE',
];

/// Database-name prefixes the test harnesses create (API slice tests, sync
/// slice tests, data fixtures). The reaper drops leftovers matching these.
const _testDbPrefixes = ['soar_slice_', 'soar_sync_slice_', 'soar_test_'];

/// The Dart projects, in display order. `soar_score_web` is not here: it is
/// an npm project with its own CI job.
const _projects = <Project>[
  Project('contest', 'apps/soar_score_contest', 'soar_score_contest'),
  Project('self-score', 'apps/soar_score_self_score', 'soar_score_self_score'),
  Project('server', 'apps/soar_score_server', 'soar_score_server'),
  Project('data', 'packages/soar_score_data', 'soar_score_data'),
  Project('core', 'packages/soar_score_core', 'soar_score_core'),
  Project('api', 'packages/soar_score_api', 'soar_score_api'),
  Project(
    'handlers',
    'packages/soar_score_api_handlers',
    'soar_score_api_handlers',
  ),
  Project('sync', 'packages/soar_score_sync', 'soar_score_sync'),
  Project('ui', 'packages/soar_score_ui', 'soar_score_ui'),
  Project(
    'ui-storage',
    'packages/soar_score_ui_storage',
    'soar_score_ui_storage',
  ),
];

/// The projects the CI "packages" job covers: everything except the three
/// projects with their own CI jobs.
const _packagesPreset = [
  'self-score',
  'api',
  'handlers',
  'core',
  'sync',
  'ui',
  'ui-storage',
];

/// Server slice files whose PostgreSQL side is mandatory: they cover locking,
/// promotion, concurrency groups, DB-backed throttles, review decisions,
/// completion, and statement counts, none of which SQLite can stand in for.
/// Run under `--pg sensitive` (and `full`). The sync slice files are governed
/// by the shared `forEachSyncSliceBackend` helper instead of per-file loops,
/// so they are not listed here; `full` runs them all.
///
/// Keep in sync with the backend-sensitivity audit in
/// research/unit-test-audit/PLAN-postgres-slice-gating.md item 2.
const _sensitiveServerTests = [
  'test/api_slice/account_links_slice_test.dart',
  'test/api_slice/account_sessions_slice_test.dart',
  'test/api_slice/contest_completion_slice_test.dart',
  'test/api_slice/director_review_decision_slice_test.dart',
  'test/api_slice/invitations_slice_test.dart',
  'test/api_slice/participant_links_slice_test.dart',
  'test/api_slice/participant_retirement_slice_test.dart',
  'test/api_slice/promote_submission_slice_test.dart',
  'test/api_slice/score_locks_slice_test.dart',
  'test/api_slice/statement_count_test.dart',
];

/// Server slice files that are SQLite-only by design (no PostgreSQL side to
/// verify); they silence the unclassified-slice warning.
const _sqliteOnlyServerTests = [
  'test/api_slice/cross_contest_authorization_test.dart',
];

/// How a run treats the PostgreSQL environment.
enum PgMode {
  /// Strip the `POSTGRES_*`/`DATABASE_URL` variables; PG groups skip.
  off,

  /// Require a configured server; run everything against it.
  on,

  /// Require a configured server; for the server project run only the
  /// sensitive slice files, for others the same as [on].
  sensitive,

  /// Pass the environment through untouched (what `melos test` did).
  env,
}

class Project {
  const Project(this.alias, this.path, this.name);

  final String alias;
  final String path;
  final String name;
}

class Step {
  const Step(this.label, this.projects, this.pg);

  final String label;
  final List<String> projects;
  final PgMode pg;
}

class FileStat {
  FileStat(this.path);

  final String path;
  int firstMs = -1;
  int lastMs = -1;
  int tests = 0;
  int failed = 0;
  int skipped = 0;

  int get durationMs => firstMs < 0 || lastMs <= firstMs ? 0 : lastMs - firstMs;
}

class ProjectResult {
  ProjectResult(this.project, this.stepLabel);

  final Project project;
  final String stepLabel;
  var exitCode = 0;
  var ran = false;

  /// Whether the test runner announced completion (the `done` event).
  var done = false;

  /// Whether the runner reported every test as passed.
  var success = false;
  var emptyShard = false;
  Duration duration = Duration.zero;
  int tests = 0;
  int failed = 0;
  int skipped = 0;
  final files = <FileStat>[];
  final failures = <String>[];
  final guardViolations = <String>[];
  String? logPath;
}

/// Mutable parse state for one project run.
class _RunContext {
  _RunContext(this.result, this.guardActive);

  final ProjectResult result;
  final bool guardActive;
  final fileStats = <int, FileStat>{};
  final suiteOfTest = <int, int>{};
  final namesByTest = <int, String>{};
  var sawDone = false;
  var doneSuccess = false;
  var lastStatusMs = 0;
}

Future<void> main(List<String> args) async {
  final passthrough = <String>[];
  var scenario = 'all';
  var scenarioSeen = false;
  PgMode? pgOverride;
  var jobs = 2;
  int? shards;
  int? shard;
  var reaper = true;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--') {
      passthrough.addAll(args.sublist(i + 1));
      break;
    }
    String value(String flag) {
      if (i + 1 >= args.length) {
        stderr.writeln('$flag needs a value.');
        exit(2);
      }
      return args[++i];
    }

    switch (arg) {
      case '-h':
      case '--help':
        _usage(stdout);
        exit(0);
      case '--pg':
        pgOverride = _parsePgMode(value('--pg'));
      case '--jobs':
        jobs = int.tryParse(value('--jobs')) ?? 0;
        if (jobs < 1) {
          stderr.writeln('--jobs needs a number >= 1.');
          exit(2);
        }
      case '--shards':
        shards = int.tryParse(value('--shards')) ?? 0;
        if (shards < 1) {
          stderr.writeln('--shards needs a number >= 1.');
          exit(2);
        }
      case '--shard':
        shard = int.tryParse(value('--shard')) ?? -1;
        if (shard < 0) {
          stderr.writeln('--shard needs a number >= 0.');
          exit(2);
        }
      case '--no-reaper':
        reaper = false;
      default:
        if (arg.startsWith('-')) {
          stderr.writeln('unknown option "$arg".');
          _usage(stderr);
          exit(2);
        }
        if (scenarioSeen) {
          stderr.writeln(
            'only one scenario at a time (got "$scenario" and "$arg").',
          );
          exit(2);
        }
        scenario = arg;
        scenarioSeen = true;
    }
  }

  if (scenario == 'list') {
    _printList();
    return;
  }

  var steps = _stepsFor(scenario);
  if (pgOverride != null) {
    steps = [
      for (final step in steps) Step(step.label, step.projects, pgOverride),
    ];
  }
  if (shard != null && shards == null) {
    stderr.writeln('--shard needs --shards N.');
    exit(2);
  }
  if (shards != null && shard == null) {
    stderr.writeln('--shards N needs --shard I (0-based).');
    exit(2);
  }
  if (shards != null && shard != null && shard >= shards) {
    stderr.writeln('--shard must be < --shards.');
    exit(2);
  }

  final repoRoot = _repoRoot();
  if (!File('$repoRoot/.dart_tool/package_config.json').existsSync()) {
    stderr.writeln(
      'Dependencies are not resolved (no .dart_tool/package_config.json).\n'
      'Run `melos bootstrap` from the repository root first.',
    );
    exit(2);
  }

  final pgConfigured =
      (Platform.environment['DATABASE_URL']?.isNotEmpty ?? false) ||
      (Platform.environment['POSTGRES_PASSWORD']?.isNotEmpty ?? false);
  final needsPg = steps.any(
    (step) => step.pg == PgMode.on || step.pg == PgMode.sensitive,
  );
  if (needsPg && !pgConfigured) {
    stderr.writeln(
      'This run needs a configured PostgreSQL server (DATABASE_URL or\n'
      'POSTGRES_PASSWORD). Locally, scripts/test-postgres.ps1 (or .sh)\n'
      'starts a throwaway one.',
    );
    exit(2);
  }

  final reapsPg =
      needsPg || (steps.any((step) => step.pg == PgMode.env) && pgConfigured);
  if (reaper && reapsPg) {
    await _reapStaleTestDatabases();
  }

  if (steps.any((step) => step.projects.contains('server'))) {
    _warnUnclassifiedSliceTests(repoRoot);
  }

  final logDir = Directory.systemTemp.createTempSync('soar-test-scenarios_');
  stdout.writeln('Logs: ${logDir.path}');

  final results = <ProjectResult>[];
  final totalWatch = Stopwatch()..start();
  for (var index = 0; index < steps.length; index++) {
    final step = steps[index];
    stdout.writeln(
      '\n=== ${step.label} (PostgreSQL: ${_pgLabel(step.pg)}) ===',
    );
    await _runStep(
      step,
      index,
      repoRoot,
      passthrough,
      jobs,
      shards,
      shard,
      logDir,
      pgConfigured,
      results,
    );
  }
  totalWatch.stop();

  _summary(steps, results, totalWatch.elapsed, logDir.path);
  final ok = results.every(
    (result) =>
        result.exitCode == 0 &&
        result.success &&
        result.guardViolations.isEmpty,
  );
  exit(ok ? 0 : 1);
}

List<Step> _stepsFor(String scenario) {
  final aliases = [for (final project in _projects) project.alias];
  switch (scenario) {
    case 'all':
      return [Step('all (fast)', aliases, PgMode.off)];
    case 'packages':
      return [Step('packages (fast)', _packagesPreset, PgMode.off)];
    case 'server-ci':
      return [
        Step('server (fast)', ['server'], PgMode.off),
        Step('server (PostgreSQL, sensitive files)', [
          'server',
        ], PgMode.sensitive),
      ];
    case 'full':
      return [Step('full (both backends)', aliases, PgMode.on)];
    case 'data':
      return [
        Step('data', ['data'], PgMode.env),
      ];
    default:
      if (aliases.contains(scenario)) {
        return [
          Step(scenario, [scenario], PgMode.off),
        ];
      }
      stderr.writeln('unknown scenario "$scenario".');
      _usage(stderr);
      exit(2);
  }
}

PgMode _parsePgMode(String value) {
  switch (value) {
    case 'off':
      return PgMode.off;
    case 'on':
    case 'full':
      return PgMode.on;
    case 'sensitive':
      return PgMode.sensitive;
    case 'env':
      return PgMode.env;
    default:
      stderr.writeln('unknown --pg mode "$value" (off, sensitive, full, env).');
      exit(2);
  }
}

String _pgLabel(PgMode mode) {
  switch (mode) {
    case PgMode.off:
      return 'off, stripped from the environment';
    case PgMode.on:
      return 'on (configured)';
    case PgMode.sensitive:
      return 'on, sensitive files only';
    case PgMode.env:
      return 'as configured in the environment';
  }
}

Future<void> _runStep(
  Step step,
  int stepIndex,
  String repoRoot,
  List<String> passthrough,
  int jobs,
  int? shards,
  int? shard,
  Directory logDir,
  bool pgConfigured,
  List<ProjectResult> results,
) async {
  final projects = [
    for (final alias in step.projects)
      _projects.firstWhere((project) => project.alias == alias),
  ];
  final queue = <Future<void> Function()>[];
  for (final project in projects) {
    queue.add(() async {
      results.add(
        await _runProject(
          project,
          step,
          stepIndex,
          repoRoot,
          passthrough,
          shards,
          shard,
          logDir,
          pgConfigured,
        ),
      );
    });
  }
  final workers = [
    for (var i = 0; i < jobs && i < queue.length; i++)
      () async {
        while (queue.isNotEmpty) {
          await queue.removeAt(0)();
        }
      },
  ];
  await Future.wait([for (final worker in workers) worker()]);
}

Future<ProjectResult> _runProject(
  Project project,
  Step step,
  int stepIndex,
  String repoRoot,
  List<String> passthrough,
  int? shards,
  int? shard,
  Directory logDir,
  bool pgConfigured,
) async {
  final result = ProjectResult(project, step.label);
  final projectDir = '$repoRoot/${project.path}';

  List<String>? files;
  if (step.pg == PgMode.sensitive && project.alias == 'server') {
    files = _sensitiveServerTests;
    for (final file in files) {
      if (!File('$projectDir/$file').existsSync()) {
        stderr.writeln(
          'sensitive registry file missing: ${project.path}/$file\n'
          'Update the registry in scripts/test_scenarios.dart.',
        );
        result.exitCode = 2;
        result.done = true;
        return result;
      }
    }
  } else if (shards != null && shard != null) {
    final all = _enumerateTestFiles(projectDir);
    final start = (shard * all.length / shards).floor();
    final end = ((shard + 1) * all.length / shards).floor();
    files = all.sublist(start, end);
    if (files.isEmpty) {
      result.emptyShard = true;
      result.done = true;
      result.success = true;
      stdout.writeln(
        '[${project.alias}] shard $shard/$shards has no test files; nothing to run.',
      );
      return result;
    }
  }

  final isFlutter = _isFlutterProject(projectDir);
  final env = Map<String, String>.of(Platform.environment);
  if (step.pg == PgMode.off) {
    for (final variable in _pgEnvVars) {
      env.remove(variable);
    }
  }

  final testArgs = <String>[
    'test',
    '--reporter=json',
    ...?files,
    ...passthrough,
  ];
  final Process process;
  try {
    if (isFlutter) {
      process = await _startFlutter(projectDir, testArgs, env);
    } else {
      process = await Process.start(
        Platform.resolvedExecutable,
        testArgs,
        workingDirectory: projectDir,
        environment: env,
        includeParentEnvironment: false,
      );
    }
  } on ProcessException catch (error) {
    stderr.writeln('[${project.alias}] failed to start: ${error.message}');
    result.exitCode = 127;
    return result;
  }

  final logFile = File(
    '${logDir.path}${Platform.pathSeparator}$stepIndex-${project.alias}.log',
  );
  final logSink = logFile.openWrite();
  result.logPath = logFile.path;

  final guardActive =
      step.pg == PgMode.on ||
      step.pg == PgMode.sensitive ||
      (step.pg == PgMode.env && pgConfigured);
  final context = _RunContext(result, guardActive);
  final watch = Stopwatch()..start();
  result.ran = true;

  stdout.writeln(
    '[${project.alias}] starting (${isFlutter ? 'flutter' : 'dart'} test)',
  );

  Future<void> handle(Stream<List<int>> stream) async {
    await for (final line
        in stream.transform(utf8.decoder).transform(const LineSplitter())) {
      logSink.writeln(line);
      _handleLine(line, project.alias, context);
    }
  }

  final stdoutDone = handle(process.stdout);
  final stderrDone = handle(process.stderr);
  final exitCode = await process.exitCode;
  await Future.wait([stdoutDone, stderrDone]);
  watch.stop();
  await logSink.close();

  result.exitCode = exitCode;
  result.done = context.sawDone;
  result.success = result.done && context.doneSuccess;
  result.duration = watch.elapsed;
  result.tests = context.fileStats.values.fold(
    0,
    (sum, file) => sum + file.tests,
  );
  result.failed = context.fileStats.values.fold(
    0,
    (sum, file) => sum + file.failed,
  );
  result.skipped = context.fileStats.values.fold(
    0,
    (sum, file) => sum + file.skipped,
  );
  result.files
    ..clear()
    ..addAll(context.fileStats.values)
    ..sort((a, b) => a.path.compareTo(b.path));

  final status = result.exitCode == 0 && result.success ? 'ok' : 'FAILED';
  stdout.writeln(
    '[${project.alias}] $status — ${result.tests} tests, ${result.failed} failed, '
    '${result.skipped} skipped, ${_fmt(result.duration)}',
  );
  return result;
}

void _handleLine(String line, String alias, _RunContext context) {
  if (line.isEmpty) return;
  if (!line.startsWith('{')) {
    stdout.writeln('[$alias] $line');
    return;
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(line);
  } on FormatException {
    stdout.writeln('[$alias] $line');
    return;
  }
  if (decoded is! Map) {
    stdout.writeln('[$alias] $line');
    return;
  }
  final event = decoded.cast<String, dynamic>();
  final time = event['time'] is int ? event['time'] as int : 0;

  switch (event['type']) {
    case 'suite':
      final suite = event['suite'];
      if (suite is Map && suite['id'] is int) {
        final path = suite['path'] is String
            ? _normalizePath(suite['path'] as String)
            : null;
        if (path != null) {
          context.fileStats.putIfAbsent(suite['id'] as int, () {
            final stat = FileStat(path);
            stat.firstMs = time;
            return stat;
          });
        }
      }
    case 'testStart':
      final test = event['test'];
      if (test is Map) {
        final testId = test['id'];
        final suiteId = test['suiteID'];
        if (testId is int) {
          context.namesByTest[testId] = test['name'] is String
              ? test['name'] as String
              : '';
        }
        if (testId is int && suiteId is int) {
          context.suiteOfTest[testId] = suiteId;
        }
        final metadata = test['metadata'];
        final reason = metadata is Map && metadata['skipReason'] is String
            ? metadata['skipReason'] as String
            : null;
        if (context.guardActive &&
            reason != null &&
            reason.contains(_pgSkipMarker)) {
          final path = suiteId is int
              ? context.fileStats[suiteId]?.path ?? '(unknown file)'
              : '(unknown file)';
          context.result.guardViolations.add('$path: $reason');
        }
      }
    case 'testDone':
      final testId = event['testID'];
      final suiteId = testId is int ? context.suiteOfTest[testId] : null;
      final stat = suiteId is int ? context.fileStats[suiteId] : null;
      final isSkipped = event['skipped'] == true;
      final result = event['result'];
      if (stat != null) {
        stat.lastMs = time;
        stat.tests++;
        if (isSkipped) {
          stat.skipped++;
        } else if (result != 'success') {
          stat.failed++;
          final name = testId is int
              ? context.namesByTest[testId] ?? '(unknown)'
              : '(unknown)';
          final failure = '${stat.path}: $name';
          context.result.failures.add(failure);
          stdout.writeln('[${context.result.project.alias}] FAIL $failure');
        }
      }
      if (time - context.lastStatusMs >= 10000) {
        context.lastStatusMs = time;
        final tests = context.fileStats.values.fold(0, (s, f) => s + f.tests);
        final failed = context.fileStats.values.fold(0, (s, f) => s + f.failed);
        final skipped = context.fileStats.values.fold(
          0,
          (s, f) => s + f.skipped,
        );
        stdout.writeln(
          '[${context.result.project.alias}] $tests tests, $failed failed, '
          '$skipped skipped',
        );
      }
    case 'error':
      final testId = event['testID'];
      final name = testId is int
          ? context.namesByTest[testId] ?? '(unknown)'
          : '(unknown)';
      final message = event['error'] is String
          ? (event['error'] as String).split('\n').first
          : '(no message)';
      stdout.writeln(
        '[${context.result.project.alias}] error in $name: $message',
      );
    case 'print':
      if (event['message'] is String) {
        stdout.writeln('[${context.result.project.alias}] ${event['message']}');
      }
    case 'done':
      context.sawDone = true;
      context.doneSuccess = event['success'] == true;
  }
}

Future<Process> _startFlutter(
  String projectDir,
  List<String> testArgs,
  Map<String, String> env,
) async {
  // On Windows, flutter is a batch file, which CreateProcess cannot run
  // directly and which drags shell quoting into every argument. Reproduce
  // what flutter.bat does instead: run the SDK's own dart against the
  // flutter_tools snapshot with FLUTTER_ROOT set (see flutter/bin/flutter.bat).
  if (Platform.isWindows) {
    final batch = _findOnPath('flutter.bat');
    if (batch != null) {
      final sdkRoot = File(batch).parent.parent.path;
      final dartExe = '$sdkRoot/bin/cache/dart-sdk/bin/dart.exe';
      final snapshot = '$sdkRoot/bin/cache/flutter_tools.snapshot';
      final packages =
          '$sdkRoot/packages/flutter_tools/.dart_tool/package_config.json';
      if (File(dartExe).existsSync() &&
          File(snapshot).existsSync() &&
          File(packages).existsSync()) {
        final flutterEnv = Map<String, String>.of(env)
          ..['FLUTTER_ROOT'] = sdkRoot;
        final mingit = '$sdkRoot/bin/mingit/cmd';
        if (Directory(mingit).existsSync()) {
          flutterEnv['PATH'] = '${env['PATH']};$mingit';
        }
        return Process.start(
          dartExe,
          ['--packages=$packages', snapshot, ...testArgs],
          workingDirectory: projectDir,
          environment: flutterEnv,
          includeParentEnvironment: false,
        );
      }
    }
    throw ProcessException(
      'flutter',
      testArgs,
      'flutter tool not initialized (no flutter_tools.snapshot); run '
          '`flutter --version` once',
    );
  }
  final flutter = _findOnPath('flutter') ?? 'flutter';
  return Process.start(
    flutter,
    testArgs,
    workingDirectory: projectDir,
    environment: env,
    includeParentEnvironment: false,
  );
}

String? _findOnPath(String name) {
  final pathVariable = Platform.environment['PATH'] ?? '';
  final separator = Platform.isWindows ? ';' : ':';
  for (final directory in pathVariable.split(separator)) {
    if (directory.isEmpty) continue;
    final trimmed = directory.replaceAll(RegExp(r'[/\\]+$'), '');
    final candidate = '$trimmed${Platform.pathSeparator}$name';
    if (File(candidate).existsSync()) return candidate;
  }
  return null;
}

bool _isFlutterProject(String projectDir) {
  final pubspec = File('$projectDir/pubspec.yaml');
  if (!pubspec.existsSync()) return false;
  return pubspec.readAsStringSync().contains('flutter_test');
}

List<String> _enumerateTestFiles(String projectDir) {
  final testDir = Directory('$projectDir/test');
  if (!testDir.existsSync()) return [];
  final files = <String>[];
  for (final entity in testDir.listSync(recursive: true)) {
    if (entity is File && entity.path.endsWith('_test.dart')) {
      files.add(
        entity.path.substring(projectDir.length + 1).replaceAll(r'\', '/'),
      );
    }
  }
  files.sort();
  return files;
}

String _normalizePath(String path) => path.replaceAll(r'\', '/');

String _repoRoot() {
  // The script lives in <root>/scripts; derive the root from its own path so
  // it works from any working directory.
  final script = File(Platform.script.toFilePath());
  return script.parent.parent.absolute.path;
}

void _warnUnclassifiedSliceTests(String repoRoot) {
  final sliceDir = '$repoRoot/apps/soar_score_server/test/api_slice';
  final directory = Directory(sliceDir);
  if (!directory.existsSync()) return;
  final unclassified = <String>[];
  for (final entity in directory.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('_test.dart')) continue;
    final relative = entity.path
        .substring(sliceDir.length + 1)
        .replaceAll(r'\', '/');
    if (!_sensitiveServerTests.contains(relative) &&
        !_sqliteOnlyServerTests.contains(relative)) {
      unclassified.add(relative);
    }
  }
  if (unclassified.isEmpty) return;
  stdout.writeln(
    'warning: unclassified server slice test(s); decide whether each keeps a\n'
    'PostgreSQL side and add it to one of the registries in\n'
    'scripts/test_scenarios.dart:',
  );
  for (final file in unclassified) {
    stdout.writeln('  $file');
  }
}

Future<void> _reapStaleTestDatabases() async {
  try {
    final version = await Process.run('psql', ['--version']);
    if (version.exitCode != 0) {
      throw ProcessException(
        'psql',
        [],
        'psql --version exited ${version.exitCode}',
      );
    }
  } on ProcessException {
    stdout.writeln(
      'reaper: psql not found on PATH; skipping stale test database cleanup.',
    );
    return;
  }

  var host = 'localhost';
  var port = '5432';
  var user = 'postgres';
  var password = '';
  final url = Platform.environment['DATABASE_URL'];
  if (url != null && url.isNotEmpty) {
    try {
      final uri = Uri.parse(url);
      if (uri.host.isNotEmpty) host = uri.host;
      if (uri.port != 0) port = '${uri.port}';
      if (uri.userInfo.isNotEmpty) {
        final colon = uri.userInfo.indexOf(':');
        user = colon == -1 ? uri.userInfo : uri.userInfo.substring(0, colon);
        if (colon != -1) password = uri.userInfo.substring(colon + 1);
      }
    } on FormatException {
      stdout.writeln(
        'reaper: DATABASE_URL is not a valid URI; skipping cleanup.',
      );
      return;
    }
  } else {
    host = Platform.environment['POSTGRES_HOST'] ?? host;
    port = Platform.environment['POSTGRES_PORT'] ?? port;
    user = Platform.environment['POSTGRES_USER'] ?? user;
    password = Platform.environment['POSTGRES_PASSWORD'] ?? '';
  }

  final runEnv = Map<String, String>.of(Platform.environment)
    ..['PGPASSWORD'] = password;
  Future<ProcessResult> psql(String sql) => Process.run('psql', [
    '-h',
    host,
    '-p',
    port,
    '-U',
    user,
    '-d',
    'postgres',
    '-tAc',
    sql,
  ], environment: runEnv);

  final likes = _testDbPrefixes
      .map((prefix) => "d.datname LIKE '${prefix.replaceAll('_', r'\_')}%'")
      .join(' OR ');
  final listSql =
      'SELECT d.datname FROM pg_database d WHERE ($likes) AND NOT EXISTS '
      '(SELECT 1 FROM pg_stat_activity a WHERE a.datname = d.datname)';

  final ProcessResult listed;
  try {
    listed = await psql(listSql);
  } on ProcessException catch (error) {
    stdout.writeln('reaper: psql failed (${error.message}); skipping cleanup.');
    return;
  }
  if (listed.exitCode != 0) {
    stdout.writeln(
      'reaper: could not query PostgreSQL '
      '(${_firstLines(listed.stderr)}); skipping cleanup.',
    );
    return;
  }

  final names = '${listed.stdout}'
      .split('\n')
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .toList();
  if (names.isEmpty) {
    stdout.writeln('reaper: no stale test databases.');
    return;
  }

  var dropped = 0;
  for (final name in names) {
    final quoted = name.replaceAll('"', '""');
    var dropResult = await psql(
      'DROP DATABASE IF EXISTS "$quoted" WITH (FORCE)',
    );
    if (dropResult.exitCode != 0) {
      dropResult = await psql('DROP DATABASE IF EXISTS "$quoted"');
    }
    if (dropResult.exitCode == 0) {
      dropped++;
    } else {
      stdout.writeln(
        'reaper: could not drop $name (${_firstLines(dropResult.stderr)}).',
      );
    }
  }
  stdout.writeln(
    'reaper: dropped $dropped/${names.length} stale test database(s).',
  );
}

String _firstLines(Object? output) {
  final text = '$output'.trim();
  final lines = text.split('\n').where((line) => line.trim().isNotEmpty);
  return lines.isEmpty ? 'no output' : lines.take(2).join('; ');
}

void _summary(
  List<Step> steps,
  List<ProjectResult> results,
  Duration total,
  String logDir,
) {
  stdout.writeln('\n=== Summary ===');
  final header = 'project          files   tests  failed  skipped  time';
  stdout.writeln(header);
  for (final result in results) {
    stdout.writeln(
      '${_pad(result.project.alias, 16)}'
      '${_pad('${result.files.length}', 7)}'
      '${_pad('${result.tests}', 8)}'
      '${_pad('${result.failed}', 8)}'
      '${_pad('${result.skipped}', 9)}'
      '${_fmt(result.duration)}',
    );
  }
  final totalTests = results.fold(0, (sum, result) => sum + result.tests);
  final totalFailed = results.fold(0, (sum, result) => sum + result.failed);
  final totalSkipped = results.fold(0, (sum, result) => sum + result.skipped);
  stdout.writeln(
    '\n${results.length} project runs, $totalTests tests, $totalFailed failed, '
    '$totalSkipped skipped — ${_fmt(total)} wall',
  );

  final violations = [for (final result in results) ...result.guardViolations];
  if (violations.isEmpty) {
    stdout.writeln('guard: OK (no PostgreSQL "not configured" skips)');
  } else {
    stdout.writeln(
      'guard: VIOLATIONS — PostgreSQL groups skipped in a '
      'PostgreSQL run (a skip is not a pass):',
    );
    for (final violation in violations) {
      stdout.writeln('  $violation');
    }
  }

  final slowest = <(String, FileStat)>[];
  for (final result in results) {
    for (final file in result.files) {
      if (file.durationMs > 0) {
        slowest.add((result.project.alias, file));
      }
    }
  }
  slowest.sort((a, b) => b.$2.durationMs.compareTo(a.$2.durationMs));
  if (slowest.isNotEmpty) {
    stdout.writeln('\nSlowest files:');
    for (var i = 0; i < slowest.length && i < 10; i++) {
      final entry = slowest[i];
      stdout.writeln(
        '  ${i + 1}. ${_pad(entry.$1, 12)} ${entry.$2.path}  '
        '${_fmt(Duration(milliseconds: entry.$2.durationMs))}  '
        '(${entry.$2.tests} tests)',
      );
    }
  }

  final failedResults = results
      .where((result) => result.exitCode != 0 || !result.success)
      .toList();
  if (failedResults.isNotEmpty) {
    stdout.writeln('\nFailed runs:');
    for (final result in failedResults) {
      stdout.writeln(
        '  ${result.stepLabel} / ${result.project.alias}: exit '
        '${result.exitCode}${result.done ? '' : ' (no completion event)'}',
      );
      if (result.logPath != null) {
        stdout.writeln('    log: ${result.logPath}');
      }
      for (final failure in result.failures.take(10)) {
        stdout.writeln('    $failure');
      }
      if (result.failures.length > 10) {
        stdout.writeln('    ... and ${result.failures.length - 10} more');
      }
    }
  }

  stdout.writeln('\nLogs: $logDir');
  stdout.writeln('Steps run: ${steps.map((step) => step.label).join(', ')}');
}

String _pad(String value, int width) => value.length >= width
    ? '$value '
    : '${value}${' ' * (width - value.length)}';

String _fmt(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;
  final tenths = (duration.inMilliseconds ~/ 100) % 10;
  final hours = minutes ~/ 60;
  if (hours > 0) {
    return '$hours:${(minutes % 60).toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
  return '$minutes:${seconds.toString().padLeft(2, '0')}.$tenths';
}

void _usage(IOSink sink) {
  sink.writeln('''
Usage: dart scripts/test_scenarios.dart [scenario] [options] [-- <test-runner args>]

Scenarios:
  all          every Dart project, fast mode (default)
  packages     self-score, api, handlers, core, sync, ui, ui-storage (fast)
  server-ci    server in fast mode, then the sensitive PostgreSQL slice files
  full         every project with PostgreSQL configured (both backends)
  data         the data package as the environment configures it (dual when
               PostgreSQL is set; this is what `melos test --scope` did)
  <project>    contest, self-score, server, data, core, api, handlers, sync,
               ui, ui-storage
  list         show scenarios, projects, and the registries

Options:
  --pg MODE    off        strip the PostgreSQL environment; PG groups skip
               sensitive  require a configured server; sensitive slice files
                            only (server project), everything else as `full`
               full, on   require a configured server; run everything
               env        pass the environment through untouched
               Defaults per scenario; given explicitly, overrides it.
  --jobs N     run N projects in parallel (default 2)
  --shards N   split the project's test files into N shards
  --shard I    run shard I (0-based) of --shards N
  --no-reaper  skip the stale test database cleanup
  -h, --help   this text

Everything after `--` goes to each project's test runner, e.g.:
  dart scripts/test_scenarios.dart server -- -n "unit of work"

Requires `melos bootstrap`. Run from anywhere; exit 0 = all selected tests
passed, 2 = usage or configuration error.''');
}

void _printList() {
  stdout.writeln('''
Scenarios:
  all          every Dart project, fast (PostgreSQL groups skip)
  packages     the projects of the CI "packages" job (fast)
  server-ci    server fast, then the sensitive PostgreSQL slice files
  full         every project with PostgreSQL configured (both backends)
  data         the data package as configured (dual when PostgreSQL is set)
  <project>    one project, fast

Projects:''');
  for (final project in _projects) {
    final isFlutter = _isFlutterProject('${_repoRoot()}/${project.path}');
    stdout.writeln(
      '  ${_pad(project.alias, 12)} ${_pad(project.path, 32)} '
      '${isFlutter ? 'flutter test' : 'dart test'}',
    );
  }
  stdout.writeln('''
Server sensitive test registry (--pg sensitive runs exactly these):''');
  for (final file in _sensitiveServerTests) {
    stdout.writeln('  $file');
  }
  stdout.writeln(
    '\nServer SQLite-only registry (no PostgreSQL side by design):',
  );
  for (final file in _sqliteOnlyServerTests) {
    stdout.writeln('  $file');
  }
  stdout.writeln('''
Options: --pg off|sensitive|full|env, --jobs N, --shards N --shard I,
--no-reaper; everything after `--` goes to the test runner. See --help.''');
}
