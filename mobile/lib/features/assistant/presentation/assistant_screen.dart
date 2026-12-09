import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_providers.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../simulator/local_assistant_engine.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({
    super.key,
    this.intent = '',
    this.contextId = '',
    this.contextRoute = '',
  });
  final String intent, contextId, contextRoute;
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  String? conversationId, error;
  bool busy = false;
  bool restoring = false;
  String failedInput = '';
  @override
  void initState() {
    super.initState();
    Future.microtask(_start);
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _start({bool force = false}) async {
    final repo = ref.read(repositoryProvider);
    try {
      final previous = repo.all('conversation');
      final c =
          !force &&
              widget.contextId.isEmpty &&
              widget.contextRoute.isEmpty &&
              previous.isNotEmpty
          ? previous.last
          : await LocalAssistantEngine(repo).startConversation(
              contextRoute: widget.contextRoute,
              contextId: widget.contextId,
            );
      if (!mounted) return;
      setState(() => conversationId = c.id);
      if (widget.intent.isNotEmpty && !force) {
        await send(switch (widget.intent) {
          'fill_form' => L.message128,
          'track_case' => L.message129,
          _ => widget.intent,
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = errorMessage(e));
    }
  }

  Future<void> send(String message) async {
    if (busy || message.trim().isEmpty || conversationId == null) return;
    setState(() {
      busy = true;
      error = null;
      failedInput = message;
    });
    try {
      await LocalAssistantEngine(
        ref.read(repositoryProvider),
      ).handleTurn(conversationId!, message);
      input.clear();
      failedInput = '';
    } catch (e) {
      if (mounted) setState(() => error = errorMessage(e));
    } finally {
      if (mounted) {
        setState(() => busy = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
        });
      }
    }
  }

  Widget actionCard(Map<String, dynamic> card, DemoRepository repo) {
    final kind = card['kind'] as String;
    if (kind == 'prompt') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OutlinedButton(
          onPressed: busy ? null : () => send(card['command'] as String),
          child: Text(card['title'] as String),
        ),
      );
    }
    final id = card['id'] as String?;
    final entity = id == null ? null : repo.get(kind, id);
    if (kind == 'case' && entity != null) return CaseCard(entity);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InfoCard(
        title: entity?.title.isNotEmpty == true
            ? entity!.title
            : card['title'] as String? ?? L.message130,
        subtitle: kind == 'draft'
            ? entity?.text('description')
            : kind == 'service' && entity != null
            ? '${repo.name('authority', entity.text('authorityId'))}\n${entity.items('requirements').join(' · ')}'
            : null,
        icon: kind == 'draft' ? Symbols.fact_check_rounded : Symbols.arrow_back_rounded,
        onTap: () => context.openRoute(card['route'] as String),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    final conversation = conversationId == null
        ? null
        : repo.get('conversation', conversationId!);
    if (conversationId != null &&
        conversation == null &&
        !restoring &&
        TickerMode.valuesOf(context).enabled) {
      restoring = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await _start(force: true);
        restoring = false;
      });
    }
    final messages = repo
        .all('message')
        .where((e) => e.text('conversationId') == conversationId)
        .toList();
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          L.message131,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Wrap(
                          children: [
                            IconButton(
                              tooltip: L.message132,
                              onPressed: () => showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                builder: (context) => SafeArea(
                                  child: SizedBox(
                                    height:
                                        MediaQuery.sizeOf(context).height * .6,
                                    child: ListView(
                                      children: [
                                        const ListTile(
                                          title: Text(L.message133),
                                        ),
                                        for (final c
                                            in repo
                                                .all('conversation')
                                                .reversed)
                                          ListTile(
                                            title: Text(c.title),
                                            subtitle: Text(
                                              displayDate(
                                                c.text('updatedAt'),
                                                time: true,
                                              ),
                                            ),
                                            onTap: () {
                                              setState(
                                                () => conversationId = c.id,
                                              );
                                              Navigator.pop(context);
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              icon: const Icon(Symbols.history_rounded),
                            ),
                            IconButton(
                              tooltip: L.message134,
                              onPressed: busy
                                  ? null
                                  : () => _start(force: true),
                              icon: const Icon(Symbols.add_comment_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      L.message135,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    if ((conversation?.text('contextRoute') ?? '').isNotEmpty)
                      TextButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(conversation!.text('contextRoute'));
                          }
                        },
                        child: const Text(L.message136),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scroll,
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (messages.isEmpty) ...[
                      const SizedBox(height: 24),
                      Icon(
                        Symbols.auto_awesome_rounded,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                    ],
                    const Text(L.message137),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          [
                                L.message114,
                                L.message138,
                                L.message115,
                                L.message139,
                              ]
                              .map(
                                (s) => ActionChip(
                                  label: Text(s),
                                  onPressed: busy ? null : () => send(s),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 18),
                    for (final message in messages)
                      Align(
                        alignment: message.text('sender') == 'user'
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        child: Container(
                          width: MediaQuery.sizeOf(context).width > 600
                              ? 600
                              : null,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: message.text('sender') == 'user'
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: .5),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.text('sender') == 'user'
                                    ? L.message140
                                    : L.message141,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? const Color(0xFF70DBCE)
                                          : Brand.teal,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Semantics(
                                liveRegion:
                                    message == messages.last &&
                                    message.text('sender') == 'assistant',
                                child: SelectableText(message.text('text')),
                              ),
                              const SizedBox(height: 10),
                              for (final card in message.items('cards'))
                                actionCard(
                                  Map<String, dynamic>.from(card as Map),
                                  repo,
                                ),
                              Text(
                                L.message142(
                                  displayDate(
                                    message.text('createdAt'),
                                    time: true,
                                  ),
                                ),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (busy)
                      Semantics(
                        liveRegion: true,
                        child: AnimatedOpacity(
                          opacity: 1,
                          duration: const Duration(milliseconds: 250),
                          child: const InfoCard(
                            title: L.message143,
                            icon: Symbols.more_horiz_rounded,
                          ),
                        ),
                      ),
                    if (error != null) ...[
                      DemoLabel(text: error!, danger: true),
                      TextButton(
                        onPressed: () => conversationId == null
                            ? _start()
                            : send(failedInput),
                        child: const Text(L.message012),
                      ),
                      TextButton(
                        onPressed: () => context.push('/demo'),
                        child: const Text(L.message144),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: L.message145,
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (context) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const ListTile(title: Text(L.message146)),
                              for (final phrase in [
                                L.message147,
                                L.message148,
                                L.message149,
                              ])
                                ListTile(
                                  title: Text(phrase),
                                  onTap: () {
                                    Navigator.pop(context);
                                    send(phrase);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      icon: const Icon(Symbols.mic_rounded),
                    ),
                    Expanded(
                      child: TextField(
                        key: const Key('chat-input'),
                        controller: input,
                        minLines: 1,
                        maxLines: 4,
                        onSubmitted: send,
                        decoration: InputDecoration(
                          labelText: L.message150,
                          suffixIcon: IconButton(
                            tooltip: L.message151,
                            onPressed: input.clear,
                            icon: const Icon(Symbols.close_rounded),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('chat-send'),
                      tooltip: L.message152,
                      onPressed: busy ? null : () => send(input.text),
                      icon: const Icon(Symbols.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
