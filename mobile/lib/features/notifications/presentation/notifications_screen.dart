import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool unread = false;
  String type = 'all';
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'notification',
    builder: (repo) {
      final rows =
          repo
              .all('notification')
              .where(
                (e) =>
                    (!unread || !e.flag('isRead')) &&
                    (type == 'all' || e.text('type') == type),
              )
              .toList()
            ..sort(
              (a, b) => b.text('createdAt').compareTo(a.text('createdAt')),
            );
      return PageFrame(
        title: L.message043,
        subtitle: L.message501(fa(repo.unreadCount)),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(L.message502),
            value: unread,
            onChanged: (v) => setState(() => unread = v),
          ),
          ChoiceStrip(
            values: const {
              'all': L.message215,
              'event': L.message503,
              'sample': L.message504,
            },
            selected: type,
            onSelect: (v) => setState(() => type = v),
          ),
          OutlinedButton(
            onPressed: () => runAction(context, repo.markAllRead),
            child: const Text(L.message505),
          ),
          if (rows.isEmpty)
            const EmptyState(
              message: L.message506,
              action: L.message005,
              route: '/home',
            ),
          for (final n in rows)
            InfoCard(
              title: n.title,
              subtitle:
                  '${n.text('body')}\n${n.text('publisher')} · ${displayDate(n.text('createdAt'), time: true)}',
              icon: n.flag('isRead')
                  ? Symbols.notifications_rounded
                  : Symbols.notifications_active_rounded,
              onTap: () async {
                await runAction(context, () => repo.markNotification(n.id));
                if (context.mounted) context.openRoute(n.text('target'));
              },
              trailing: IconButton(
                tooltip: L.message507,
                icon: const Icon(Symbols.delete_rounded),
                onPressed: () =>
                    runAction(context, () => repo.deleteNotification(n.id)),
              ),
            ),
        ],
      );
    },
  );
}
