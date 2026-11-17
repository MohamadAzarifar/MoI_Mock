import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers.dart';

void main() {
  const screens = {
    'home': '/home',
    'services': '/services',
    'service_detail': '/services/SRV-002',
    'inbox': '/inbox',
    'case_detail': '/inbox/CASE-DEMO-000218',
    'area': '/area',
    'civic': '/civic',
    'alert': '/safety/alerts/ALERT-001',
    'public': '/public',
    'assistant': '/assistant',
    'review': '/assistant/drafts/DRF-DEMO-000001',
    'login': '/welcome',
    'form_error': '/services/SRV-002/apply',
    'receipt': '/services/SRV-001/receipt?caseId=CASE-DEMO-000218',
  };
  for (final viewport in [
    ('mobile', const Size(390, 844)),
    ('narrow', const Size(320, 740)),
  ]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} ${viewport.$1}', (tester) async {
        final repo = await mountApp(
          tester,
          route: entry.value,
          size: viewport.$2,
          signedIn: entry.key != 'login',
        );
        try {
          if (entry.key == 'form_error') {
            await tapText(tester, 'شرایط نمونه خدمت را خوانده‌ام.');
            await tapKey(tester, 'next-step');
          }
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('baselines/${entry.key}_${viewport.$1}.png'),
          );
        } finally {
          await unmountApp(tester, repo);
        }
      });
    }
  }
  testWidgets('home dark tablet', (tester) async {
    final repo = await mountApp(
      tester,
      dark: true,
      size: const Size(1024, 768),
    );
    try {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('baselines/home_dark_tablet.png'),
      );
    } finally {
      await unmountApp(tester, repo);
    }
  });
}
