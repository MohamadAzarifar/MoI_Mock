import 'package:collection/collection.dart';
import 'ngo_models.dart';

/// Deterministic demo payload for journeys / previews (offline).
Map<String, dynamic> buildNgoSampleValues(NgoLookups lookups) {
  NgoCategory cat(String group, [String? prefer]) {
    final all = lookups.byGroup(group);
    if (prefer != null) {
      final hit = all.firstWhereOrNull((c) => c.code == prefer);
      if (hit != null) return hit;
    }
    return all.first;
  }

  final org = cat('NGOTYPE', 'NGOTYPE01');
  final axis = cat('NGOAXIS', 'NGOAXIS01');
  final field =
      lookups.byGroup('NGOAREA').firstWhereOrNull(
        (c) =>
            c.parentCode == axis.code ||
            c.parentCode == null ||
            c.parentCode!.isEmpty,
      ) ??
      cat('NGOAREA');
  final subject =
      lookups.byGroup('NGOSUBJECT').firstWhereOrNull(
        (c) =>
            (c.parentCode == field.code ||
                c.parentCode == null ||
                c.parentCode!.isEmpty) &&
            c.code != 'other',
      ) ??
      cat('NGOSUBJECT');
  final board = cat('MANAGETYPE', 'MANAGETYPE01');
  final scope = cat('SCOPE', 'SCOPE01');
  final month = cat('SOLARMONTH');
  final membership = lookups.byGroup('NGO_membershipType').take(2).toList();
  final finance = lookups.byGroup('NGO_finSourceType').take(2).toList();

  final province =
      lookups.byType('DIVISION03').firstWhereOrNull(
        (g) => g.name.contains('تهران'),
      ) ??
      lookups.byType('DIVISION03').first;
  final city =
      lookups.byType('DIVISION04').firstWhereOrNull(
        (g) => g.parentCode == province.code,
      ) ??
      lookups.byType('DIVISION04').first;
  final district =
      lookups.byType('DIVISION05').firstWhereOrNull(
        (g) => g.parentCode == city.code,
      ) ??
      lookups.byType('DIVISION05').first;

  return {
    'organization': org.ref.toJson(),
    'activityAxis': axis.ref.toJson(),
    'activityField': field.ref.toJson(),
    'activitySubject': subject.ref.toJson(),
    'scope': scope.ref.toJson(),
    'boardType': board.ref.toJson(),
    'activityProvince': province.code,
    'activityCity': city.code,
    'activityDistrict': district.code,
    'ngoName1': 'سمن آزمایشی یک',
    'ngoName2': 'سمن آزمایشی دو',
    'ngoName3': 'سمن آزمایشی سه',
    'ngoObjective': 'هدف آزمایشی برای بهبود مشارکت محلی شهروندان.',
    'ngoExecutive': 'روش اجرایی آزمایشی با کارگروه‌های تخصصی.',
    'ngoReason': 'بیان مساله آزمایشی برای نمایش مسیر ثبت درخواست سمن.',
    'permanentAddress': 'تهران، خیابان آزمایش، پلاک ۱',
    'NGOphnumber': '02112345678',
    'ngoFax': '02112345679',
    'NGOmail': 'test-ngo@example.com',
    'poBox': '1234567890',
    'gamPeriod': month.ref.toJson(),
    'fiscalEnd': month.ref.toJson(),
    'newspaper': 'روزنامه آزمایشی',
    'membershipCondition': 'شرایط عضویت آزمایشی برای مجمع عمومی.',
    'membershipList': membership.map((e) => e.ref.toJson()).toList(),
    'finSourceList': finance.map((e) => e.ref.toJson()).toList(),
    'mainBoard': 7,
    'substitute': 2,
    'mainTrustee': 7,
    'mainInspector': 1,
    'subsInspector': 1,
    'minToMeet': 3,
    'timeToInvite': 15,
    'monthlyMeet': 1,
    'consAbsence': 2,
    'altAbsence': 4,
    'property': 1000000,
    'allowTrans': 10,
  };
}
