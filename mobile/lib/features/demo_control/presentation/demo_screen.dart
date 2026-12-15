import '../../../core/localization/catalog.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/rules/rules.dart';

const demoSteps = <(String, String)>[
  (L.message456, '/home'),
  (L.message457, '/assistant'),
  (L.message458, '/assistant'),
  (L.message459, '/inbox'),
  (L.message460, '/demo'),
  (L.message461, '/notifications'),
  (L.message462, '/assistant'),
  (L.message463, '/civic'),
];

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});
  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  String? caseId;
  String? target;
  final explanation = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    explanation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'demo',
    builder: (repo) {
      final c = repo.caseById(caseId ?? '');
      final transitions = caseTransitions[c?.status] ?? [];
      final step = repo.settings
          .number('scenarioStep')
          .clamp(0, demoSteps.length - 1);
      return PageFrame(
        title: L.message014,
        subtitle: L.message464,
        children: [
          InfoCard(
            title: repo.profile!.title,
            subtitle: L.message465(displayDate(repo.clock.iso, time: true)),
            icon: Symbols.play_circle_rounded,
          ),
          const SectionTitle(L.message466),
          Text(L.message467(fa(step + 1), fa(demoSteps.length))),
          Text(demoSteps[step].$1),
          FilledButton(
            onPressed: () => context.openRoute(demoSteps[step].$2),
            child: const Text(L.message468),
          ),
          Wrap(
            spacing: 8,
            children: [
              if (step > 0)
                OutlinedButton(
                  onPressed: () => repo.configure({'scenarioStep': step - 1}),
                  child: const Text(L.message469),
                ),
              if (step < demoSteps.length - 1)
                OutlinedButton(
                  onPressed: () => repo.configure({'scenarioStep': step + 1}),
                  child: const Text(L.message470),
                ),
              TextButton(
                onPressed: () => repo.configure({'scenarioStep': 0}),
                child: const Text(L.message471),
              ),
            ],
          ),
          const SectionTitle(L.message472),
          DropdownButtonFormField<String>(
            key: const Key('demo-case'),
            initialValue: caseId,
            decoration: const InputDecoration(labelText: L.message473),
            isExpanded: true,
            items: repo.myCases
                .map(
                  (e) => DropdownMenuItem(
                    value: e.id,
                    child: Text(
                      '${e.title} · ${fa(e.id)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() {
              caseId = v;
              target = null;
            }),
          ),
          if (c != null) ...[
            StatusChip(c.status),
            if (transitions.isEmpty)
              const Text(L.message474)
            else ...[
              DropdownButtonFormField<String>(
                key: const Key('demo-status'),
                initialValue: target,
                decoration: const InputDecoration(labelText: L.message475),
                items: transitions
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(statusLabel(s)),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => target = v),
              ),
              TextField(
                controller: explanation,
                maxLines: 2,
                decoration: const InputDecoration(labelText: L.message476),
              ),
              FilledButton(
                onPressed: target == null || busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        await runAction(
                          context,
                          () => repo.transitionCase(
                            c.id,
                            target!,
                            explanation: explanation.text,
                          ),
                          success: L.message477,
                        );
                        if (mounted) {
                          setState(() {
                            target = null;
                            busy = false;
                          });
                        }
                      },
                child: const Text(L.message478),
              ),
            ],
          ],
          const SectionTitle(L.message479),
          DropdownButtonFormField<String>(
            key: ValueKey(repo.settings.text('forcedError')),
            initialValue: repo.settings.text('forcedError'),
            isExpanded: true,
            decoration: const InputDecoration(labelText: L.message480),
            items: const [
              DropdownMenuItem(value: '', child: Text(L.message481)),
              DropdownMenuItem(value: 'case', child: Text(L.message482)),
              DropdownMenuItem(value: 'service', child: Text(L.message038)),
              DropdownMenuItem(value: 'draft', child: Text(L.message019)),
              DropdownMenuItem(value: 'assistant', child: Text(L.message041)),
              DropdownMenuItem(value: 'appointment', child: Text(L.message483)),
              DropdownMenuItem(value: 'payment', child: Text(L.message484)),
              DropdownMenuItem(value: 'wallet', child: Text(L.message776)),
            ],
            onChanged: (v) => repo.configure({'forcedError': v}),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(L.message485),
            subtitle: const Text(L.message486),
            value: repo.settings.number('latency') > 0,
            onChanged: (v) => repo.configure({'latency': v ? 700 : 0}),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(L.message487),
            value: repo.settings.flag('paymentFails'),
            onChanged: (v) => repo.configure({'paymentFails': v}),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(L.message812),
            value: repo.currentWallet?.status == 'frozen',
            onChanged: (v) => runAction(
              context,
              () => repo.setWalletFrozen(v),
            ),
          ),
          const SectionTitle(L.message488),
          OutlinedButton(
            onPressed: () => runAction(
              context,
              () => repo.advanceTime(24 * 60),
              success: L.message489,
            ),
            child: const Text(L.message490),
          ),
          OutlinedButton(
            onPressed: () => runAction(
              context,
              repo.generateNotification,
              success: L.message491,
            ),
            child: const Text(L.message492),
          ),
          const SectionTitle(L.message493),
          for (final log in repo.all('audit').reversed.take(6))
            KeyValue(
              log.text('operation'),
              displayDate(log.text('occurredAt'), time: true),
            ),
          OutlinedButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: jsonEncode(
                    repo.all('audit').map((e) => e.toJson()).toList(),
                  ),
                ),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text(L.message494)));
              }
            },
            child: const Text(L.message495),
          ),
          const SectionTitle(L.message496),
          const Text(L.message497),
          FilledButton.tonal(
            onPressed: busy
                ? null
                : () async {
                    final yes = await confirmAction(
                      context,
                      L.message498,
                      L.message499,
                    );
                    if (!yes || !context.mounted) return;
                    setState(() => busy = true);
                    try {
                      await repo.reset(confirmed: true);
                      if (context.mounted) context.go('/home');
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(errorMessage(e))),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  },
            child: const Text(L.message500),
          ),
        ],
      );
    },
  );
}
