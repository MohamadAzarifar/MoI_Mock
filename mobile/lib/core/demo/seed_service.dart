import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/entities/entity.dart';

class SeedService {
  const SeedService();
  Future<List<Entity>> load() async {
    final manifest =
        jsonDecode(
              await rootBundle.loadString('assets/mock/seed_manifest.json'),
            )
            as Map<String, dynamic>;
    final result = <Entity>[];
    for (final file in manifest['files'] as List) {
      final rows =
          jsonDecode(await rootBundle.loadString('assets/mock/$file')) as List;
      result.addAll(
        rows.map((r) => Entity.fromJson(Map<String, dynamic>.from(r as Map))),
      );
    }
    return result;
  }
}
