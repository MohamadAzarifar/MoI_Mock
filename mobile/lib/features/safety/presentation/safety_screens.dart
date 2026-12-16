import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';

class ShelterScreen extends StatelessWidget {
  const ShelterScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'shelter',
    builder: (repo) {
      final s = repo.get('shelter', id);
      return PageFrame(
        title: s?.title ?? L.message422,
        children: [
          if (s != null) ...[
            Text(s.text('description')),
            KeyValue(L.message423, repo.name('region', s.regionId)),
            KeyValue(L.message424, fa(s.number('capacity'))),
            KeyValue(L.message425, displayDate(s.text('asOf'), time: true)),
            OutlinedButton(
              onPressed: () => context.push('/area/map?filter=shelters'),
              child: const Text(L.message426),
            ),
          ] else
            const EmptyState(),
        ],
      );
    },
  );
}
