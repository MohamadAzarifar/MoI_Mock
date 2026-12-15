import 'ngo_models.dart';

bool evalRule(dynamic rule, Map<String, dynamic> flags, Map<String, dynamic> values) {
  if (rule == true) return true;
  if (rule == false) return false;
  if (rule is String) {
    if (rule == 'else') return true;
    if (rule.startsWith('!')) {
      return flags[rule.substring(1)] != true;
    }
    if (rule.endsWith(' != null')) {
      final key = rule.substring(0, rule.length - ' != null'.length);
      return flags[key] != null;
    }
    return flags[rule] == true;
  }
  if (rule is Map) {
    final field = rule['field'] as String?;
    final equals = rule['equals'];
    if (field == null) return false;
    final current = values[field];
    if (equals is Map) {
      final want = NgoCodeRef(
        equals['group'] as String,
        equals['code'] as String,
      );
      if (current is Map) {
        return NgoCodeRef.fromJson(Map<String, dynamic>.from(current)) == want;
      }
      return false;
    }
    return current == equals;
  }
  return true;
}

bool isVisible(NgoField field, Map<String, dynamic> flags, Map<String, dynamic> values) =>
    evalRule(field.visible ?? true, flags, values);

bool isEditable(NgoField field, Map<String, dynamic> flags, Map<String, dynamic> values) =>
    evalRule(field.editable ?? true, flags, values);

List<NgoOption> resolveOptions({
  required NgoField field,
  required NgoLookups lookups,
  required Map<String, dynamic> flags,
  required Map<String, dynamic> values,
}) {
  final options = field.options;
  if (options == null) return const [];
  final source = options['source'] as String? ?? '';
  var list = <NgoOption>[];
  if (source == 'PublicCategory') {
    final group = options['group'] as String? ?? '';
    var cats = lookups.byGroup(group);
    final dependsOn = options['dependsOn'] as String?;
    final parentFrom = options['parentFrom'] as String?;
    final includeParentless = options['includeParentless'] == true;
    if (dependsOn != null && parentFrom != null) {
      final parent = values[parentFrom];
      String? parentCode;
      String? parentGroup;
      if (parent is Map) {
        parentCode = parent['code'] as String?;
        parentGroup = parent['group'] as String?;
      }
      cats = cats.where((c) {
        if (c.parentCode == null || c.parentCode!.isEmpty) {
          return includeParentless;
        }
        return c.parentCode == parentCode &&
            (parentGroup == null || c.parentGroup == parentGroup);
      }).toList();
    }
    list = cats
        .map(
          (c) => NgoOption(value: '${c.group}:${c.code}', label: c.title, ref: c.ref),
        )
        .toList();
  } else if (source == 'GeoPos') {
    final geoType = options['geoType'] as String? ?? '';
    var geos = lookups.byType(geoType);
    final dependsOn = options['dependsOn'] as String?;
    final parentFrom = options['parentFrom'] as String?;
    if (dependsOn != null && parentFrom != null) {
      final parentCode = values[parentFrom]?.toString();
      geos = geos.where((g) => g.parentCode == parentCode).toList();
    }
    list = geos
        .map((g) => NgoOption(value: g.code, label: g.name))
        .toList();
  }

  List<NgoCodeRef> refsOf(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => NgoCodeRef.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  void applyIncludeExclude(Map<String, dynamic> rule) {
    final include = refsOf(rule['include']);
    final exclude = refsOf(rule['exclude']);
    if (include.isNotEmpty) {
      list = list
          .where((o) => o.ref != null && include.contains(o.ref))
          .toList();
    }
    if (exclude.isNotEmpty) {
      list = list
          .where((o) => o.ref == null || !exclude.contains(o.ref))
          .toList();
    }
  }

  applyIncludeExclude(options);
  final rules = options['rules'] as List? ?? const [];
  for (final raw in rules) {
    final rule = Map<String, dynamic>.from(raw as Map);
    if (evalRule(rule['when'], flags, values)) {
      applyIncludeExclude(rule);
      break;
    }
  }
  return list;
}

/// When a parent changes, clear dependent children declared in the contract.
void clearDependents(
  String changedBind,
  List<NgoField> fields,
  Map<String, dynamic> values,
) {
  for (final field in fields) {
    final depends = field.options?['dependsOn'] as String?;
    if (depends == changedBind) {
      values.remove(field.bind);
      clearDependents(field.bind, fields, values);
    }
  }
}

void applyAutoSelect({
  required NgoField field,
  required List<NgoOption> options,
  required Map<String, dynamic> flags,
  required Map<String, dynamic> values,
}) {
  final rules = field.options?['rules'] as List? ?? const [];
  for (final raw in rules) {
    final rule = Map<String, dynamic>.from(raw as Map);
    if (evalRule(rule['when'], flags, values) &&
        rule['autoSelect'] == true &&
        options.length == 1) {
      final only = options.first;
      values[field.bind] = only.ref?.toJson() ?? only.value;
      return;
    }
  }
}
