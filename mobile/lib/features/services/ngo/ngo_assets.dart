import 'dart:convert';
import 'package:flutter/services.dart';
import 'ngo_models.dart';

class NgoAssets {
  NgoAssets._(this.contract, this.lookups);
  final NgoFormContract contract;
  final NgoLookups lookups;

  static NgoAssets? _cache;

  static Future<NgoAssets> load() async {
    if (_cache != null) return _cache!;
    final formRaw = await rootBundle.loadString(
      'assets/mock/ngo/form_contract.json',
    );
    final lookupsRaw = await rootBundle.loadString(
      'assets/mock/ngo/lookups.json',
    );
    final lookupsJson = jsonDecode(lookupsRaw) as Map<String, dynamic>;
    final categories = (lookupsJson['publicCategories'] as List)
        .map((e) => NgoCategory.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final geo = (lookupsJson['geoPos'] as List)
        .map((e) => NgoGeo.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    _cache = NgoAssets._(NgoFormContract.decode(formRaw), NgoLookups(categories: categories, geo: geo));
    return _cache!;
  }

  /// Test-only: clear cached assets between widget tests if needed.
  static void resetCache() => _cache = null;
}
