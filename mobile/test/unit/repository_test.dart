import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/data/app_database.dart';
import 'package:moi/data/demo_repository.dart';
import 'package:moi/domain/entities/entity.dart';
import 'package:moi/domain/rules/rules.dart';
import 'package:moi/core/localization/formatters.dart';

Future<List<Entity>> seedData() async {
  final manifest =
      jsonDecode(await File('assets/mock/seed_manifest.json').readAsString())
          as Map;
  final result = <Entity>[];
  for (final file in manifest['files'] as List) {
    final rows =
        jsonDecode(await File('assets/mock/$file').readAsString()) as List;
    result.addAll(
      rows.map((r) => Entity.fromJson(Map<String, dynamic>.from(r as Map))),
    );
  }
  return result;
}

Future<DemoRepository> createRepository() async {
  final r = DemoRepository(
    AppDatabase(NativeDatabase.memory()),
    await seedData(),
  );
  await r.initialize();
  await r.login('USR-DEMO-001');
  return r;
}

void main() {
  late DemoRepository r;
  setUp(() async {
    r = await createRepository();
  });
  tearDown(() async {
    await r.close();
  });
  Future<Entity> issue() => r.createDraft(
    serviceId: 'SRV-001',
    caseType: 'localIssue',
    values: {
      'title': 'گزارش جمع‌آوری پسماند',
      'description': 'چند روز است پسماند خیابان ما جمع‌آوری نشده است.',
      'location': 'خیابان فاطمی، نزدیک تقاطع کارگر',
    },
  );
  test(
    'Persian normalization covers Arabic letters, diacritics, digits and ZWNJ',
    () {
      expect(normalizePersian('كارتابلِ ۱۲٣'), normalizePersian('کارتابل 123'));
      expect(normalizePersian('ثبت\u200cنام'), 'ثبت نام');
    },
  );
  test(
    'state machine validates every transition and reopening explanation',
    () {
      for (final entry in caseTransitions.entries) {
        for (final destination in caseTransitions.keys) {
          if (entry.value.contains(destination)) {
            expect(
              () => validateTransition(
                entry.key,
                destination,
                explanation: 'توضیح کامل برای بازگشایی',
              ),
              returnsNormally,
            );
          } else {
            expect(
              () => validateTransition(entry.key, destination),
              throwsA(isA<DemoFailure>()),
            );
          }
        }
      }
      expect(
        () => validateTransition('resolved', 'underReview'),
        throwsA(isA<DemoFailure>()),
      );
    },
  );
  test('concurrent submission is atomic and idempotent', () async {
    final d = await issue();
    final before = r.myCases.length;
    final notes = r.all('notification').length;
    final results = await Future.wait([
      r.submitDraft(d.id, confirmed: true),
      r.submitDraft(d.id, confirmed: true),
    ]);
    expect(results[0].id, results[1].id);
    expect(results[0].id, isNot('CASE-DEMO-000218'));
    expect(r.myCases.length, before + 1);
    expect(r.all('notification').length, notes + 1);
    expect(
      r.all('issue').where((e) => e.text('caseId') == results[0].id).length,
      1,
    );
    expect(r.timeline(results[0].id).length, 1);
  });
  test('confirmation and incident acknowledgement are mandatory', () async {
    final d = await issue();
    final before = r.myCases.length;
    await expectLater(
      r.submitDraft(d.id, confirmed: false),
      throwsA(isA<DemoFailure>()),
    );
    expect(r.myCases.length, before);
    final incident = await r.createDraft(
      caseType: 'incidentDemo',
      values: {
        'title': 'حادثه',
        'description': 'شرح کامل حادثه',
      },
    );
    await expectLater(
      r.submitDraft(incident.id, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
  });
  test('discarding a proposal never submits it', () async {
    final d = await issue();
    final count = r.myCases.length;
    await r.discardDraft(d.id, confirmed: true);
    await expectLater(
      r.submitDraft(d.id, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    expect(r.myCases.length, count);
  });
  test(
    'routing is explainable and ambiguous category stays unassigned',
    () async {
      final d = await issue();
      expect(r.routing(d).authorityId, 'AUTH-TEH-MUN-D06');
      expect(r.routing(d).explanation, isNotEmpty);
      expect(r.routing(d.copy({'category': 'unknown'})).needsHumanReview, true);
    },
  );
  test('poll vote is unique and results derived from votes', () async {
    final initial = r.pollResults('POLL-001');
    await r.vote('POLL-001', 0, confirmed: true);
    expect(r.pollResults('POLL-001')[0], initial[0] + 1);
    await expectLater(
      r.vote('POLL-001', 1, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    await expectLater(
      r.vote('POLL-002', 1, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
  });
  test('booking capacity, reschedule and repeated cancellation', () async {
    await expectLater(
      r.bookAppointment('SLOT-001-0', 'SRV-003', confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    final a = await r.bookAppointment('SLOT-001-1', 'SRV-003', confirmed: true);
    expect(r.get('slot', 'SLOT-001-1')!.number('reserved'), 1);
    await r.bookAppointment(
      'SLOT-001-2',
      'SRV-003',
      appointmentId: a.id,
      confirmed: true,
    );
    expect(r.get('slot', 'SLOT-001-1')!.number('reserved'), 0);
    expect(r.get('slot', 'SLOT-001-2')!.number('reserved'), 1);
    await r.cancelAppointment(a.id, confirmed: true);
    await r.cancelAppointment(a.id, confirmed: true);
    expect(r.get('slot', 'SLOT-001-2')!.number('reserved'), 0);
  });
  test(
    'failed payment has no receipt and retry produces one success',
    () async {
      final d = await r.createDraft(serviceId: 'SRV-015');
      final balanceBefore = r.currentWallet!.number('balance');
      await r.configure({'paymentFails': true});
      final fail = await r.pay(d.id, confirmed: true);
      expect(fail.status, 'failed');
      expect(fail.text('receiptNumber'), isEmpty);
      expect(r.currentWallet!.number('balance'), balanceBefore);
      await r.configure({'paymentFails': false});
      final success = await r.pay(d.id, confirmed: true);
      final repeated = await r.pay(d.id, confirmed: true);
      expect(success.id, repeated.id);
      expect(success.text('receiptNumber'), isNotEmpty);
      expect(
        r.currentWallet!.number('balance'),
        balanceBefore - success.number('amount'),
      );
    },
  );
  test('wallet top-up credits balance and pay debits', () async {
    expect(r.currentWallet, isNotNull);
    expect(r.get('wallet', 'WAL-DEMO-001'), isNotNull);
    expect(r.all('payment'), isNotEmpty);
    final before = r.currentWallet!.number('balance');
    final topUp = await r.topUp(100000, confirmed: true);
    expect(topUp.status, 'success');
    expect(topUp.text('type'), 'topUp');
    expect(r.currentWallet!.number('balance'), before + 100000);
    final d = await r.createDraft(serviceId: 'SRV-015');
    final paid = await r.pay(d.id, confirmed: true);
    expect(paid.status, 'success');
    expect(
      r.currentWallet!.number('balance'),
      before + 100000 - paid.number('amount'),
    );
  });
  test('frozen wallet blocks top-up and pay', () async {
    await r.setWalletFrozen(true);
    await expectLater(
      r.topUp(100000, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    final d = await r.createDraft(serviceId: 'SRV-015');
    await expectLater(
      r.pay(d.id, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    await r.setWalletFrozen(false);
  });
  test('insufficient balance fails fee without debit', () async {
    await r.login('USR-DEMO-002');
    final before = r.currentWallet!.number('balance');
    expect(before, lessThan(150000));
    final d = await r.createDraft(serviceId: 'SRV-015');
    final fail = await r.pay(d.id, confirmed: true);
    expect(fail.status, 'failed');
    expect(r.currentWallet!.number('balance'), before);
  });
  test('unpaid fee drafts exclude already paid seed draft', () async {
    final unpaidIds = r.unpaidFeeDrafts().map((e) => e.id).toSet();
    expect(unpaidIds, contains('DRF-DEMO-000015'));
    expect(unpaidIds, isNot(contains('DRF-DEMO-000014')));
  });
  test(
    'owner isolation covers reads, writes, drafts and notifications',
    () async {
      final d = await issue();
      await r.login('USR-DEMO-002');
      expect(r.caseById('CASE-DEMO-000218'), isNull);
      expect(r.timeline('CASE-DEMO-000218'), isEmpty);
      expect(r.get('draft', d.id), isNull);
      expect(r.all('notification'), isEmpty);
      await expectLater(
        r.submitDraft(d.id, confirmed: true),
        throwsA(isA<DemoFailure>()),
      );
      await expectLater(
        r.transitionCase('CASE-DEMO-000218', 'underReview'),
        throwsA(isA<DemoFailure>()),
      );
      expect(r.myCases.length, 1);
    },
  );
  test('case information updates source status and timeline', () async {
    await r.provideInformation(
      'CASE-DEMO-000112',
      'توضیح تکمیلی کامل برای بررسی درخواست',
    );
    expect(r.caseById('CASE-DEMO-000112')!.status, 'underReview');
    expect(r.caseById('CASE-DEMO-000112')!.text('actionDescription'), '');
    expect(
      r.timeline('CASE-DEMO-000112').last.text('type'),
      'CaseInformationProvided',
    );
  });
  test('clock changes expiration without using wall clock', () async {
    expect(
      r.clock.expired(r.get('alert', 'ALERT-001')!.text('validUntil')),
      false,
    );
    await r.advanceTime(3 * 24 * 60);
    expect(
      r.clock.expired(r.get('alert', 'ALERT-001')!.text('validUntil')),
      true,
    );
    expect(displayDate('2026-11-17T05:30:00Z'), '۱۴۰۵/۰۸/۲۶');
  });
  test('forced failure rolls back and recovery preserves data', () async {
    final d = await issue();
    final before = r.myCases.length;
    await r.configure({'forcedError': 'case'});
    await expectLater(
      r.submitDraft(d.id, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    expect(r.myCases.length, before);
    expect(r.get('draft', d.id)!.status, 'draft');
    await r.configure({'forcedError': ''});
    await r.submitDraft(d.id, confirmed: true);
    expect(r.myCases.length, before + 1);
  });
  test(
    'reset restores canonical identifiers and region separately from residence',
    () async {
      await r.selectRegion('TEH-CITY-D02');
      expect(r.profile!.text('residenceRegionId'), 'TEH-CITY-D06');
      expect(r.local('center').length, 2);
      final d = await issue();
      await r.submitDraft(d.id, confirmed: true);
      await r.advanceTime(5000);
      await r.reset(confirmed: true);
      expect(r.myCases.length, 4);
      expect(r.caseById('CASE-DEMO-000218')!.status, 'submitted');
      expect(r.regionId, 'TEH-CITY-D06');
      expect(r.clock.offsetMinutes, 0);
      expect(r.all('conversation'), isEmpty);
    },
  );
  test('volunteer repeated enroll and cancel conserve capacity', () async {
    final before = r.get('campaign', 'VOL-001')!.number('registered');
    await r.enroll('VOL-001', confirmed: true);
    await r.enroll('VOL-001', confirmed: true);
    expect(r.get('campaign', 'VOL-001')!.number('registered'), before + 1);
    await r.enroll('VOL-001', confirmed: true, cancel: true);
    await r.enroll('VOL-001', confirmed: true, cancel: true);
    expect(r.get('campaign', 'VOL-001')!.number('registered'), before);
    await expectLater(
      r.enroll('VOL-002', confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
  });
  test(
    'immutable documents reject nested mutations and have value equality',
    () {
      final e = Entity('a', 'b', {
        'nested': {'x': 1},
        'list': [1],
      });
      expect(() => e.object('nested')['x'] = 2, throwsUnsupportedError);
      expect(() => e.items('list').add(2), throwsUnsupportedError);
      expect(
        e,
        Entity('a', 'b', {
          'nested': {'x': 1},
          'list': [1],
        }),
      );
    },
  );
  test('SQLite persists across repository restart', () async {
    await r.close();
    final directory = await Directory.systemTemp.createTemp('citizen-test-');
    final file = File('${directory.path}/demo.sqlite');
    final seed = await seedData();
    final first = DemoRepository(AppDatabase(NativeDatabase(file)), seed);
    await first.initialize();
    await first.login('USR-DEMO-001');
    final d = await first.createDraft(
      values: {
        'title': 'درخواست پایدار',
        'description': 'شرح کامل برای بررسی ماندگاری اطلاعات',
      },
    );
    final c = await first.submitDraft(d.id, confirmed: true);
    await first.close();
    final second = DemoRepository(AppDatabase(NativeDatabase(file)), seed);
    await second.initialize();
    expect(second.caseById(c.id)!.title, 'درخواست پایدار');
    expect(second.timeline(c.id).length, 1);
    await second.close();
    await directory.delete(recursive: true);
  });
  test('stale seedVersion reseeds MoI catalog and keeps session', () async {
    await r.close();
    final db = AppDatabase(NativeDatabase.memory());
    final seed = await seedData();
    final stale = {
      for (final e in seed)
        '${e.kind}/${e.id}': e.kind == 'settings' && e.id == 'app'
            ? e.copy({'seedVersion': 1, 'userId': 'USR-DEMO-001', 'onboarded': true})
            : e,
    };
    // Drop MoI apply services so the catalog looks like the pre-v2 install.
    stale.removeWhere(
      (key, value) =>
          value.kind == 'service' && value.text('target') == 'apply',
    );
    await db.commit({}, stale);
    final upgraded = DemoRepository(db, seed);
    await upgraded.initialize();
    expect(upgraded.settings.number('seedVersion'), DemoRepository.currentSeedVersion);
    expect(upgraded.signedIn, isTrue);
    expect(upgraded.userId, 'USR-DEMO-001');
    expect(
      upgraded.all('service').where((e) => e.text('domain') == 'ngo').length,
      11,
    );
    expect(upgraded.get('service', 'SRV-002')!.text('target'), 'apply');
    await upgraded.close();
  });
  test(
    'timeline remains ordered when several events share a timestamp',
    () async {
      const id = 'CASE-DEMO-000218';
      await r.transitionCase(id, 'underReview');
      await r.transitionCase(id, 'resolved');
      final events = r.timeline(id);
      expect(events.length, 3);
      expect(events.map((e) => e.status).toList(), [
        'submitted',
        'underReview',
        'resolved',
      ]);
      expect(
        r.timeline(id).map((e) => e.id).toList(),
        events.map((e) => e.id).toList(),
      );
    },
  );
  test('urban district create update delete and block selected delete', () async {
    final created = await r.createUrbanDistrict(
      title: 'تهران، منطقه سفارشی',
      parentId: 'TEH-CITY',
    );
    expect(created.text('level'), 'urbanDistrict');
    expect(created.text('parentId'), 'TEH-CITY');
    expect(r.get('region', created.id)!.title, 'تهران، منطقه سفارشی');

    await r.selectRegion(created.id);
    expect(r.regionId, created.id);

    await r.updateUrbanDistrict(
      created.id,
      title: 'تهران، منطقه ویرایش‌شده',
      parentId: 'ISF-CITY',
    );
    expect(r.get('region', created.id)!.title, 'تهران، منطقه ویرایش‌شده');
    expect(r.get('region', created.id)!.text('parentId'), 'ISF-CITY');

    await expectLater(
      r.deleteUrbanDistrict(created.id, confirmed: true),
      throwsA(isA<DemoFailure>()),
    );
    expect(r.get('region', created.id), isNotNull);

    await r.selectRegion('TEH-CITY-D02');
    await r.deleteUrbanDistrict(created.id, confirmed: true);
    expect(r.get('region', created.id), isNull);

    await expectLater(
      r.createUrbanDistrict(title: 'بدون شهر', parentId: 'TEH'),
      throwsA(isA<DemoFailure>()),
    );
    await expectLater(
      r.updateUrbanDistrict(
        'TEH-CITY-D02',
        title: 'عنوان',
        parentId: 'TEH',
      ),
      throwsA(isA<DemoFailure>()),
    );
  });
}
