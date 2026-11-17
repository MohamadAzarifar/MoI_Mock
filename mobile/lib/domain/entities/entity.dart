import 'dart:convert';
import 'package:collection/collection.dart';

/// Immutable, versionable domain document. Nested values are frozen as well.
class Entity {
  Entity(this.kind, this.id, Map<String, dynamic> values)
    : data = _freeze(values) as Map<String, dynamic>;
  final String kind;
  final String id;
  final Map<String, dynamic> data;
  String text(String key, [String fallback = '']) =>
      data[key] as String? ?? fallback;
  int number(String key, [int fallback = 0]) =>
      (data[key] as num?)?.toInt() ?? fallback;
  double decimal(String key, [double fallback = 0]) =>
      (data[key] as num?)?.toDouble() ?? fallback;
  bool flag(String key, [bool fallback = false]) =>
      data[key] as bool? ?? fallback;
  List<dynamic> items(String key) => data[key] as List<dynamic>? ?? const [];
  Map<String, dynamic> object(String key) =>
      data[key] as Map<String, dynamic>? ?? const {};
  String get ownerId => text('ownerId');
  String get title => text('title');
  String get regionId => text('regionId');
  String get status => text('status');
  DateTime date(String key) => DateTime.parse(text(key));
  Entity copy(Map<String, dynamic> changes) =>
      Entity(kind, id, {...data, ...changes});
  Map<String, dynamic> toJson() => {'kind': kind, 'id': id, ...data};
  factory Entity.fromJson(Map<String, dynamic> json) {
    final data = Map<String, dynamic>.from(json)
      ..remove('kind')
      ..remove('id');
    return Entity(json['kind'] as String, json['id'] as String, data);
  }
  static dynamic _freeze(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.unmodifiable(
        value.map((k, v) => MapEntry(k.toString(), _freeze(v))),
      );
    }
    if (value is List) return List<dynamic>.unmodifiable(value.map(_freeze));
    return value;
  }

  @override
  bool operator ==(Object other) =>
      other is Entity &&
      kind == other.kind &&
      id == other.id &&
      const DeepCollectionEquality().equals(data, other.data);
  @override
  int get hashCode =>
      Object.hash(kind, id, const DeepCollectionEquality().hash(data));
  @override
  String toString() => jsonEncode(toJson());
}
