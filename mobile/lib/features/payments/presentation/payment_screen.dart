import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'payment',
    builder: (repo) => PageFrame(
      texture: PageTextureKind.noise,
      title: L.message776,
      children: [
        if (repo.all('payment').isEmpty)
          const EmptyState(
            message: L.message188,
            action: L.message189,
            route: '/services/SRV-015',
          ),
        for (final p in repo.all('payment'))
          InfoCard(
            title: L.message190(fa(p.number('amount'))),
            subtitle: statusLabel(p.status),
            icon: Symbols.receipt_long_rounded,
            onTap: () => context.push('/payments/${p.text('draftId')}'),
          ),
      ],
    ),
  );
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen(this.draftId, {super.key});
  final String draftId;
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool busy = false;
  String? error;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'payment',
    builder: (repo) {
      final d = repo.get('draft', widget.draftId);
      if (d == null) {
        return const PageFrame(
          title: L.message191,
          children: [EmptyState(message: L.message192)],
        );
      }
      final service = repo.get('service', d.text('serviceId'))!;
      final payments = repo
          .all('payment')
          .where((p) => p.text('draftId') == d.id)
          .toList();
      final success = payments.where((p) => p.status == 'success').firstOrNull;
      return PageFrame(
        title: L.message193,
        children: [
          KeyValue(L.message195, service.title),
          KeyValue(L.message196, L.message190(fa(service.number('fee')))),
          if (success == null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(L.message197),
              value: repo.settings.flag('paymentFails'),
              onChanged: (v) => repo.configure({'paymentFails': v}),
            ),
          if (error != null) DemoLabel(text: error!, danger: true),
          if (success != null) ...[
            const Icon(
              Symbols.check_circle_rounded,
              color: Color(0xFF15803D),
              size: 60,
            ),
            const Text(L.message198),
            KeyValue(L.message199, fa(success.text('receiptNumber'))),
            KeyValue(
              L.message200,
              displayDate(success.text('createdAt'), time: true),
            ),
            OutlinedButton(
              onPressed: () => copyId(context, success.text('receiptNumber')),
              child: const Text(L.message201),
            ),
          ] else
            FilledButton(
              onPressed: busy || service.number('fee') <= 0
                  ? null
                  : () async {
                      setState(() => busy = true);
                      try {
                        final payment = await repo.pay(d.id, confirmed: true);
                        if (mounted) {
                          setState(
                            () => error = payment.status == 'failed'
                                ? L.message202
                                : null,
                          );
                        }
                      } catch (e) {
                        if (mounted) setState(() => error = errorMessage(e));
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    },
              child: Text(busy ? L.message203 : L.message204),
            ),
          for (final p in payments.where((p) => p.status == 'failed'))
            InfoCard(
              title: L.message205,
              subtitle: displayDate(p.text('createdAt'), time: true),
              icon: Symbols.error_rounded,
            ),
          OutlinedButton(
            onPressed: () {
              if (d.status == 'submitted') {
                context.push('/inbox/${d.text('caseId')}');
                return;
              }
              final serviceId = d.text('serviceId');
              final path = serviceId == 'SRV-002'
                  ? '/services/$serviceId/apply?draftId=${d.id}'
                  : '/services/$serviceId/review?draftId=${d.id}';
              context.push(path);
            },
            child: Text(d.status == 'submitted' ? L.message206 : L.message207),
          ),
        ],
      );
    },
  );
}
