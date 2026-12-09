import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/localization/formatters.dart';
import '../../../data/demo_repository.dart';

class CivicScreen extends StatefulWidget {
  const CivicScreen({super.key});
  @override
  State<CivicScreen> createState() => _CivicScreenState();
}

class _CivicScreenState extends State<CivicScreen> {
  String tab = 'discover', pollFilter = 'all';
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'civic',
    builder: (repo) => PageFrame(
      title: L.message157,
      subtitle: L.message208,
      children: [
        ChoiceStrip(
          values: const {'discover': L.message209, 'mine': L.message210},
          selected: tab,
          onSelect: (v) => setState(() => tab = v),
        ),
        if (tab == 'discover') ...[
          InfoCard(
            title: L.message139,
            subtitle: L.message211,
            icon: Symbols.add_location_alt_rounded,
            onTap: () => context.push('/civic/reports/new'),
          ),
          InfoCard(
            title: L.message212,
            subtitle: L.message213,
            icon: Symbols.lightbulb_rounded,
            onTap: () => context.push('/civic/suggestions/new'),
          ),
          SectionTitle(L.message214(fa(repo.local('poll').length))),
          ChoiceStrip(
            values: const {
              'all': L.message215,
              'active': L.message033,
              'ended': L.message216,
            },
            selected: pollFilter,
            onSelect: (v) => setState(() => pollFilter = v),
          ),
          for (final p
              in repo
                  .local('poll')
                  .where(
                    (e) =>
                        pollFilter == 'all' ||
                        (pollFilter == 'ended') ==
                            repo.clock.expired(e.text('endsAt')),
                  ))
            InfoCard(
              title: p.title,
              subtitle: repo.clock.expired(p.text('endsAt'))
                  ? L.message217
                  : L.message218,
              icon: Symbols.poll_rounded,
              onTap: () => context.push('/civic/polls/${p.id}'),
            ),
          SectionTitle(L.message219(fa(repo.local('campaign').length))),
          for (final c in repo.local('campaign'))
            InfoCard(
              title: c.title,
              subtitle: L.message220(
                fa(c.number('capacity') - c.number('registered')),
              ),
              icon: Symbols.volunteer_activism_rounded,
              onTap: () => context.push('/civic/volunteer/${c.id}'),
            ),
        ] else ...[
          Text(
            L.message221(
              fa(repo.all('issue').length),
              fa(repo.all('suggestion').length),
              fa(repo.all('vote').length),
            ),
          ),
          const SectionTitle(L.message222),
          if (repo.myCases
              .where(
                (e) =>
                    ['localIssue', 'suggestion'].contains(e.text('caseType')),
              )
              .isEmpty)
            const EmptyState(
              message: L.message223,
              route: '/civic/reports/new',
              action: L.message224,
            ),
          ...repo.myCases
              .where(
                (e) =>
                    ['localIssue', 'suggestion'].contains(e.text('caseType')),
              )
              .map(CaseCard.new),
          const SectionTitle(L.message225),
          for (final v in repo.all('vote'))
            InfoCard(
              title: repo.name('poll', v.text('pollId')),
              subtitle: L.message226,
              onTap: () => context.push('/civic/polls/${v.text('pollId')}'),
            ),
          const SectionTitle(L.message227),
          for (final e in repo.all('enrollment'))
            InfoCard(
              title: repo.name('campaign', e.text('campaignId')),
              subtitle: statusLabel(e.status),
              onTap: () =>
                  context.push('/civic/volunteer/${e.text('campaignId')}'),
            ),
        ],
      ],
    ),
  );
}

class PollScreen extends StatefulWidget {
  const PollScreen(this.id, {super.key});
  final String id;
  @override
  State<PollScreen> createState() => _PollScreenState();
}

class _PollScreenState extends State<PollScreen> {
  int? selected;
  bool busy = false;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'poll',
    builder: (repo) {
      final p = repo.get('poll', widget.id);
      if (p == null) {
        return const PageFrame(title: L.message228, children: [EmptyState()]);
      }
      final vote = repo
          .all('vote')
          .where((e) => e.text('pollId') == p.id)
          .firstOrNull;
      final ended = repo.clock.expired(p.text('endsAt'));
      final totals = repo.pollResults(p.id);
      final sum = totals.fold<int>(0, (a, b) => a + b);
      return PageFrame(
        title: p.title,
        children: [
          const DemoLabel(text: L.message229),
          Text(p.text('description')),
          KeyValue(L.message230, p.text('publisher')),
          KeyValue(
            L.message231,
            L.message232(
              displayDate(p.text('startsAt')),
              displayDate(p.text('endsAt')),
            ),
          ),
          if (vote != null)
            InfoCard(
              title: L.message233,
              subtitle: p.items('options')[vote.number('option')] as String,
              icon: Symbols.check_circle_rounded,
            ),
          if (vote == null && !ended) ...[
            RadioGroup<int>(
              groupValue: selected,
              onChanged: (v) => setState(() => selected = v),
              child: Column(
                children: [
                  for (var i = 0; i < p.items('options').length; i++)
                    RadioListTile<int>(
                      value: i,
                      title: Text(p.items('options')[i] as String),
                    ),
                ],
              ),
            ),
            FilledButton(
              onPressed: selected == null || busy
                  ? null
                  : () async {
                      final confirmed = await confirmAction(
                        context,
                        L.message234,
                        L.message235,
                      );
                      if (!confirmed || !context.mounted) return;
                      setState(() => busy = true);
                      await runAction(
                        context,
                        () => repo.vote(p.id, selected!, confirmed: true),
                      );
                      if (mounted) setState(() => busy = false);
                    },
              child: const Text(L.message236),
            ),
          ] else ...[
            Text(ended ? L.message237 : L.message238),
            const SectionTitle(L.message239),
            for (var i = 0; i < totals.length; i++)
              InfoCard(
                title: p.items('options')[i] as String,
                subtitle: L.message240(
                  fa(totals[i]),
                  fa(sum == 0 ? 0 : (totals[i] * 100 / sum).round()),
                ),
                child: LinearProgressIndicator(
                  value: sum == 0 ? 0 : totals[i] / sum,
                ),
              ),
          ],
        ],
      );
    },
  );
}

class VolunteerScreen extends StatelessWidget {
  const VolunteerScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'campaign',
    builder: (repo) {
      final c = repo.get('campaign', id);
      if (c == null) {
        return const PageFrame(title: L.message241, children: [EmptyState()]);
      }
      final enrollment = repo
          .all('enrollment')
          .where((e) => e.text('campaignId') == id && e.status != 'cancelled')
          .firstOrNull;
      return PageFrame(
        title: c.title,
        children: [
          Text(c.text('description')),
          KeyValue(L.message242, c.text('publisher')),
          KeyValue(L.message243, c.text('conditions')),
          KeyValue(L.message244, displayDate(c.text('startsAt'))),
          KeyValue(
            L.message245,
            fa(c.number('capacity') - c.number('registered')),
          ),
          if (enrollment != null)
            const InfoCard(
              title: L.message246,
              subtitle: L.message247,
              icon: Symbols.check_circle_rounded,
            ),
          FilledButton(
            onPressed:
                enrollment == null &&
                    c.number('registered') >= c.number('capacity')
                ? null
                : () async {
                    final yes = await confirmAction(
                      context,
                      enrollment == null ? L.message248 : L.message249,
                      L.message250,
                    );
                    if (yes && context.mounted) {
                      await runAction(
                        context,
                        () => repo.enroll(
                          id,
                          confirmed: true,
                          cancel: enrollment != null,
                        ),
                      );
                    }
                  },
            child: Text(enrollment != null ? L.message249 : L.message251),
          ),
        ],
      );
    },
  );
}

class IssueDetailScreen extends StatelessWidget {
  const IssueDetailScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'case',
    builder: (repo) {
      final issue = repo.get('issue', id);
      final c = issue == null ? null : repo.caseById(issue.text('caseId'));
      return PageFrame(
        title: c?.title ?? L.message252,
        children: [
          if (issue == null || c == null)
            const EmptyState(message: L.message253)
          else ...[
            StatusChip(c.status),
            KeyValue(L.message254, fa(c.id)),
            KeyValue(L.message255, issue.text('description')),
            KeyValue(L.message256, issue.text('location')),
            KeyValue(
              L.message257,
              repo.name('authority', issue.text('authorityId')),
            ),
            FilledButton(
              onPressed: () => context.push('/inbox/${c.id}'),
              child: const Text(L.message258),
            ),
            OutlinedButton(
              onPressed: () async {
                final yes = await confirmAction(
                  context,
                  L.message259,
                  L.message260,
                );
                if (yes && context.mounted) context.go('/inbox');
              },
              child: const Text(L.message261),
            ),
          ],
        ],
      );
    },
  );
}
