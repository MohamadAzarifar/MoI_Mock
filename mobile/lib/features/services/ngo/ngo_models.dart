import 'dart:convert';

class NgoCodeRef {
  const NgoCodeRef(this.group, this.code);
  final String group;
  final String code;
  Map<String, String> toJson() => {'group': group, 'code': code};
  factory NgoCodeRef.fromJson(Map<String, dynamic> json) =>
      NgoCodeRef(json['group'] as String, json['code'] as String);
  @override
  bool operator ==(Object other) =>
      other is NgoCodeRef && other.group == group && other.code == code;
  @override
  int get hashCode => Object.hash(group, code);
}

class NgoCategory {
  const NgoCategory({
    required this.group,
    required this.code,
    required this.title,
    this.parentGroup,
    this.parentCode,
    this.active = true,
    this.ordering = 0,
  });
  final String group, code, title;
  final String? parentGroup, parentCode;
  final bool active;
  final int ordering;
  NgoCodeRef get ref => NgoCodeRef(group, code);
  factory NgoCategory.fromJson(Map<String, dynamic> json) => NgoCategory(
    group: json['group'] as String,
    code: json['code'] as String,
    title: json['title'] as String,
    parentGroup: json['parentGroup'] as String?,
    parentCode: json['parentCode'] as String?,
    active: json['active'] as bool? ?? true,
    ordering: (json['ordering'] as num?)?.toInt() ?? 0,
  );
}

class NgoGeo {
  const NgoGeo({
    required this.code,
    required this.name,
    required this.geoType,
    this.parentCode,
    this.active = true,
    this.ordering = 0,
  });
  final String code, name, geoType;
  final String? parentCode;
  final bool active;
  final int ordering;
  factory NgoGeo.fromJson(Map<String, dynamic> json) => NgoGeo(
    code: json['code'] as String,
    name: json['name'] as String,
    geoType: json['geoType'] as String,
    parentCode: json['parentCode'] as String?,
    active: json['active'] as bool? ?? true,
    ordering: (json['ordering'] as num?)?.toInt() ?? 0,
  );
}

class NgoLookups {
  const NgoLookups({required this.categories, required this.geo});
  final List<NgoCategory> categories;
  final List<NgoGeo> geo;
  List<NgoCategory> byGroup(String group) =>
      categories.where((c) => c.group == group && c.active).toList()
        ..sort((a, b) => a.ordering.compareTo(b.ordering));
  List<NgoGeo> byType(String geoType) =>
      geo.where((g) => g.geoType == geoType && g.active).toList()
        ..sort((a, b) => a.ordering.compareTo(b.ordering));
}

class NgoField {
  NgoField(this.data);
  final Map<String, dynamic> data;
  String get name => data['name'] as String? ?? '';
  String get bind => data['bind'] as String? ?? '';
  String get widget => data['widget'] as String? ?? 'textfield';
  String? get label => data['label'] as String?;
  String get tab => data['tab'] as String? ?? '';
  bool get required => data['required'] as bool? ?? false;
  dynamic get visible => data['visible'];
  dynamic get editable => data['editable'];
  List<dynamic> get validators => data['validators'] as List? ?? const [];
  Map<String, dynamic>? get options =>
      data['options'] == null
          ? null
          : Map<String, dynamic>.from(data['options'] as Map);
  String? get calendar => data['calendar'] as String?;
}

class NgoFormContract {
  NgoFormContract(this.data);
  final Map<String, dynamic> data;
  String get contractVersion => data['contractVersion'] as String? ?? '';
  Map<String, dynamic> get flags =>
      Map<String, dynamic>.from(data['flags'] as Map? ?? const {});
  List<NgoField> get fields =>
      (data['fields'] as List? ?? const [])
          .map((e) => NgoField(Map<String, dynamic>.from(e as Map)))
          .toList();
  List<Map<String, dynamic>> get actions =>
      (data['actions'] as List? ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  static NgoFormContract decode(String raw) =>
      NgoFormContract(Map<String, dynamic>.from(jsonDecode(raw) as Map));
}

class NgoOption {
  const NgoOption({required this.value, required this.label, this.ref});
  final String value;
  final String label;
  final NgoCodeRef? ref;
}
