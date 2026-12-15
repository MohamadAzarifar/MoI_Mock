part of 'demo_repository.dart';

extension BookingOperations on DemoRepository {
  Future<Entity> bookAppointment(
    String slotId,
    String serviceId, {
    required bool confirmed,
    String? appointmentId,
  }) => _write('AppointmentBooked', (tx) {
    if (!confirmed) throw const DemoFailure('confirmation', L.message622);
    final slot = tx.required('slot', slotId);
    final service = tx.required('service', serviceId);
    final center = tx.required('center', slot.text('centerId'));
    if (!center.items('serviceIds').contains(service.id)) {
      throw const DemoFailure('validation', L.message623);
    }
    final prior = appointmentId == null
        ? null
        : tx.owned('appointment', appointmentId);
    if (prior?.status == 'cancelled') {
      throw const DemoFailure('conflict', L.message624);
    }
    if (prior?.text('slotId') == slotId) return prior!;
    if (tx
        .list('appointment')
        .any(
          (e) =>
              e.ownerId == tx.user &&
              e.text('slotId') == slotId &&
              e.status != 'cancelled',
        )) {
      throw const DemoFailure('conflict', L.message625);
    }
    if (slot.number('reserved') >= slot.number('capacity') ||
        clock.expired(slot.text('startsAt'))) {
      throw const DemoFailure('conflict', L.message626);
    }
    if (prior != null) {
      final old = tx.required('slot', prior.text('slotId'));
      tx.put(old.copy({'reserved': old.number('reserved') - 1}));
    }
    tx.put(slot.copy({'reserved': slot.number('reserved') + 1}));
    final values = {
      'slotId': slotId,
      'centerId': center.id,
      'serviceId': serviceId,
      'status': prior == null ? 'confirmed' : 'rescheduled',
      'updatedAt': tx.now,
    };
    final appointment = prior == null
        ? tx.make('appointment', 'APT', values)
        : prior.copy(values);
    tx.put(appointment);
    tx.notify(
      prior == null ? L.message627 : L.message628,
      center.title,
      '/appointments',
    );
    return appointment;
  }, fault: 'appointment');
  Future<void> cancelAppointment(String id, {required bool confirmed}) =>
      _write('AppointmentCancelled', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message629);
        final a = tx.owned('appointment', id);
        if (a.status == 'cancelled') return;
        final slot = tx.required('slot', a.text('slotId'));
        tx.put(slot.copy({'reserved': slot.number('reserved') - 1}));
        tx.put(a.copy({'status': 'cancelled', 'updatedAt': tx.now}));
        tx.notify(L.message630, L.message631, '/appointments');
      }, fault: 'appointment');
  Future<Entity> pay(String draftId, {required bool confirmed}) =>
      _write('PaymentSimulated', (tx) {
        if (!confirmed) throw const DemoFailure('confirmation', L.message632);
        final d = tx.owned('draft', draftId);
        final service = tx.required('service', d.text('serviceId'));
        final fee = service.number('fee');
        if (fee <= 0 || d.status == 'cancelled') {
          throw const DemoFailure('validation', L.message633);
        }
        final existing = tx
            .list('payment')
            .where(
              (p) =>
                  p.ownerId == tx.user &&
                  p.text('draftId') == draftId &&
                  p.status == 'success' &&
                  (p.text('type').isEmpty || p.text('type') == 'fee'),
            )
            .firstOrNull;
        if (existing != null) return existing;

        final wallet = tx
            .list('wallet')
            .where((w) => w.ownerId == tx.user)
            .firstOrNull;
        if (wallet == null) {
          throw const DemoFailure('notFound', L.message784);
        }
        if (wallet.status == 'frozen') {
          throw const DemoFailure('conflict', L.message785);
        }

        final fails = tx.required('settings', 'app').flag('paymentFails');
        final insufficient = wallet.number('balance') < fee;
        if (fails || insufficient) {
          return tx.make('payment', 'PAY', {
            'type': 'fee',
            'method': 'wallet',
            'title': service.title,
            'draftId': draftId,
            'caseId': d.text('caseId'),
            'serviceId': service.id,
            'amount': fee,
            'status': 'failed',
          });
        }
        if (wallet.number('dailySpent') + fee > wallet.number('dailyLimit')) {
          throw const DemoFailure('validation', L.message786);
        }
        final payment = tx.make('payment', 'PAY', {
          'type': 'fee',
          'method': 'wallet',
          'title': service.title,
          'draftId': draftId,
          'caseId': d.text('caseId'),
          'serviceId': service.id,
          'amount': fee,
          'status': 'success',
        });
        final result = payment.copy({'receiptNumber': 'RECEIPT-${payment.id}'});
        tx.put(result);
        tx.put(
          wallet.copy({
            'balance': wallet.number('balance') - fee,
            'dailySpent': wallet.number('dailySpent') + fee,
            'updatedAt': tx.now,
          }),
        );
        if (d.text('caseId').isNotEmpty) {
          tx.event(
            tx.owned('case', d.text('caseId')),
            'DemoPaymentSucceeded',
            L.message634,
          );
        }
        tx.notify(L.message635, service.title, '/payments/$draftId');
        return result;
      }, fault: 'payment');
}
