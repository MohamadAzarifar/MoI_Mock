import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/core/localization/catalog.dart';
import 'package:moi/core/localization/formatters.dart';
import 'package:moi/data/demo_repository.dart';
import 'package:moi/core/design_system/components.dart' show InfoCard;
import 'package:moi/features/services/ngo/ngo_assets.dart';
import 'package:moi/features/services/ngo/ngo_sample_values.dart';
import 'package:moi/features/services/ngo/ngo_steps.dart';
import 'helpers.dart';

void registerJourneys({Future<DemoRepository> Function()? create}) {
  void journey(
    String name,
    Future<void> Function(WidgetTester, DemoRepository) body, {
    String route = '/home',
    bool signedIn = true,
  }) {
    testWidgets(name, (tester) async {
      final repo = await mountApp(
        tester,
        route: route,
        signedIn: signedIn,
        create: create,
      );
      try {
        await body(tester, repo);
        expect(tester.takeException(), isNull);
      } finally {
        await unmountApp(tester, repo);
      }
    });
  }

  Future<void> chat(WidgetTester tester, String text) async {
    for (var i = 0; i < 30; i++) {
      await settle(tester);
      if (tester
              .widget<IconButton>(find.byKey(const Key('chat-send')))
              .onPressed !=
          null) {
        break;
      }
    }
    expect(
      tester.widget<IconButton>(find.byKey(const Key('chat-send'))).onPressed,
      isNotNull,
    );
    await tester.enterText(find.byKey(const Key('chat-input')), text);
    await tapKey(tester, 'chat-send');
  }

  Future<void> finishForm(
    WidgetTester tester, {
    String title = 'درخواست اطلاعات محله',
    String description = 'شرح کامل برای دریافت اطلاعات خدمات محلی',
  }) async {
    await tester.enterText(find.byKey(const Key('field-title')), title);
    await tapText(tester, 'شرایط خدمت را خوانده‌ام.');
    await tapKey(tester, 'next-step');
    await tester.enterText(
      find.byKey(const Key('field-description')),
      description,
    );
    await tapKey(tester, 'next-step');
    await tapKey(tester, 'next-step');
    await tapKey(tester, 'confirm-draft');
    await tapKey(tester, 'submit-draft');
  }

  journey(
    'J-01 login, explicit region selection and profile consistency',
    (tester, repo) async {
      await tapKey(tester, 'login-sso');
      await tester.pump(const Duration(milliseconds: 900));
      await settle(tester);
      expect(find.text('انتخاب منطقه'), findsWidgets);
      final regionCard = find.ancestor(
        of: find.text('تهران، منطقه ۲'),
        matching: find.byType(InfoCard),
      );
      await reveal(tester, regionCard);
      await tester.tap(
        find.descendant(
          of: regionCard,
          matching: find.widgetWithText(FilledButton, 'انتخاب منطقه'),
        ),
      );
      await settle(tester);
      expect(repo.regionId, 'TEH-CITY-D02');
      expect(find.text('اخبار و اطلاعیه‌ها'), findsWidgets);
      await go(tester, '/profile');
      expect(find.text('محمد رضایی'), findsOneWidget);
      expect(find.text('تهران، منطقه ۲'), findsWidgets);
      expect(repo.profile!.text('residenceRegionId'), 'TEH-CITY-D06');
    },
    route: '/welcome',
    signedIn: false,
  );
  journey('J-02 search, autosaved draft, review, one receipt and inbox', (
    tester,
    repo,
  ) async {
    final before = repo.myCases.length;
    await go(tester, '/search');
    await tester.enterText(find.byType(TextField).first, 'انجمن‌های دوستی');
    await settle(tester);
    await tapKey(tester, 'search-service-SRV-016');
    await tapKey(tester, 'start-service');
    await tester.enterText(
      find.byKey(const Key('field-title')),
      'اطلاعات محله من',
    );
    await tapText(tester, 'شرایط خدمت را خوانده‌ام.');
    await tapKey(tester, 'next-step');
    await tester.enterText(
      find.byKey(const Key('field-description')),
      'درباره خدمات محله به اطلاعات نیاز دارم.',
    );
    await tapKey(tester, 'next-step');
    await tapText(tester, 'ذخیره پیش‌نویس و خروج');
    final d = repo.all('draft').firstWhere((d) => d.title == 'اطلاعات محله من');
    await tapText(tester, 'اطلاعات محله من');
    expect(
      repo.get('draft', d.id)!.text('description'),
      contains('اطلاعات'),
    );
    await tapKey(tester, 'next-step');
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('submit-draft')))
          .onPressed,
      isNull,
    );
    await tapKey(tester, 'confirm-draft');
    await tapKey(tester, 'submit-draft');
    final c = repo.caseById(repo.get('draft', d.id)!.text('caseId'))!;
    expect(repo.myCases.length, before + 1);
    expect(find.text(fa(c.id)), findsOneWidget);
    await tapKey(tester, 'view-case');
    expect(find.text(c.title), findsWidgets);
    expect(repo.timeline(c.id).length, 1);
    await go(tester, '/services/SRV-016/receipt?caseId=${c.id}');
    expect(repo.myCases.length, before + 1);
  });
  journey(
    'J-03 critical assistant report to receipt, case, event, notification and fresh status',
    (tester, repo) async {
      final before = repo.myCases.length;
      await go(tester, '/assistant');
      await chat(
        tester,
        'در خیابان ما چند روز است زباله‌ها جمع‌آوری نشده؛ باید به کجا اطلاع بدهم؟',
      );
      await tapText(tester, 'نشانی فاطمی');
      await tapText(tester, 'تهران، منطقه ۶');
      final conversation = repo.all('conversation').last;
      final draft = repo.get('draft', conversation.text('pendingDraftId'))!;
      expect(repo.myCases.length, before);
      await tapText(tester, draft.title);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('submit-draft')))
            .onPressed,
        isNull,
      );
      await tapKey(tester, 'confirm-draft');
      await tapKey(tester, 'submit-draft');
      final c = repo.caseById(repo.get('draft', draft.id)!.text('caseId'))!;
      expect(c.text('authorityId'), 'AUTH-TEH-MUN-D06');
      expect(repo.myCases.length, before + 1);
      await tapKey(tester, 'view-case');
      expect(find.text(fa(c.id)), findsWidgets);
      await go(tester, '/demo');
      await selectOption(
        tester,
        find.byKey(const Key('demo-case')),
        '${c.title} · ${fa(c.id)}',
      );
      await selectOption(
        tester,
        find.byKey(const Key('demo-status')),
        'در حال بررسی',
      );
      await tapText(tester, 'اعمال تغییر وضعیت');
      expect(repo.caseById(c.id)!.status, 'underReview');
      expect(repo.timeline(c.id).last.status, 'underReview');
      final notification = repo
          .all('notification')
          .lastWhere((n) => n.text('target') == '/inbox/${c.id}');
      await go(tester, '/notifications');
      await tapText(tester, notification.title);
      expect(repo.get('notification', notification.id)!.flag('isRead'), true);
      await go(tester, '/assistant');
      await chat(tester, 'وضعیت ${c.id} چیست؟');
      expect(repo.all('message').last.items('cards').first['id'], c.id);
      await reveal(tester, find.text('در حال بررسی'));
      expect(find.text('در حال بررسی'), findsWidgets);
      expect(repo.myCases.length, before + 1);
    },
  );
  journey('J-04 action-required notification to validated supplement', (
    tester,
    repo,
  ) async {
    await go(tester, '/notifications');
    await tapText(tester, 'اطلاعات تکمیلی لازم است');
    await reveal(tester, find.byKey(const Key('supplement')));
    await tester.enterText(
      find.byKey(const Key('supplement')),
      'اطلاعات تکمیلی برای بررسی بهتر درخواست',
    );
    await tapText(tester, 'ثبت توضیحات تکمیلی');
    expect(repo.caseById('CASE-DEMO-000112')!.status, 'underReview');
    expect(
      repo.timeline('CASE-DEMO-000112').last.text('type'),
      'CaseInformationProvided',
    );
    expect(repo.get('notification', 'NTF-001')!.flag('isRead'), true);
  });
  journey('J-05 booking, reschedule and cancellation conserve capacity', (
    tester,
    repo,
  ) async {
    await go(tester, '/area/centers/CTR-001');
    await tapText(tester, 'رزرو نوبت در این مرکز');
    await tapText(
      tester,
      displayDate(repo.get('slot', 'SLOT-001-1')!.text('startsAt'), time: true),
    );
    await tapText(tester, 'نوبت را تأیید می‌کنم.');
    await tapKey(tester, 'book-appointment');
    final a = repo.all('appointment').last;
    expect(repo.get('slot', 'SLOT-001-1')!.number('reserved'), 1);
    await go(
      tester,
      '/appointments/new?appointmentId=${a.id}&centerId=CTR-001&serviceId=SRV-003',
    );
    await tapText(
      tester,
      displayDate(repo.get('slot', 'SLOT-001-2')!.text('startsAt'), time: true),
    );
    await tapText(tester, 'نوبت را تأیید می‌کنم.');
    await tapKey(tester, 'book-appointment');
    expect(repo.get('appointment', a.id)!.status, 'rescheduled');
    expect(repo.get('slot', 'SLOT-001-1')!.number('reserved'), 0);
    await tapText(tester, 'لغو نوبت');
    await tapText(tester, 'تأیید');
    expect(repo.get('appointment', a.id)!.status, 'cancelled');
    expect(repo.get('slot', 'SLOT-001-2')!.number('reserved'), 0);
  });
  journey('J-WALLET hub, unpaid dues, top-up and receipt', (
    tester,
    repo,
  ) async {
    await go(tester, '/wallet');
    expect(find.text('کیف پول'), findsWidgets);
    expect(find.text('موجودی'), findsOneWidget);
    expect(find.text('خدمات مالی'), findsOneWidget);
    expect(find.byKey(const ValueKey('SRV-066')), findsOneWidget);
    expect(repo.currentWallet!.number('balance'), 2500000);
    expect(
      repo.unpaidFeeDrafts().any((d) => d.id == 'DRF-DEMO-000015'),
      isTrue,
    );
    await tapKey(tester, 'SRV-066');
    expect(find.text('قبض'), findsWidgets);
    await go(tester, '/wallet');
    await tapKey(tester, 'wallet-top-up');
    expect(find.text('شارژ کیف پول'), findsWidgets);
    await tapText(tester, L.message190(faAmount(100000)));
    await tapKey(tester, 'wallet-topup-confirm');
    await tapText(tester, 'تأیید');
    expect(find.text('جزئیات تراکنش'), findsOneWidget);
    expect(repo.currentWallet!.number('balance'), 2600000);
  });
  journey('J-06 simulated failed payment retries to a unique receipt', (
    tester,
    repo,
  ) async {
    await go(tester, '/services/SRV-015/apply');
    await tester.enterText(
      find.byKey(const Key('field-title')),
      'گواهی',
    );
    await tapText(tester, 'شرایط خدمت را خوانده‌ام.');
    await tapKey(tester, 'next-step');
    await tester.enterText(
      find.byKey(const Key('field-description')),
      'شرح درخواست گواهی با هزینه',
    );
    await tapKey(tester, 'next-step');
    await tapKey(tester, 'next-step');
    await tapText(tester, 'پرداخت و رسید');
    final draftId = repo.all('draft').last.id;
    await tapText(tester, 'نتیجه ناموفق');
    await tapText(tester, 'پرداخت');
    await tapText(tester, 'تأیید');
    expect(
      repo
          .all('payment')
          .where((p) => p.text('draftId') == draftId)
          .last
          .status,
      'failed',
    );
    expect(
      repo
          .all('payment')
          .where((p) => p.text('draftId') == draftId)
          .last
          .text('receiptNumber'),
      isEmpty,
    );
    await tapText(tester, 'نتیجه ناموفق');
    await tapText(tester, 'پرداخت');
    await tapText(tester, 'تأیید');
    expect(
      repo
          .all('payment')
          .where((p) => p.text('draftId') == draftId && p.status == 'success')
          .length,
      1,
    );
    expect(find.text('پرداخت موفق بود.'), findsOneWidget);
  });
  journey('J-07 map pin, center, project feedback and regional filtering', (
    tester,
    repo,
  ) async {
    await go(tester, '/area/map');
    await tester.tap(find.byTooltip(repo.name('center', 'CTR-001')));
    await settle(tester);
    await tapText(tester, 'مشاهده جزئیات');
    expect(find.text(repo.name('center', 'CTR-001')), findsWidgets);
    await go(tester, '/area/projects/PRJ-001');
    await tapText(tester, 'ثبت پرسش یا بازخورد');
    expect(find.byKey(const Key('field-title')), findsOneWidget);
    await go(tester, '/area/selector');
    final regionCard = find.ancestor(
      of: find.text('تهران، منطقه ۲'),
      matching: find.byType(InfoCard),
    );
    await reveal(tester, regionCard);
    await tester.tap(
      find.descendant(
        of: regionCard,
        matching: find.widgetWithText(FilledButton, 'انتخاب منطقه'),
      ),
    );
    await settle(tester);
    await go(tester, '/area');
    expect(repo.local('center').length, 2);
    expect(repo.local('project').single.id, 'PRJ-003');
    expect(repo.myCases.length, 4);
  });
  journey('J-08 one poll response and a suggestion in activities and inbox', (
    tester,
    repo,
  ) async {
    await go(tester, '/civic/polls/POLL-001');
    await tapText(tester, 'فضای سبز');
    await tapText(tester, 'ثبت پاسخ');
    await tapText(tester, 'تأیید');
    expect(
      repo.all('vote').where((v) => v.text('pollId') == 'POLL-001').length,
      1,
    );
    expect(find.text('ثبت پاسخ'), findsNothing);
    await go(tester, '/civic/suggestions/new');
    await finishForm(tester, title: 'پیشنهاد محله سبز');
    final c = repo.myCases.firstWhere((c) => c.title == 'پیشنهاد محله سبز');
    expect(c.text('caseType'), 'suggestion');
    await go(tester, '/civic');
    await tapText(tester, 'فعالیت‌های من');
    await reveal(tester, find.text(c.title));
    expect(find.text(c.title), findsOneWidget);
  });
  journey('J-09 news list and detail from home', (tester, repo) async {
    await go(tester, '/home');
    expect(find.text('اخبار و اطلاعیه‌ها'), findsWidgets);
    expect(find.text('بیشتر'), findsOneWidget);
    await tapText(tester, 'بیشتر');
    expect(find.text('اخبار مدیریت بحران'), findsOneWidget);
    expect(repo.all('news'), isNotEmpty);
    final featured = repo.all('news').firstWhere((e) => e.flag('featured'));
    await go(tester, '/news/${featured.id}');
    expect(find.text(featured.title), findsWidgets);
    expect(find.textContaining('نمایش تجربه شهروند'), findsOneWidget);
  });
  journey(
    'J-10 public guides and administrative levels stay explicitly unofficial',
    (tester, repo) async {
      await go(tester, '/public');
      await tapText(tester, 'اطلاعات انتخابات');
      expect(find.textContaining('مقررات معتبر انتخابات نیست'), findsWidgets);
      await go(tester, '/public/immigration');
      expect(find.textContaining('هیچ شماره گذرنامه'), findsOneWidget);
      await go(tester, '/public/divisions');
      for (final title in [
        'ایران',
        'استان تهران',
        'شهرستان تهران',
        'شهر تهران',
        'تهران، منطقه ۶',
      ]) {
        await tapText(tester, title);
      }
      expect(find.text('منطقه شهری'), findsOneWidget);
      await tapText(tester, 'انتخاب این منطقه برای نمایش محتوا');
      expect(repo.regionId, 'TEH-CITY-D06');
    },
  );
  journey('J-11 resolved feedback is a single editable record', (
    tester,
    repo,
  ) async {
    await go(tester, '/inbox/CASE-DEMO-000097');
    await tapText(tester, 'ذخیره ارزیابی');
    expect(repo.all('feedback').length, 1);
    await tapText(tester, 'ذخیره ارزیابی');
    expect(repo.all('feedback').length, 1);
    await go(tester, '/inbox?tab=closed');
    await reveal(tester, find.text('پرسش درباره فضای سبز محله'));
    expect(find.text('پرسش درباره فضای سبز محله'), findsOneWidget);
  });
  journey('J-12 demo-injected failure, retry, recovery and reset', (
    tester,
    repo,
  ) async {
    await go(tester, '/demo');
    await selectOption(
      tester,
      find.byType(DropdownButtonFormField<String>),
      'پرونده‌ها',
    );
    await go(tester, '/inbox');
    expect(find.text('تلاش دوباره'), findsOneWidget);
    await tapText(tester, 'تلاش دوباره');
    expect(find.text('اطلاعات بارگذاری نشد'), findsOneWidget);
    await tapText(tester, 'رفع خطا');
    expect(find.text('کارتابل من'), findsOneWidget);
    expect(repo.myCases.length, 4);
    await go(tester, '/demo');
    await tapText(tester, 'پیشروی زمان برنامه: یک روز');
    expect(repo.clock.offsetMinutes, 1440);
    await tapText(tester, 'بازنشانی کامل با تأیید');
    await tapText(tester, 'تأیید');
    expect(repo.clock.offsetMinutes, 0);
    expect(repo.myCases.length, 4);
    await go(tester, '/home');
    expect(find.text('اخبار و اطلاعیه‌ها'), findsWidgets);
  });

  journey('J-NGO SRV-002 wizard review, payment gate, track number receipt', (
    tester,
    repo,
  ) async {
    final before = repo.myCases.length;
    final assets = await tester.runAsync(NgoAssets.load);
    expect(assets, isNotNull);
    await go(tester, '/services/SRV-002');
    await tapKey(tester, 'start-service');
    expect(find.textContaining('ثبت‌نام سمن'), findsWidgets);
    await tapKey(tester, 'ngo-accept');
    await tapKey(tester, 'next-step');
    final draft = repo
        .all('draft')
        .lastWhere((d) => d.text('serviceId') == 'SRV-002');
    final sample = buildNgoSampleValues(assets!.lookups);
    await tester.runAsync(
      () => repo.saveDraft(draft.id, {
        'ngoValues': sample,
        'ngoStep': ngoWizardSteps.length - 2,
        'title': sample['ngoName1'],
        'description': sample['ngoReason'],
      }),
    );
    await go(tester, '/services/SRV-002/review?draftId=${draft.id}');
    await settle(tester);
    expect(find.textContaining(L.message752), findsWidgets);
    await tapKey(tester, 'confirm-draft');
    await tapKey(tester, 'next-step');
    await settle(tester);
    expect(find.textContaining(L.message753), findsWidgets);
    await tapKey(tester, 'ngo-pay');
    await settle(tester);
    expect(
      repo
          .all('payment')
          .any((p) => p.text('draftId') == draft.id && p.status == 'success'),
      isTrue,
    );
    await tapKey(tester, 'submit-draft');
    await settle(tester);
    expect(repo.myCases.length, before + 1);
    final submitted = repo.get('draft', draft.id)!;
    final c = repo.caseById(submitted.text('caseId'))!;
    expect(c.text('trackNumber'), startsWith('0021'));
    expect(find.textContaining(fa(c.text('trackNumber'))), findsWidgets);
    await tapKey(tester, 'view-case');
    expect(find.text(c.title), findsWidgets);
  });
}
