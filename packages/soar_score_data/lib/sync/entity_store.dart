import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/soar_score_core.dart' as core;

import 'table_mapper.dart';

/// Stores one entity type: how its model becomes a row and back.
///
/// The unit of work and the replicated-change applier find the store by
/// entity type, so a new entity type needs only its store registered.
class EntityStore<T extends Object> {
  EntityStore({
    required this.entityType,
    required TableMapper mapper,
    required T Function(Map<String, Object?> json) decode,
    required Map<String, Object?> Function(T entity) encode,
    this.hasRevision = true,
  }) : _mapper = mapper,
       _decode = decode,
       _encode = encode;

  /// The name used in `MutationRecord.entity_type`.
  final String entityType;

  /// Whether the entity carries a row `revision` the unit of work bumps.
  final bool hasRevision;

  final TableMapper _mapper;
  final T Function(Map<String, Object?> json) _decode;
  final Map<String, Object?> Function(T entity) _encode;

  T decode(Map<String, Object?> json) => _decode(json);

  Map<String, Object?> encode(T entity) => _encode(entity);

  Future<Map<String, Object?>?> findJson(core.Id id) => _mapper.find(id);

  Future<T?> find(core.Id id) async {
    final json = await _mapper.find(id);
    return json == null ? null : _decode(json);
  }

  Future<List<T>> all({String? orderBy}) async => [
    for (final json in await _mapper.all(orderBy: orderBy)) _decode(json),
  ];

  /// The entities whose [column] equals [value], in [orderBy] order.
  ///
  /// [column] is a column name from the schema, never user input.
  Future<List<T>> whereId(
    String column,
    core.Id value, {
    String? orderBy,
    bool forUpdate = false,
  }) async => [
    for (final json in await _mapper.where(
      '$column = ?',
      [Variable<String>(value.value)],
      orderBy: orderBy,
      forUpdate: forUpdate,
    ))
      _decode(json),
  ];

  /// The entities whose [column] is one of [values], in [orderBy] order.
  ///
  /// [column] is a column name from the schema, never user input. Long
  /// lists are read in chunks to stay under the database's variable limit.
  Future<List<T>> whereIdIn(
    String column,
    Iterable<core.Id> values, {
    String? orderBy,
  }) async {
    final ids = values.toSet().toList();
    final found = <T>[];
    for (var start = 0; start < ids.length; start += 400) {
      final chunk = ids.skip(start).take(400).toList();
      final marks = List.filled(chunk.length, '?').join(', ');
      found.addAll([
        for (final json in await _mapper.where('$column IN ($marks)', [
          for (final id in chunk) Variable<String>(id.value),
        ]))
          _decode(json),
      ]);
    }
    return found;
  }

  /// The rows whose [column] is one of [values], as stored JSON; see
  /// [whereIdIn].
  Future<List<Map<String, Object?>>> whereIdInJson(
    String column,
    Iterable<core.Id> values,
  ) async {
    final ids = values.toSet().toList();
    return [
      for (var start = 0; start < ids.length; start += 400)
        ...await _mapper.where(
          '$column IN '
          '(${List.filled((ids.length - start).clamp(0, 400), '?').join(', ')})',
          [
            for (final id in ids.skip(start).take(400))
              Variable<String>(id.value),
          ],
        ),
    ];
  }

  /// The entities whose text [column] equals [value], in [orderBy] order.
  ///
  /// [column] is a column name from the schema, never user input.
  Future<List<T>> whereText(
    String column,
    String value, {
    String? orderBy,
  }) async => [
    for (final json in await _mapper.where('$column = ?', [
      Variable<String>(value),
    ], orderBy: orderBy))
      _decode(json),
  ];

  /// The entities whose id [idColumn] equals [id] and text [textColumn]
  /// equals [text] (when given), in [orderBy] order, from [offset], at most
  /// [limit].
  ///
  /// Column names come from the schema, never user input.
  Future<List<T>> whereIdAndText(
    String idColumn,
    core.Id id, {
    String? textColumn,
    String? text,
    String? orderBy,
    int? limit,
    int? offset,
  }) async => [
    for (final json in await _mapper.where(
      textColumn == null
          ? '$idColumn = ?'
          : '$idColumn = ? AND $textColumn = ?',
      [
        Variable<String>(id.value),
        if (textColumn != null) Variable<String>(text!),
      ],
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    ))
      _decode(json),
  ];

  /// The entities matching a hand-written [whereSql] (with `?` placeholders
  /// for [variables]), in [orderBy] order, from [offset], at most [limit].
  ///
  /// [whereSql] and [orderBy] are built from schema names, never user input;
  /// user text travels only in [variables].
  Future<List<T>> whereSql(
    String whereSql,
    List<Variable> variables, {
    String? orderBy,
    int? limit,
    int? offset,
  }) async => [
    for (final json in await _mapper.where(
      whereSql,
      variables,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    ))
      _decode(json),
  ];

  /// How many entities match [whereSql]; see [whereSql] for its rules.
  Future<int> countWhere(String whereSql, List<Variable> variables) =>
      _mapper.count(whereSql, variables);

  /// The rows whose [column] equals [value], as stored JSON.
  ///
  /// [column] is a column name from the schema, never user input.
  Future<List<Map<String, Object?>>> whereIdJson(
    String column,
    core.Id value,
  ) => _mapper.where('$column = ?', [Variable<String>(value.value)]);

  /// The stored columns' names, as JSON keys.
  Set<String> get columns => _mapper.columns;

  Future<void> upsertJson(Map<String, Object?> json) => _mapper.upsert(json);

  /// Inserts [json], failing when a row with the same key is stored. See
  /// [TableMapper.insert].
  Future<void> insertJson(Map<String, Object?> json) => _mapper.insert(json);

  /// Inserts every row in order, many to a statement. See
  /// [TableMapper.insertAll].
  Future<void> insertAllJson(List<Map<String, Object?>> rows) =>
      _mapper.insertAll(rows);

  /// See [TableMapper.normalize].
  Map<String, Object?> normalize(Map<String, Object?> json) =>
      _mapper.normalize(json);

  /// Inserts the rows not stored yet and leaves stored ones alone; returns how
  /// many were inserted. See [TableMapper.insertMissing].
  Future<int> insertMissingJson(List<Map<String, Object?>> rows) =>
      _mapper.insertMissing(rows);

  /// See [TableMapper.upsertIfRevision].
  Future<bool> upsertJsonIfRevision(
    Map<String, Object?> json,
    int? expectedRevision,
  ) => _mapper.upsertIfRevision(json, expectedRevision);

  Future<bool> remove(core.Id id) => _mapper.remove(id);

  /// Removes every entity whose [column] equals [value]; returns how many.
  Future<int> removeWhereId(String column, core.Id value) =>
      _mapper.removeWhere(column, value);
}
