import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen(this.caseId, {super.key});
  final String caseId;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'case',
    builder: (repo) {
      final c = repo.caseById(caseId);
      return PageFrame(
        title: L.message508,
        children: [
          if (c == null)
            const EmptyState(message: L.message509)
          else ...[
            const Icon(
              Symbols.check_circle_rounded,
              size: 72,
              color: Brand.success,
            ),
            const Text(
              L.message510,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            KeyValue(L.message254, fa(c.id)),
            if (c.text('trackNumber').isNotEmpty)
              KeyValue(L.message763, fa(c.text('trackNumber'))),
            KeyValue(L.message511, c.title),
            KeyValue(
              L.message512,
              displayDate(c.text('createdAt'), time: true),
            ),
            KeyValue(
              L.message279,
              repo.name('authority', c.text('authorityId')),
            ),
            StatusChip(c.status),
            OutlinedButton.icon(
              onPressed: () => copyId(context, c.id),
              icon: const Icon(Symbols.content_copy_rounded),
              label: const Text(L.message301),
            ),
            FilledButton(
              key: const Key('view-case'),
              onPressed: () => context.go('/inbox/${c.id}'),
              child: const Text(L.message206),
            ),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text(L.message037),
            ),
          ],
        ],
      );
    },
  );
}
