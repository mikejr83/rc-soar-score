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
    final current = File(p.join(directory.path, name));
    if (current.existsSync() && current.lengthSync() >= maxBytes) {
      _rolling = _roll(current).whenComplete(() {
        _rolling = null;
        final held = [..._held];
        _held.clear();
        held.forEach(_write);
      });
    }
  }

  /// Closes the file and renames it to `.1`, moving the older files up and
  /// dropping the oldest.
  ///
  /// A rename can fail when another program holds a log file. The renames
  /// already made are then undone, so no file is lost or left out of
  /// [files], logging carries on in the same file and the next check tries
  /// again.
  Future<void> _roll(File current) async {
    // Closes the file. The next line written opens a new one.
    await _appender.dispose();
    String numbered(int i) => '${current.path}.$i';
    final dropped = File('${current.path}.dropped');
    final moved = <({String from, String to})>[];
    void move(String from, String to) {
      if (File(from).existsSync()) {
        _rename(File(from), to);
        moved.add((from: from, to: to));
      }
    }

    try {
      move(numbered(keptFiles - 1), dropped.path);
      for (var i = keptFiles - 2; i >= 1; i--) {
        move(numbered(i), numbered(i + 1));
      }
      move(current.path, numbered(1));
      // files() lists nothing when the newest file is missing.
      current.createSync();
    } on FileSystemException catch (error) {
      debugPrint('The log file could not be rolled: $error');
      for (final (:from, :to) in moved.reversed) {
        try {
          _rename(File(to), from);
        } on FileSystemException catch (error) {
          debugPrint('A log file could not be moved back: $error');
        }
      }
      return;
    }
    try {
      if (dropped.existsSync()) {
        dropped.deleteSync();
      }
    } on FileSystemException catch (error) {
      debugPrint('The oldest log file could not be deleted: $error');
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
    // getAllLogFiles() walks the rotations from the newest and stops at the
    // first gap, so an older file is only listed when every newer one is still
    // present. The reversed list is oldest first.
    return _appender.getAllLogFiles().reversed.toList();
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
