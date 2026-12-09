import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'appointment',
    builder: (repo) => PageFrame(
      title: L.message264,
      children: [
        FilledButton.icon(
          onPressed: () => context.push('/appointments/new'),
          icon: const Icon(Symbols.add_rounded),
          label: const Text(L.message108),
        ),
        if (repo.all('appointment').isEmpty)
          const EmptyState(
            message: L.message349,
            route: '/appointments/new',
            action: L.message175,
          ),
        for (final a in repo.all('appointment'))
          InfoCard(
            title: repo.name('center', a.text('centerId')),
            subtitle:
                '${repo.name('service', a.text('serviceId'))}\n${displayDate(repo.get('slot', a.text('slotId'))!.text('startsAt'), time: true)}\n${fa(a.id)}',
            icon: Symbols.calendar_month_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(a.status),
                if (a.status != 'cancelled')
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => context.push(
                          '/appointments/new?appointmentId=${a.id}&centerId=${a.text('centerId')}&serviceId=${a.text('serviceId')}',
                        ),
                        child: const Text(L.message350),
                      ),
                      TextButton(
                        onPressed: () async {
                          final yes = await confirmAction(
                            context,
                            L.message351,
                            L.message352,
                          );
                          if (yes && context.mounted) {
                            await runAction(
                              context,
                              () =>
                                  repo.cancelAppointment(a.id, confirmed: true),
                            );
                          }
                        },
                        child: const Text(L.message351),
                      ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({
    super.key,
    this.centerId = '',
    this.serviceId = 'SRV-003',
    this.appointmentId,
  });
  final String centerId, serviceId;
  final String? appointmentId;
  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  late String center = widget.centerId, service = widget.serviceId;
  String? slot;
  bool confirmed = false, busy = false;
  String? error;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'appointment',
    builder: (repo) {
      final centers = repo
          .all('center')
          .where(
            (e) =>
                e.items('serviceIds').contains(service) &&
                (widget.centerId.isNotEmpty || e.regionId == repo.regionId),
          )
          .toList();
      final slots = repo
          .all('slot')
          .where((s) => s.text('centerId') == center)
          .toList();
      return PageFrame(
        title: widget.appointmentId == null ? L.message353 : L.message354,
        children: [
          DropdownButtonFormField<String>(
            initialValue: service,
            isExpanded: true,
            decoration: const InputDecoration(labelText: L.message066),
            items: ['SRV-002', 'SRV-003', 'SRV-015']
                .map(
                  (s) => DropdownMenuItem(
                    value: s,
                    child: Text(
                      repo.name('service', s),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() {
              service = v!;
              slot = null;
              confirmed = false;
            }),
          ),
          DropdownButtonFormField<String>(
            initialValue: centers.any((e) => e.id == center) ? center : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: L.message355),
            items: centers
                .map(
                  (e) => DropdownMenuItem(
                    value: e.id,
                    child: Text(e.title, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() {
              center = v!;
              slot = null;
              confirmed = false;
            }),
          ),
          const SectionTitle(L.message356),
          if (center.isEmpty) const Text(L.message357),
          RadioGroup<String>(
            groupValue: slot,
            onChanged: (v) => setState(() {
              slot = v;
              confirmed = false;
            }),
            child: Column(
              children: [
                for (final s in slots)
                  RadioListTile<String>(
                    value: s.id,
                    enabled:
                        s.number('reserved') < s.number('capacity') &&
                        !repo.clock.expired(s.text('startsAt')),
                    title: Text(displayDate(s.text('startsAt'), time: true)),
                    subtitle: Text(
                      repo.clock.expired(s.text('startsAt'))
                          ? L.message358
                          : L.message359(
                              fa(s.number('capacity') - s.number('reserved')),
                            ),
                    ),
                  ),
              ],
            ),
          ),
          if (slot != null)
            InfoCard(
              title: L.message360,
              subtitle:
                  '${repo.name('service', service)}\n${repo.name('center', center)}\n${displayDate(repo.get('slot', slot!)!.text('startsAt'), time: true)}',
              icon: Symbols.event_available_rounded,
            ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: confirmed,
            onChanged: slot == null
                ? null
                : (v) => setState(() => confirmed = v!),
            title: const Text(L.message361),
          ),
          if (error != null) DemoLabel(danger: true, text: error!),
          FilledButton(
            key: const Key('book-appointment'),
            onPressed: !confirmed || slot == null || busy
                ? null
                : () async {
                    setState(() => busy = true);
                    try {
                      await repo.bookAppointment(
                        slot!,
                        service,
                        confirmed: true,
                        appointmentId: widget.appointmentId,
                      );
                      if (context.mounted) context.go('/appointments');
                    } catch (e) {
                      if (mounted) setState(() => error = errorMessage(e));
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  },
            child: Text(busy ? L.message362 : L.message363),
          ),
        ],
      );
    },
  );
}
