import '../../../core/localization/catalog.dart';
import 'ngo_models.dart';
import 'ngo_rules.dart';

Object? _scalar(dynamic value) {
  if (value is Map) return value;
  if (value is List) return value;
  return value?.toString();
}

bool _isEmpty(dynamic value) {
  if (value == null) return true;
  if (value is String) return value.trim().isEmpty;
  if (value is List) return value.isEmpty;
  if (value is Map) return value.isEmpty;
  return false;
}

String? validateNgoField(
  NgoField field,
  dynamic value, {
  required Map<String, dynamic> flags,
  required Map<String, dynamic> values,
}) {
  if (!isVisible(field, flags, values) || !isEditable(field, flags, values)) {
    return null;
  }
  final empty = _isEmpty(value);
  if (field.required && empty) return L.message768;
  for (final raw in field.validators) {
    final v = Map<String, dynamic>.from(raw as Map);
    switch (v['type']) {
      case 'required':
        if (empty) return L.message768;
      case 'max-length':
        final max = int.tryParse('${v['value']}') ?? 0;
        if (!empty && value.toString().length > max) return L.message769;
      case 'email':
        if (!empty &&
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.toString())) {
          return L.message766;
        }
      case 'number':
        if (empty) break;
        final n = num.tryParse(value.toString());
        if (n == null) return L.message765;
        if (v['integer'] == 'true' && n != n.roundToDouble()) {
          return L.message765;
        }
        final min = num.tryParse('${v['minimum-value'] ?? ''}');
        final max = num.tryParse('${v['maximum-value'] ?? ''}');
        if (min != null && n < min) return L.message765;
        if (max != null && n > max) return L.message765;
    }
  }
  return null;
}

/// Partner/demo numeric ranges for board composition (see sample-flow README).
const ngoBoardCountRanges = <String, (int, int)>{
  'mainBoard': (5, 20),
  'substitute': (2, 5),
  'mainTrustee': (7, 50),
  'mainInspector': (1, 3),
  'subsInspector': (1, 3),
};

/// Field-keyed extra validation (ranges, phones, cross-field rules).
Map<String, String> validateExtraFieldErrors(Map<String, dynamic> values) {
  final errors = <String, String>{};
  final n1 = values['ngoName1']?.toString().trim() ?? '';
  final n2 = values['ngoName2']?.toString().trim() ?? '';
  final n3 = values['ngoName3']?.toString().trim() ?? '';
  if ([n1, n2, n3].every((e) => e.isNotEmpty) &&
      {n1, n2, n3}.length < 3) {
    errors['ngoName1'] = L.message764;
  }
  for (final entry in ngoBoardCountRanges.entries) {
    final v = values[entry.key];
    if (v == null || '$v'.isEmpty) continue;
    final n = int.tryParse('$v');
    final min = entry.value.$1;
    final max = entry.value.$2;
    if (n == null || n < min || n > max) {
      errors[entry.key] = L.message765;
    }
  }
  for (final key in ['minToMeet', 'timeToInvite']) {
    final n = int.tryParse('${values[key] ?? ''}');
    if (n != null && n < 1) {
      errors[key] = L.message765;
    }
  }
  for (final key in ['NGOphnumber', 'ngoFax']) {
    final raw = values[key]?.toString() ?? '';
    if (raw.isEmpty) continue;
    if (!RegExp(r'^0\d{10}$').hasMatch(raw.replaceAll(RegExp(r'\D'), ''))) {
      errors[key] = L.message767;
    }
  }
  final subject = values['activitySubject'];
  if (subject is Map && subject['code'] == 'other') {
    final text = values['ngoSubject']?.toString().trim() ?? '';
    if (text.length < 3) errors['ngoSubject'] = L.message768;
  }
  final board = values['boardType'];
  if (board is Map && board['code'] == 'MANAGETYPE01') {
    if ((values['membershipCondition']?.toString().trim() ?? '').isEmpty) {
      errors['membershipCondition'] = L.message768;
    }
    final list = values['membershipList'];
    if (list is! List || list.isEmpty) {
      errors['membershipList'] = L.message768;
    }
  }
  return errors;
}

String? validateExtraRules(Map<String, dynamic> values) {
  final errors = validateExtraFieldErrors(values);
  return errors.isEmpty ? null : errors.values.first;
}

Map<String, String> validateStepFields({
  required List<NgoField> fields,
  required Iterable<String> binds,
  required Map<String, dynamic> flags,
  required Map<String, dynamic> values,
}) {
  final errors = <String, String>{};
  for (final field in fields.where((f) => binds.contains(f.bind))) {
    final error = validateNgoField(
      field,
      _scalar(values[field.bind]),
      flags: flags,
      values: values,
    );
    if (error != null) errors[field.bind] = error;
  }
  return errors;
}

/// Payload keys accepted by the partner POST /requests contract (37 fields).
const ngoPayloadBinds = {
  'organization',
  'activityAxis',
  'activityField',
  'activitySubject',
  'scope',
  'boardType',
  'activityDistrict',
  'ngoName1',
  'ngoName2',
  'ngoName3',
  'ngoSubject',
  'ngoObjective',
  'ngoExecutive',
  'ngoReason',
  'permanentAddress',
  'NGOphnumber',
  'ngoFax',
  'NGOmail',
  'poBox',
  'gamPeriod',
  'newspaper',
  'membershipCondition',
  'mainBoard',
  'substitute',
  'mainTrustee',
  'mainInspector',
  'subsInspector',
  'minToMeet',
  'timeToInvite',
  'monthlyMeet',
  'consAbsence',
  'altAbsence',
  'property',
  'allowTrans',
  'fiscalEnd',
  'membershipList',
  'finSourceList',
};

Map<String, dynamic> ngoPayload(Map<String, dynamic> values) {
  final out = <String, dynamic>{};
  for (final key in ngoPayloadBinds) {
    if (!values.containsKey(key)) continue;
    final v = values[key];
    if (v == null) continue;
    if (v is String && v.isEmpty) continue;
    if (v is List && v.isEmpty) continue;
    out[key] = v;
  }
  return out;
}
