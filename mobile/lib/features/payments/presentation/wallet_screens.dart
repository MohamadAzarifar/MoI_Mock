import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../../../domain/entities/entity.dart';

String walletTypeLabel(String type) => switch (type) {
  'topUp' => L.message779,
  'refund' => L.message782,
  _ => L.message813,
};

IconData walletTypeIcon(String type) => switch (type) {
  'topUp' => Symbols.add_card_rounded,
  'refund' => Symbols.undo_rounded,
  _ => Symbols.receipt_long_rounded,
};

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String filter = 'all';
  final unpaidKey = GlobalKey();

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'wallet',
    builder: (repo) {
      final wallet = repo.currentWallet;
      final unpaid = repo.unpaidFeeDrafts();
      final payments = repo.all('payment').toList()
        ..sort((a, b) => b.text('createdAt').compareTo(a.text('createdAt')));
      final filtered = payments.where((p) {
        final type = p.text('type').isEmpty ? 'fee' : p.text('type');
        return switch (filter) {
          'success' => p.status == 'success',
          'failed' => p.status == 'failed',
          'topUp' => type == 'topUp',
          'refund' => type == 'refund' || p.status == 'refunded',
          _ => true,
        };
      }).toList();
      final frozen = wallet?.status == 'frozen';
      return PageFrame(
        texture: PageTextureKind.noise,
        title: L.message776,
        children: [
          if (wallet == null)
            const EmptyState(message: L.message784)
          else ...[
            _BalanceCard(wallet: wallet),
            if (frozen)
              DemoLabel(text: L.message785, danger: true),
            Wrap(
              spacing: Brand.spaceSm,
              runSpacing: Brand.spaceSm,
              children: [
                FilledButton.icon(
                  key: const Key('wallet-top-up'),
                  onPressed: frozen
                      ? null
                      : () => context.push('/wallet/top-up'),
                  icon: const Icon(Symbols.add_rounded),
                  label: const Text(L.message790),
                ),
                OutlinedButton.icon(
                  key: const Key('wallet-unpaid'),
                  onPressed: () {
                    final ctx = unpaidKey.currentContext;
                    if (ctx != null) {
                      Scrollable.ensureVisible(
                        ctx,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  icon: const Icon(Symbols.priority_high_rounded),
                  label: const Text(L.message791),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/help'),
                  icon: const Icon(Symbols.help_rounded),
                  label: const Text(L.message807),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(L.message812),
              value: frozen,
              onChanged: (v) => runAction(
                context,
                () => repo.setWalletFrozen(v),
              ),
            ),
          ],
          SectionTitle(L.message792, key: unpaidKey),
          if (unpaid.isEmpty)
            const Text(L.message814)
          else
            for (final d in unpaid)
              InfoCard(
                title: d.title,
                subtitle: L.message190(
                  fa(
                    repo.get('service', d.text('serviceId'))?.number('fee') ??
                        0,
                  ),
                ),
                icon: Symbols.payments_rounded,
                color: Brand.warning,
                onTap: () => context.push('/payments/${d.id}'),
              ),
          const SectionTitle(L.message793),
          ChoiceStrip(
            values: const {
              'all': L.message794,
              'success': L.message030,
              'failed': L.message031,
              'topUp': L.message790,
              'refund': L.message795,
            },
            selected: filter,
            onSelect: (v) => setState(() => filter = v),
          ),
          if (filtered.isEmpty)
            const EmptyState(message: L.message796)
          else
            for (final p in filtered)
              InfoCard(
                title: p.text('title').isEmpty
                    ? walletTypeLabel(p.text('type'))
                    : p.text('title'),
                subtitle:
                    '${L.message190(fa(p.number('amount')))} · ${statusLabel(p.status)}\n${displayDate(p.text('createdAt'), time: true)}',
                icon: walletTypeIcon(
                  p.text('type').isEmpty ? 'fee' : p.text('type'),
                ),
                onTap: () {
                  final draftId = p.text('draftId');
                  if ((p.text('type').isEmpty || p.text('type') == 'fee') &&
                      draftId.isNotEmpty) {
                    context.push('/payments/$draftId');
                  } else {
                    context.push('/wallet/tx/${p.id}');
                  }
                },
              ),
          const SectionTitle(L.message807),
          ExpansionTile(
            key: const PageStorageKey('wallet-faq-topup'),
            title: const Text(L.message808),
            children: const [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(L.message809),
              ),
            ],
          ),
          ExpansionTile(
            key: const PageStorageKey('wallet-faq-freeze'),
            title: const Text(L.message810),
            children: const [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(L.message811),
              ),
            ],
          ),
        ],
      );
    },
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet});
  final Entity wallet;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Brand.spaceLg),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Brand.radiusLg),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                L.message788,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              StatusChip(wallet.status),
            ],
          ),
          const SizedBox(height: Brand.spaceSm),
          Text(
            L.message190(fa(wallet.number('balance'))),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: Brand.spaceXs),
          Text(
            L.message789(
              fa(wallet.number('dailySpent')),
              fa(wallet.number('dailyLimit')),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class WalletTopUpScreen extends StatefulWidget {
  const WalletTopUpScreen({super.key});
  @override
  State<WalletTopUpScreen> createState() => _WalletTopUpScreenState();
}

class _WalletTopUpScreenState extends State<WalletTopUpScreen> {
  static const presets = [100000, 250000, 500000, 1000000];
  int? selected;
  final custom = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void dispose() {
    custom.dispose();
    super.dispose();
  }

  int? get amount {
    if (selected != null) return selected;
    final raw = custom.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'wallet',
    builder: (repo) {
      final wallet = repo.currentWallet;
      final frozen = wallet?.status == 'frozen';
      return PageFrame(
        title: L.message815,
        children: [
          if (wallet != null)
            KeyValue(L.message788, L.message190(fa(wallet.number('balance')))),
          if (frozen) DemoLabel(text: L.message785, danger: true),
          const Text(L.message798),
          Wrap(
            spacing: Brand.spaceSm,
            runSpacing: Brand.spaceSm,
            children: [
              for (final value in presets)
                ChoiceChip(
                  label: Text(L.message190(fa(value))),
                  selected: selected == value,
                  onSelected: frozen
                      ? null
                      : (_) => setState(() {
                          selected = value;
                          custom.clear();
                        }),
                ),
            ],
          ),
          TextField(
            key: const Key('wallet-topup-amount'),
            controller: custom,
            enabled: !frozen,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: L.message799),
            onChanged: (_) => setState(() => selected = null),
          ),
          if (error != null) DemoLabel(text: error!, danger: true),
          FilledButton(
            key: const Key('wallet-topup-confirm'),
            onPressed: busy || frozen || amount == null
                ? null
                : () async {
                    final ok = await confirmAction(
                      context,
                      L.message815,
                      L.message190(fa(amount)),
                    );
                    if (!ok || !context.mounted) return;
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    try {
                      final payment = await repo.topUp(
                        amount!,
                        confirmed: true,
                      );
                      if (context.mounted) {
                        context.go('/wallet/tx/${payment.id}');
                      }
                    } catch (e) {
                      if (mounted) {
                        setState(() => error = errorMessage(e));
                      }
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  },
            child: Text(busy ? L.message203 : L.message800),
          ),
        ],
      );
    },
  );
}

class WalletTxnScreen extends StatelessWidget {
  const WalletTxnScreen(this.paymentId, {super.key});
  final String paymentId;

  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'payment',
    builder: (repo) {
      final p = repo.get('payment', paymentId);
      if (p == null) {
        return const PageFrame(
          title: L.message816,
          children: [EmptyState(message: L.message192)],
        );
      }
      final type = p.text('type').isEmpty ? 'fee' : p.text('type');
      return PageFrame(
        title: L.message801,
        children: [
          KeyValue(L.message802, walletTypeLabel(type)),
          KeyValue(L.message195, p.text('title').isEmpty
              ? walletTypeLabel(type)
              : p.text('title')),
          KeyValue(L.message196, L.message190(fa(p.number('amount')))),
          KeyValue(L.message051, statusLabel(p.status)),
          KeyValue(L.message803, L.message804),
          if (p.text('receiptNumber').isNotEmpty)
            KeyValue(L.message199, fa(p.text('receiptNumber'))),
          KeyValue(
            L.message200,
            displayDate(p.text('createdAt'), time: true),
          ),
          if (p.text('receiptNumber').isNotEmpty)
            OutlinedButton(
              onPressed: () => copyId(context, p.text('receiptNumber')),
              child: const Text(L.message817),
            ),
          OutlinedButton(
            onPressed: () => context.openRoute('/wallet'),
            child: const Text(L.message776),
          ),
        ],
      );
    },
  );
}
