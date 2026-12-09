import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(
    title: L.message439,
    children: [
      const InfoCard(
        title: L.message604,
        subtitle: L.message605,
        icon: Symbols.hub_rounded,
      ),
      const Text(L.message606),
      for (final item in [
        (L.message607, L.message608),
        (L.message609, L.message610),
        (L.message611, L.message612),
        (L.message613, L.message614),
        (L.message615, L.message616),
      ])
        ExpansionTile(
          key: PageStorageKey('demo-help-${item.$1}'),
          title: Text(item.$1),
          children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(item.$2)),
          ],
        ),
      OutlinedButton(
        onPressed: () => context.push('/demo'),
        child: const Text(L.message617),
      ),
      OutlinedButton(
        onPressed: () => context.push('/public/privacy'),
        child: const Text(L.message618),
      ),
      TextButton(
        onPressed: () =>
            showLicensePage(context: context, applicationName: L.message003),
        child: const Text(L.message619),
      ),
    ],
  );
}
