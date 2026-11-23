import '../localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/app_providers.dart';
import '../../data/demo_repository.dart';
import '../../domain/entities/entity.dart';
import '../localization/formatters.dart';
import 'theme.dart';

const demoDisclaimer = L.message001;

class DemoLabel extends StatelessWidget {
  const DemoLabel({super.key, this.text = demoDisclaimer, this.danger = false});
  final String text;
  final bool danger;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: danger
          ? Theme.of(context).colorScheme.errorContainer
          : Theme.of(
              context,
            ).colorScheme.secondaryContainer.withValues(alpha: .45),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        height: 1.6,
        color: danger
            ? Theme.of(context).colorScheme.onErrorContainer
            : Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
    this.scrollKey,
    this.assistant = true,
  });
  final String title;
  final String? subtitle;
  final List<Widget> children, actions;
  final String? scrollKey;
  final bool assistant;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: ListView(
          key: PageStorageKey(scrollKey ?? title),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                    ],
                  ),
                ),
                ...actions,
              ],
            ),
            const SizedBox(height: 20),
            for (final child in children) ...[
              child,
              const SizedBox(height: 16),
            ],
            if (assistant)
              TextButton.icon(
                onPressed: () => context.push(
                  '/assistant?contextRoute=${Uri.encodeComponent(GoRouterState.of(context).uri.toString())}',
                ),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text(L.message002),
              ),
            const DemoLabel(),
          ],
        ),
      ),
    ),
  );
}

class DetailScaffold extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.child,
    this.title = L.message003,
  });
  final Widget child;
  final String title;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      leading: IconButton(
        tooltip: L.message004,
        icon: const BackButtonIcon(),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      ),
      actions: [
        IconButton(
          tooltip: L.message005,
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.home_outlined),
        ),
      ],
    ),
    body: child,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 16,
    children: [
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      if (action != null) TextButton(onPressed: onTap, child: Text(action!)),
    ],
  );
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.article_outlined,
    this.onTap,
    this.trailing,
    this.child,
    this.color,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing, child;
  final Color? color;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (color ?? Brand.primary).withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color ?? Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(height: 1.6),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  const Icon(Icons.chevron_right),
              ],
            ),
            if (child != null) ...[const SizedBox(height: 14), child!],
          ],
        ),
      ),
    ),
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(
      status == 'actionRequired'
          ? Icons.error_outline
          : status == 'resolved' || status == 'success'
          ? Icons.check_circle_outline
          : Icons.timelapse,
      size: 17,
    ),
    label: Text(statusLabel(status)),
    visualDensity: VisualDensity.compact,
  );
}

class CaseCard extends ConsumerWidget {
  const CaseCard(this.entity, {super.key});
  final Entity entity;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repositoryProvider);
    return InfoCard(
      title: entity.title,
      subtitle:
          '${fa(entity.id)}\n${repo.name('authority', entity.text('authorityId'))}\n${displayDate(entity.text('updatedAt'))}',
      icon: Icons.folder_outlined,
      onTap: () => context.push('/inbox/${entity.id}'),
      child: Wrap(
        spacing: 8,
        children: [
          StatusChip(entity.status),
          if (entity.status == 'actionRequired') const Text(L.message006),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.message = L.message007,
    this.action = L.message008,
    this.route = '/services',
    this.onAction,
  });
  final String message, action, route;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => InfoCard(
    title: message,
    icon: Icons.inbox_outlined,
    child: OutlinedButton(
      onPressed: onAction ?? () => context.go(route),
      child: Text(action),
    ),
  );
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.onChanged,
    this.hint = L.message009,
    this.controller,
  });
  final ValueChanged<String> onChanged;
  final String hint;
  final TextEditingController? controller;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: hint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: controller == null
          ? null
          : IconButton(
              tooltip: L.message010,
              onPressed: () {
                controller!.clear();
                onChanged('');
              },
              icon: const Icon(Icons.close),
            ),
    ),
  );
}

class ChoiceStrip extends StatelessWidget {
  const ChoiceStrip({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelect,
  });
  final Map<String, String> values;
  final String selected;
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: values.entries
        .map(
          (e) => ChoiceChip(
            label: Text(e.value),
            selected: selected == e.key,
            onSelected: (_) => onSelect(e.key),
          ),
        )
        .toList(),
  );
}

class RepositoryGate extends ConsumerStatefulWidget {
  const RepositoryGate({super.key, required this.kind, required this.builder});
  final String kind;
  final Widget Function(DemoRepository repo) builder;
  @override
  ConsumerState<RepositoryGate> createState() => _RepositoryGateState();
}

class _RepositoryGateState extends ConsumerState<RepositoryGate> {
  Future<void>? future;
  String config = '';
  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    final next =
        '${repo.settings.text('forcedError')}/${repo.settings.number('latency')}/${widget.kind}';
    if (future == null || config != next) {
      config = next;
      future = repo.checkRead(widget.kind);
    }
    return FutureBuilder<void>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return PageFrame(
            title: L.message011,
            assistant: false,
            children: [
              DemoLabel(text: errorMessage(snapshot.error!)),
              FilledButton(
                onPressed: () => setState(() {
                  future = null;
                }),
                child: const Text(L.message012),
              ),
              OutlinedButton(
                onPressed: () => repo.configure({'forcedError': ''}),
                child: const Text(L.message013),
              ),
              TextButton(
                onPressed: () => context.push('/demo'),
                child: const Text(L.message014),
              ),
            ],
          );
        }
        return widget.builder(repo);
      },
    );
  }
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String message,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(L.message015),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(L.message016),
          ),
        ],
      ),
    ) ??
    false;
Future<T?> runAction<T>(
  BuildContext context,
  Future<T> Function() action, {
  String? success,
}) async {
  try {
    final result = await action();
    if (context.mounted && success != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(success)));
    }
    return result;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
    return null;
  }
}

Future<void> copyId(BuildContext context, String id) async {
  await Clipboard.setData(ClipboardData(text: id));
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(L.message017)));
  }
}

class KeyValue extends StatelessWidget {
  const KeyValue(this.label, this.value, {super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        SelectableText(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}
