part of 'demo_repository.dart';

extension WalletOperations on DemoRepository {
  Entity? get currentWallet =>
      all('wallet').where((w) => w.ownerId == userId).firstOrNull;

  List<Entity> unpaidFeeDrafts() {
    final paid = all('payment')
        .where(
          (p) =>
              p.status == 'success' &&
              (p.text('type').isEmpty || p.text('type') == 'fee') &&
              p.text('draftId').isNotEmpty,
        )
        .map((p) => p.text('draftId'))
        .toSet();
    return all('draft').where((d) {
      if (d.status == 'cancelled' || paid.contains(d.id)) return false;
      final fee = get('service', d.text('serviceId'))?.number('fee') ?? 0;
      return fee > 0;
    }).toList()
      ..sort((a, b) => b.text('updatedAt').compareTo(a.text('updatedAt')));
  }

  Future<Entity> topUp(int amount, {required bool confirmed}) =>
      _write('WalletTopUp', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message777);
        if (amount < 10000) {
          throw const DemoFailure('validation', L.message778);
        }
        final wallet = _ownedWallet(tx);
        _assertWalletActive(wallet);
        _assertDailyRoom(wallet, amount);
        final next = wallet.copy({
          'balance': wallet.number('balance') + amount,
          'dailySpent': wallet.number('dailySpent') + amount,
          'updatedAt': tx.now,
        });
        tx.put(next);
        final payment = tx.make('payment', 'PAY', {
          'type': 'topUp',
          'method': 'wallet',
          'title': L.message779,
          'amount': amount,
          'status': 'success',
          'draftId': '',
          'caseId': '',
        });
        final result = payment.copy({
          'receiptNumber': 'RECEIPT-${payment.id}',
        });
        tx.put(result);
        tx.notify(L.message780, L.message190('$amount'), '/wallet/tx/${result.id}');
        return result;
      }, fault: 'wallet');

  Future<void> setWalletFrozen(bool frozen) => _write('WalletFreeze', (tx) {
        final wallet = _ownedWallet(tx);
        tx.put(
          wallet.copy({
            'status': frozen ? 'frozen' : 'active',
            'updatedAt': tx.now,
          }),
        );
      }, fault: 'wallet');

  Future<Entity> refundPayment(String paymentId, {required bool confirmed}) =>
      _write('WalletRefund', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message777);
        final source = tx.owned('payment', paymentId);
        if (source.status != 'success' || source.text('type') == 'refund') {
          throw const DemoFailure('validation', L.message781);
        }
        final wallet = _ownedWallet(tx);
        _assertWalletActive(wallet);
        final amount = source.number('amount');
        tx.put(
          wallet.copy({
            'balance': wallet.number('balance') + amount,
            'updatedAt': tx.now,
          }),
        );
        final payment = tx.make('payment', 'PAY', {
          'type': 'refund',
          'method': 'wallet',
          'title': L.message782,
          'amount': amount,
          'status': 'refunded',
          'draftId': source.text('draftId'),
          'caseId': source.text('caseId'),
          'serviceId': source.text('serviceId'),
        });
        final result = payment.copy({
          'receiptNumber': 'RECEIPT-${payment.id}',
        });
        tx.put(result);
        tx.notify(L.message783, L.message190('$amount'), '/wallet/tx/${result.id}');
        return result;
      }, fault: 'wallet');

  Entity _ownedWallet(_Transaction tx) {
    final wallet = tx
        .list('wallet')
        .where((w) => w.ownerId == tx.user)
        .firstOrNull;
    if (wallet == null) {
      throw const DemoFailure('notFound', L.message784);
    }
    return wallet;
  }

  void _assertWalletActive(Entity wallet) {
    if (wallet.status == 'frozen') {
      throw const DemoFailure('conflict', L.message785);
    }
  }

  void _assertDailyRoom(Entity wallet, int amount) {
    if (wallet.number('dailySpent') + amount > wallet.number('dailyLimit')) {
      throw const DemoFailure('validation', L.message786);
    }
  }
}
