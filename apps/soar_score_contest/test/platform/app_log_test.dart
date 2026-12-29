import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:soar_score_contest/platform/app_log.dart';

void main() {
  late Directory dir;
  late AppLog log;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('app_log');
    Logger.root.level = Level.ALL;
  });
  tearDown(() async {
    await log.close();
    dir.deleteSync(recursive: true);
  });

  Future<List<String>> names() async => [
    for (final f in await log.files()) f.uri.pathSegments.last,
  ];

  test('writes the records of the logger to the file', () async {
    log = AppLog(dir)..attach();
    Logger('Test').info('hello log');

    expect(await log.readAll(), contains('INFO Test: hello log'));
    expect(await names(), ['soar-score.log']);
  });

  test('stops writing when closed', () async {
    log = AppLog(dir)..attach();
    Logger('Test').info('before');
    await log.close();
    Logger('Test').info('after');

    expect(await log.readAll(), contains('before'));
    expect(await log.readAll(), isNot(contains('after')));
  });

  test('rolls past the size and keeps three files in all', () async {
    log = AppLog(dir, maxBytes: 400, checkInterval: Duration.zero)..attach();
    final logger = Logger('Test');
    for (var i = 1; i <= 12; i++) {
      logger.info('line-$i ${'x' * 150}');
      // The size is checked and the file rolled between lines.
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }

    final kept = await names();
    expect(kept.length, lessThanOrEqualTo(AppLog.defaultKeptFiles));
    expect(kept.last, 'soar-score.log');
    expect(kept.length, greaterThan(1));
    final text = await log.readAll();
    expect(text, contains('line-12 '));
    expect(text, isNot(contains('line-1 ')));
  });

  test('keeps every line logged while the file rolls', () async {
    log = AppLog(
      dir,
      maxBytes: 200,
      keptFiles: 50,
      checkInterval: Duration.zero,
    )..attach();
    final logger = Logger('Test');
    for (var i = 1; i <= 40; i++) {
      logger.info('line-$i ${'x' * 100}');
      // Short enough that lines also arrive while a roll is under way.
      if (i.isEven) await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final text = await log.readAll();
    final lines = [
      for (final match in RegExp(r'line-(\d+) ').allMatches(text))
        int.parse(match[1]!),
    ];
    expect(lines, [for (var i = 1; i <= 40; i++) i]);
    expect(await names(), hasLength(greaterThan(1)));
  });

  test('keeps logging when the file cannot be renamed', () async {
    log = AppLog(
      dir,
      maxBytes: 100,
      checkInterval: Duration.zero,
      rename: (file, path) => throw FileSystemException('held', file.path),
    )..attach();
    final logger = Logger('Test');
    for (var i = 1; i <= 5; i++) {
      logger.info('line-$i ${'x' * 100}');
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    expect(await names(), ['soar-score.log']);
    final text = await log.readAll();
    expect(text, contains('line-1 '));
    expect(text, contains('line-5 '));
  });

  test('keeps the older files when a roll fails part way', () async {
    final base = '${dir.path}/soar-score.log';
    File(base).writeAsStringSync('current ${'x' * 100}\n');
    File('$base.1').writeAsStringSync('one\n');
    File('$base.2').writeAsStringSync('two\n');
    File('$base.3').writeAsStringSync('three\n');
    var held = true;
    log = AppLog(
      dir,
      maxBytes: 100,
      keptFiles: 4,
      checkInterval: Duration.zero,
      // `.2` has already moved over `.3` when `.1` turns out to be held.
      rename: (file, path) {
        if (held && file.path.endsWith('.1')) {
          throw FileSystemException('held', file.path);
        }
        file.renameSync(path);
      },
    )..attach();
    final logger = Logger('Test');
    // `.2` is the gap left behind: the files past it are still listed.
    logger.info('first');
    expect(await names(), [
      'soar-score.log.3',
      'soar-score.log.1',
      'soar-score.log',
    ]);
    expect(
      await log.readAll(),
      stringContainsInOrder(['two', 'one', 'current', 'first']),
    );

    // The next roll fills the gap and drops nothing more.
    held = false;
    logger.info('second');
    expect(await names(), [
      'soar-score.log.3',
      'soar-score.log.2',
      'soar-score.log.1',
      'soar-score.log',
    ]);
    final text = await log.readAll();
    expect(
      text,
      stringContainsInOrder(['two', 'one', 'current', 'first', 'second']),
    );
    expect(text, isNot(contains('three')));
  });

  test('summaries name each file with its size', () async {
    log = AppLog(dir)..attach();
    Logger('Test').info('one line');

    final summaries = await log.summaries();
    expect(summaries.single.name, 'soar-score.log');
    expect(summaries.single.bytes, greaterThan(0));
  });
}
