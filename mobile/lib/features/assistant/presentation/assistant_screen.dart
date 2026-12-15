import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/app_providers.dart';
import '../../../app/navigation.dart';
import '../../../core/design_system/assistant_presence.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/floating_app_bar.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';
import '../simulator/local_assistant_engine.dart';

/// Callbacks the sheet chrome can invoke without owning chat state.
class AssistantHeaderActions {
  VoidCallback? showHistory;
  VoidCallback? newChat;
}

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({
    super.key,
    this.intent = '',
    this.contextId = '',
    this.contextRoute = '',
    this.scrollController,
    this.showHeaderActions = true,
    this.headerActions,
  });
  final String intent, contextId, contextRoute;
  /// Shared with [DraggableScrollableSheet] when presented as a modal sheet.
  final ScrollController? scrollController;
  /// When false, history/new-chat live in the sheet chrome instead.
  final bool showHeaderActions;
  final AssistantHeaderActions? headerActions;
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final input = TextEditingController();
  ScrollController? _ownedScroll;
  String? conversationId, error;
  bool busy = false;
  bool restoring = false;
  bool contextChipDismissed = false;
  String failedInput = '';

  ScrollController get scroll => widget.scrollController ?? _ownedScroll!;

  @override
  void initState() {
    super.initState();
    if (widget.scrollController == null) {
      _ownedScroll = ScrollController();
    }
    input.addListener(_onInputChanged);
    Future.microtask(_start);
  }

  @override
  void dispose() {
    input.removeListener(_onInputChanged);
    input.dispose();
    _ownedScroll?.dispose();
    super.dispose();
  }

  void _onInputChanged() => setState(() {});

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
      setState(() {
        conversationId = c.id;
        contextChipDismissed = false;
      });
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
      // Hold thinking presence long enough to read the character.
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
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

  void _showHistory(DemoRepository repo) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .6,
          child: ListView(
            children: [
              const ListTile(title: Text(L.message133)),
              for (final c in repo.all('conversation').reversed)
                ListTile(
                  title: Text(c.title),
                  subtitle: Text(
                    displayDate(c.text('updatedAt'), time: true),
                  ),
                  onTap: () {
                    setState(() => conversationId = c.id);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVoiceSamples() {
    showModalBottomSheet<void>(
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
    );
  }

  void _openContext(String route) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(route);
    }
  }

  Widget actionCard(Map<String, dynamic> card, DemoRepository repo) {
    final kind = card['kind'] as String;
    if (kind == 'prompt') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: ActionChip(
          label: Text(card['title'] as String),
          onPressed: busy ? null : () => send(card['command'] as String),
        ),
      );
    }
    final id = card['id'] as String?;
    final entity = id == null ? null : repo.get(kind, id);
    if (kind == 'case' && entity != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: CaseCard(entity),
      );
    }
    final title = entity?.title.isNotEmpty == true
        ? entity!.title
        : card['title'] as String? ?? L.message130;
    final icon = kind == 'draft'
        ? Symbols.fact_check_rounded
        : Symbols.arrow_forward_rounded;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _ToolResultRow(
        title: title,
        icon: icon,
        onTap: () => context.openRoute(card['route'] as String),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    final scheme = Theme.of(context).colorScheme;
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
    final appBarClearance = FloatingAppBarInset.of(context);
    final contextRoute = conversation?.text('contextRoute') ?? '';
    final showContextChip =
        contextRoute.isNotEmpty && !contextChipDismissed;
    final canSend = !busy && input.text.trim().isNotEmpty;
    final iconColor = scheme.onSurfaceVariant;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    final header = widget.headerActions;
    if (header != null) {
      header.showHistory = () => _showHistory(repo);
      header.newChat = busy ? null : () => _start(force: true);
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            children: [
              if (widget.showHeaderActions)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    FloatingChromeMetrics.horizontalInset,
                    8 + appBarClearance,
                    FloatingChromeMetrics.horizontalInset,
                    0,
                  ),
                  child: Row(
                    children: [
                      const Spacer(),
                      FloatingGlassPill(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FloatingChromeIconButton(
                              icon: Symbols.history_rounded,
                              tooltip: L.message132,
                              onTap: () => _showHistory(repo),
                            ),
                            FloatingChromeIconButton(
                              icon: Symbols.add_comment_rounded,
                              tooltip: L.message134,
                              onTap: () {
                                if (!busy) _start(force: true);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  controller: scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  // When sheet chrome overlays this list, top padding scrolls
                  // under the gradient scrim (same pattern as PageFrame).
                  padding: EdgeInsets.fromLTRB(
                    16,
                    widget.showHeaderActions ? 8 : 8 + appBarClearance,
                    16,
                    16,
                  ),
                  children: [
                  if (messages.isEmpty) ...[
                    const SizedBox(height: 32),
                    const Center(
                      child: AssistantPresence(
                        size: 72,
                        state: AssistantPresenceState.idle,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      L.message137,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      L.message135,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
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
                  ],
                  for (final message in messages)
                    Align(
                      alignment: message.text('sender') == 'user'
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width > 600
                              ? 600
                              : MediaQuery.sizeOf(context).width * 0.92,
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: message.text('sender') == 'user'
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHighest.withValues(
                                  alpha: 0.65,
                                ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              liveRegion:
                                  message == messages.last &&
                                  message.text('sender') == 'assistant',
                              child: SelectableText(message.text('text')),
                            ),
                            if (message.items('cards').isNotEmpty) ...[
                              const SizedBox(height: 10),
                              for (final card in message.items('cards'))
                                actionCard(
                                  Map<String, dynamic>.from(card as Map),
                                  repo,
                                ),
                            ],
                            const SizedBox(height: 6),
                            Text(
                              displayDate(
                                message.text('createdAt'),
                                time: true,
                              ),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (busy)
                    Semantics(
                      liveRegion: true,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AssistantPresence(
                                size: 28,
                                state: AssistantPresenceState.thinking,
                                excludeSemantics: true,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                L.message143,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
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
            if (showContextChip)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InputChip(
                    avatar: Icon(
                      Symbols.link_rounded,
                      size: 18,
                      color: iconColor,
                      weight: 400,
                    ),
                    label: const Text(L.message136),
                    onPressed: () => _openContext(contextRoute),
                    onDeleted: () =>
                        setState(() => contextChipDismissed = true),
                    deleteIconColor: iconColor,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + bottomSafe),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: L.message145,
                        onPressed: busy ? null : _showVoiceSamples,
                        icon: Icon(
                          Symbols.mic_rounded,
                          color: busy
                              ? iconColor.withValues(alpha: 0.38)
                              : iconColor,
                          weight: 400,
                          size: 22,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          key: const Key('chat-input'),
                          controller: input,
                          minLines: 1,
                          maxLines: 4,
                          onSubmitted: send,
                          style: Theme.of(context).textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: L.message150,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('chat-send'),
                        tooltip: L.message152,
                        // Keep enabled while idle so journey tests can wait on
                        // onPressed; send() no-ops on empty text.
                        onPressed: busy ? null : () => send(input.text),
                        icon: Icon(
                          Symbols.send_rounded,
                          color: canSend
                              ? scheme.primary
                              : iconColor.withValues(alpha: 0.45),
                          weight: 400,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _ToolResultRow extends StatelessWidget {
  const _ToolResultRow({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(Brand.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Brand.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary, weight: 400),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              NavChevron(
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
