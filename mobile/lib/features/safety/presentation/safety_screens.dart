import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';

const safetyNotice = L.message403;

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'alert',
    builder: (repo) => PageFrame(
      title: L.message159,
      children: [
        const DemoLabel(text: safetyNotice, danger: true),
        const SectionTitle(L.message404),
        for (final a in repo.local('alert'))
          InfoCard(
            title: L.message184(a.title),
            subtitle:
                '${a.text('severity')}\n${a.text('publisher')} · ${displayDate(a.text('issuedAt'))}\n${repo.clock.expired(a.text('validUntil')) ? L.message185 : L.message405}',
            icon: Symbols.shield_rounded,
            onTap: () => context.push('/safety/alerts/${a.id}'),
          ),
        InfoCard(
          title: L.message406,
          subtitle: L.message407,
          icon: Symbols.info_rounded,
          onTap: () => context.push('/public/safety'),
        ),
        const SectionTitle(L.message390),
        for (final s in repo.local('shelter'))
          InfoCard(
            title: s.title,
            subtitle: L.message408(fa(s.number('capacity'))),
            icon: Symbols.house_rounded,
            onTap: () => context.push('/safety/shelters/${s.id}'),
          ),
        OutlinedButton(
          onPressed: () => context.push('/area/map?filter=shelters'),
          child: const Text(L.message409),
        ),
        FilledButton(
          onPressed: () => context.push('/safety/report'),
          child: const Text(L.message410),
        ),
      ],
    ),
  );
}

class AlertScreen extends StatelessWidget {
  const AlertScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'alert',
    builder: (repo) {
      final a = repo.get('alert', id);
      return PageFrame(
        title: L.message411,
        children: [
          const DemoLabel(text: safetyNotice, danger: true),
          if (a == null)
            const EmptyState(message: L.message412)
          else ...[
            Text(a.title, style: Theme.of(context).textTheme.headlineSmall),
            Text(a.text('body')),
            KeyValue(L.message346, repo.name('region', a.regionId)),
            KeyValue(L.message413, a.text('severity')),
            KeyValue(L.message344, a.text('publisher')),
            KeyValue(L.message414, displayDate(a.text('issuedAt'), time: true)),
            KeyValue(
              L.message415,
              displayDate(a.text('validUntil'), time: true),
            ),
            KeyValue(
              L.message282,
              displayDate(a.text('updatedAt'), time: true),
            ),
            DemoLabel(
              text: repo.clock.expired(a.text('validUntil'))
                  ? L.message416
                  : L.message417,
            ),
            FilledButton(
              onPressed: () => context.push('/public/safety'),
              child: const Text(L.message418),
            ),
            OutlinedButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text(L.message419),
                  content: const Text(L.message420),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(L.message421),
                    ),
                  ],
                ),
              ),
              child: const Text(L.message419),
            ),
          ],
        ],
      );
    },
  );
}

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
          const DemoLabel(text: safetyNotice, danger: true),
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
