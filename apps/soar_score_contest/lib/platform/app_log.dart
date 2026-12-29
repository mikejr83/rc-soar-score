import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:logging/logging.dart';
import 'package:logging_appenders/logging_appenders.dart';
import 'package:path/path.dart' as p;
import 'package:soar_score_core/soar_score_core.dart';

/// The app log as a file that rolls at [maxBytes] and keeps [keptFiles]
/// files in all: `<name>.log` and the older `<name>.log.1`, `.2`, ...
///
/// `logging_appenders`' file appender buffers lines and writes them without
/// blocking the caller. The rolling is done here: the appender rolls while
/// lines are still arriving, which reopens the file in the middle of the
/// rename, and Windows cannot rename an open file. Here lines are held back
/// until the file is closed and renamed. The size is checked every
/// [checkInterval], so a file can pass [maxBytes] a little before it rolls.
class AppLog {
  AppLog(
    this.directory, {
    this.name = 'soar-score.log',
    this.maxBytes = defaultMaxBytes,
    this.keptFiles = defaultKeptFiles,
    this.checkInterval = const Duration(seconds: 5),
    @visibleForTesting void Function(File file, String path)? rename,
  }) : _rename = rename ?? _renameFile {
    directory.createSync(recursive: true);
    _appender = RotatingFileAppender(
      baseFilePath: p.join(directory.path, name),
      // Never reached, so the appender itself never rolls the file.
      rotateAtSizeBytes: 1 << 62,
      keepRotateCount: keptFiles,
      formatter: BlockFormatter.formatRecord(formatTextRecord),
    );
  }

  static const defaultMaxBytes = 300 * 1024;
  static const defaultKeptFiles = 3;

  final Directory directory;
  final String name;
  final int maxBytes;
  final int keptFiles;

  final Duration checkInterval;
  final void Function(File file, String path) _rename;

  static void _renameFile(File file, String path) => file.renameSync(path);

  late final RotatingFileAppender _appender;
  StreamSubscription<LogRecord>? _subscription;
  DateTime _nextCheck = DateTime.now();

  /// The roll in progress, if any, and the lines logged during it.
  Future<void>? _rolling;
  final _held = <LogRecord>[];

  /// Writes every record of [Logger.root] to the file.
  void attach() => _subscription = Logger.root.onRecord.listen(_write);

  /// Stops logging and writes what is buffered.
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    while (_rolling != null) {
      await _rolling;
    }
    await _appender.dispose();
  }

  void _write(LogRecord record) {
    if (_rolling != null) {
      _held.add(record);
      return;
    }
    _appender(record);
    final now = DateTime.now();
    if (now.isBefore(_nextCheck)) {
      return;
    }
    _nextCheck = now.add(checkInterval);
    // Lines still in the buffer are counted at the next check.
    final current = _file(0);
    if (current.existsSync() && current.lengthSync() >= maxBytes) {
      _rolling = _roll().whenComplete(() {
        _rolling = null;
        final held = [..._held];
        _held.clear();
        held.forEach(_write);
      });
    }
  }

  /// The log file for rotation [i]; 0 is the one being written.
  File _file(int i) => File(p.join(directory.path, i == 0 ? name : '$name.$i'));

  /// Closes the file and renames it to `.1`, moving the older files up.
  ///
  /// The files are moved into the lowest free number, or over the oldest file
  /// when none is free, so a rename never replaces a newer file. A rename can
  /// fail when another program holds a log file: the roll then stops where it
  /// is, logging carries on in the same file, and the next check fills the
  /// gap it left.
  Future<void> _roll() async {
    // Closes the file. The next line written opens a new one.
    await _appender.dispose();
    var slot = 1;
    while (slot < keptFiles - 1 && _file(slot).existsSync()) {
      slot++;
    }
    try {
      for (var i = slot - 1; i >= 0; i--) {
        _rename(_file(i), _file(i + 1).path);
      }
      // So the current file is there before the next line is written.
      _file(0).createSync();
    } on FileSystemException catch (error) {
      debugPrint('The log file could not be rolled: $error');
    }
  }

  /// The existing log files, oldest first, after what was logged so far has
  /// had the chance to reach the disk.
  Future<List<File>> files() async {
    while (_rolling != null) {
      await _rolling;
    }
    // Lines are written through a buffered sink a moment after they are
    // logged; the appender has no public flush.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    // Not the appender's getAllLogFiles(), which stops at the first gap.
    return [
      for (var i = keptFiles - 1; i >= 0; i--)
        if (_file(i).existsSync()) _file(i),
    ];
  }

  /// The name and size of each existing log file, oldest first. A file that
  /// disappears or cannot be read meanwhile is left out.
  Future<List<({String name, int bytes})>> summaries() async => [
    for (final file in await files()) ?_summary(file),
  ];

  ({String name, int bytes})? _summary(File file) {
    try {
      return (name: p.basename(file.path), bytes: file.lengthSync());
    } on FileSystemException {
      return null;
    }
  }

  /// All kept text, oldest first.
  Future<String> readAll() async {
    final buffer = StringBuffer();
    for (final file in await files()) {
      try {
        buffer.write(await file.readAsString());
      } on FileSystemException {
        // Skipped: a file that cannot be read is not in the export.
      }
    }
    return buffer.toString();
  }
}
