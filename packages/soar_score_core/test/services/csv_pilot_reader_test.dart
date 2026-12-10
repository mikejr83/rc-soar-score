import 'dart:convert';

import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  const reader = CsvPilotReader();

  List<String> codes(PilotImportDraft d) => [
    for (final w in d.warnings) w.code,
  ];

  test('reads every column, in any order and header case', () {
    final draft = reader.read(
      'Country,Last Name,first-name,EMAIL,FAI_Number,National_ID,Club,City,State\n'
      'USA,Smith,Ann,ann@example.com,F123,N9,Soar Club,Reno,NV\n',
    );
    expect(draft.warnings, isEmpty);
    final p = draft.pilots.single;
    expect(p.firstName, 'Ann');
    expect(p.lastName, 'Smith');
    expect(p.email, 'ann@example.com');
    expect(p.faiNumber, 'F123');
    expect(p.nationalOrgId, 'N9');
    expect(p.club, 'Soar Club');
    expect(p.city, 'Reno');
    expect(p.state, 'NV');
    expect(p.country, 'United States');
    expect(p.sourceRow, 2);
    expect(p.sourcePilotNo, isNull);
  });

  test('refuses a file with a quoted cell that is never closed', () {
    final draft = reader.read(
      'first_name,last_name,club\n'
      'Ann,Smith,"Soar Club\n'
      'Bob,Jones,Other\n',
    );
    expect(draft.pilots, isEmpty);
    expect(codes(draft), contains(PilotImportWarning.csvUnreadable));
  });

  test('accepts a byte order mark, CRLF, quotes and blank lines', () {
    final draft = reader.read(
      '﻿first_name,last_name,club\r\n'
      '"Ann","Smith, Jr.","Club ""A"""\r\n'
      '\r\n'
      ',,\r\n'
      'Bob,Jones,\r\n',
    );
    expect(draft.pilots.map((p) => p.lastName), ['Smith, Jr.', 'Jones']);
    expect(draft.pilots.first.club, 'Club "A"');
    expect(draft.pilots.last.club, isNull);
    expect(draft.pilots.last.sourceRow, 5);
  });

  group('row numbers are the lines the records start on', () {
    const pad = '\n\n,,\n \n';

    test('after blank lines and empty records', () {
      final draft = reader.read(
        'first_name,last_name\nAnn,Smith$pad${'Bob,Jones\n'}',
      );
      expect(draft.pilots.map((p) => p.sourceRow), [2, 6]);
    });

    test('for a skipped row', () {
      final draft = reader.read(
        'first_name,last_name\nAnn,Smith$pad${'Bob,\n'}',
      );
      expect(draft.skipped.single.sourceRow, 6);
    });

    test('for an invalid email and a duplicate', () {
      final draft = reader.read(
        'first_name,last_name,email\nAnn,Smith,a@x.com$pad'
        'Ann,Smith,a@x.com\nBob,Lee,bad\n',
      );
      expect(draft.pilots[1].sourceRow, 6);
      expect(draft.pilots[2].warnings.single.sourceRow, 7);
      final matches = const PilotImportMatcher().match(draft.pilots, const []);
      expect(matches[1].duplicateOfSourceRow, 2);
    });

    test('after a quoted cell that spans lines (CRLF and a BOM)', () {
      final draft = reader.read(
        '\uFEFFfirst_name,last_name,club\r\n'
        'Ann,Smith,"North\r\nField"\r\n'
        '\r\n'
        'Bob,Jones,\r\n',
      );
      expect(draft.pilots.map((p) => p.sourceRow), [2, 5]);
      expect(draft.pilots.first.club, 'North\r\nField');
    });

    test('after a quoted cell with a lone carriage return', () {
      final draft = reader.read(
        'first_name,last_name,club\rAnn,Smith,"North\rField"\rBob,\rCy,Lee,x',
      );
      expect(draft.pilots.map((p) => p.sourceRow), [2, 5]);
      expect(draft.skipped.single.sourceRow, 4);
      expect(draft.pilots.first.club, 'North\rField');
    });

    test('with a lone carriage return as the line ending', () {
      final draft = reader.read('first_name,last_name\rAnn,Smith\r\rBob,Lee');
      expect(draft.pilots.map((p) => p.sourceRow), [2, 4]);
    });
  });

  test('detects semicolon and tab delimiters', () {
    for (final d in [';', '\t']) {
      final draft = reader.read(
        'first_name${d}last_name${d}club\nAnn${d}Smith${d}A,B\n',
      );
      expect(draft.pilots.single.club, 'A,B', reason: 'delimiter "$d"');
    }
  });

  test('skips a row without both names and says which row', () {
    final draft = reader.read('first_name,last_name\nAnn,\n,Jones\nBob,Lee\n');
    expect(draft.pilots.single.firstName, 'Bob');
    expect(draft.skipped.map((s) => s.sourceRow), [2, 3]);
    expect(draft.skipped.map((s) => s.reason).toSet(), {
      PilotImportWarning.missingName,
    });
  });

  test('blanks a bad email or unknown country with a row warning', () {
    final draft = reader.read(
      'first_name,last_name,email,country\nAnn,Smith,nope,Atlantis\n',
    );
    final p = draft.pilots.single;
    expect(p.email, isNull);
    expect(p.country, isNull);
    expect(p.warnings.map((w) => w.code), [
      PilotImportWarning.emailInvalid,
      PilotImportWarning.countryUnknown,
    ]);
    expect(p.warnings.every((w) => w.sourceRow == 2), isTrue);
  });

  test('accepts an English country name or a three-letter code', () {
    final draft = reader.read(
      'first_name,last_name,country\nA,B,Germany\nC,D,fra\n',
    );
    expect(draft.pilots.map((p) => p.country), ['Germany', 'France']);
  });

  test('treats 0 as no FAI or national number', () {
    final draft = reader.read(
      'first_name,last_name,fai_number,national_id\nA,B,0,00\n',
    );
    expect(draft.pilots.single.faiNumber, isNull);
    expect(draft.pilots.single.nationalOrgId, isNull);
  });

  test('keeps duplicate people for the matcher to flag', () {
    final draft = reader.read(
      'first_name,last_name,email\nAnn,Smith,a@x.com\nAnn,Smith,a@x.com\n',
    );
    expect(draft.pilots, hasLength(2));
    final matches = const PilotImportMatcher().match(draft.pilots, const []);
    expect(matches.last.isDuplicateInFile, isTrue);
  });

  test('lists unused columns without failing', () {
    final draft = reader.read('first_name,last_name,phone\nA,B,555\n');
    expect(codes(draft), [PilotImportWarning.csvUnknownColumns]);
    expect(draft.warnings.single.detail, 'phone');
    expect(draft.pilots, hasLength(1));
  });

  test('counts only populated values of imported pilots as left out', () {
    final draft = reader.read(
      'first_name,last_name,phone,notes,fax\n'
      'A,B,555,,\n'
      'C,D,,hi,\n'
      'E,,999,x,\n'
      'F,G,777,,\n',
    );
    expect(draft.warnings.single.detail, 'phone, notes, fax');
    expect(draft.droppedFieldCounts, {'phone': 2, 'notes': 1});
  });

  test('a repeated unused header is listed and counted once', () {
    final draft = reader.read(
      'first_name,last_name,phone,phone\nA,B,555,555b\n',
    );
    expect(draft.warnings.single.detail, 'phone');
    expect(draft.droppedFieldCounts, {'phone': 1});
  });

  test('refuses an empty file, a missing required column and no rows', () {
    expect(codes(reader.read('')), [PilotImportWarning.csvEmpty]);
    expect(codes(reader.read('\n ,, \n')), [PilotImportWarning.csvEmpty]);
    final missing = reader.read('first_name,email\nA,a@x.com\n');
    expect(codes(missing), [PilotImportWarning.csvMissingColumn]);
    expect(missing.warnings.single.detail, 'last_name');
    expect(missing.pilots, isEmpty);
    expect(reader.read('first_name,last_name\n').pilots, isEmpty);
  });

  test('refuses more than 200 rows but accepts exactly 200', () {
    String file(int n) =>
        'first_name,last_name\n${[for (var i = 0; i < n; i++) 'A$i,B$i'].join('\n')}\n';
    expect(reader.read(file(200)).pilots, hasLength(200));
    final over = reader.read(file(201));
    expect(codes(over), [PilotImportWarning.csvTooManyRows]);
    expect(over.warnings.single.detail, '201');
    expect(over.pilots, isEmpty);
  });

  test('refuses a file over the size limit', () {
    final big = 'first_name,last_name\nA,${'x' * CsvPilotReader.maxBytes}\n';
    expect(codes(reader.read(big)), [PilotImportWarning.csvTooLarge]);
  });

  test('reads bytes as UTF-8 and refuses oversized or invalid bytes', () {
    final ok = reader.readBytes(
      utf8.encode('first_name,last_name\nZoë,Müller\n'),
    );
    expect(ok.pilots.single.firstName, 'Zoë');
    expect(
      codes(reader.readBytes(List.filled(CsvPilotReader.maxBytes + 1, 65))),
      [PilotImportWarning.csvTooLarge],
    );
    expect(codes(reader.readBytes([0xff, 0xfe, 0x41])), [
      PilotImportWarning.csvUnreadable,
    ]);
  });
}
