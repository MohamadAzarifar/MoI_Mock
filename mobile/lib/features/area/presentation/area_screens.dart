import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import '../../../core/localization/formatters.dart';
import '../../../domain/entities/entity.dart';

class RegionSelectorScreen extends StatelessWidget {
  const RegionSelectorScreen({super.key, this.nextRoute});
  final String? nextRoute;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'region',
    builder: (repo) => PageFrame(
      title: L.message303,
      subtitle: L.message304,
      children: [
        const DemoLabel(text: L.message305),
        for (final region
            in repo
                .all('region')
                .where((e) => e.text('level') == 'urbanDistrict'))
          InfoCard(
            title: region.title,
            subtitle: repo.name('region', region.text('parentId')),
            icon: region.id == repo.regionId
                ? Symbols.check_circle_rounded
                : Symbols.location_on_rounded,
            onTap: () async {
              final saved = await runAction(context, () async {
                await repo.selectRegion(region.id);
                return true;
              });
              if (saved != true) return;
              if (context.mounted) {
                if (nextRoute != null) {
                  context.go(nextRoute!);
                } else if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/home');
                }
              }
            },
          ),
      ],
    ),
  );
}

class AreaScreen extends StatefulWidget {
  const AreaScreen({super.key, this.section = 'all'});
  final String section;
  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  String status = 'all';
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'area',
    builder: (repo) => PageFrame(
      title: L.message155,
      subtitle: repo.name('region', repo.regionId),
      children: [
        InfoCard(
          title: L.message167,
          subtitle: L.message306(
            repo.name(
              'region',
              repo.get('region', repo.regionId)!.text('parentId'),
            ),
            repo.name('region', repo.regionId),
          ),
          icon: Symbols.location_on_rounded,
          color: Brand.teal,
          onTap: () => context.push('/area/selector'),
        ),
        FilledButton.icon(
          onPressed: () => context.push('/area/map'),
          icon: const Icon(Symbols.map_rounded),
          label: const Text(L.message307),
        ),
        const SectionTitle(L.message308),
        for (final c in repo.local('center'))
          InfoCard(
            title: c.title,
            subtitle: c.text('hours'),
            icon: Symbols.apartment_rounded,
            onTap: () => context.push('/area/centers/${c.id}'),
          ),
        const SectionTitle(L.message309),
        ChoiceStrip(
          values: const {
            'all': L.message310,
            'active': L.message311,
            'completed': L.message029,
          },
          selected: status,
          onSelect: (v) => setState(() => status = v),
        ),
        if (repo
            .local('project')
            .where((e) => status == 'all' || e.status == status)
            .isEmpty)
          const EmptyState(
            message: L.message312,
            route: '/area/selector',
            action: L.message313,
          ),
        for (final p
            in repo
                .local('project')
                .where((e) => status == 'all' || e.status == status))
          InfoCard(
            title: p.title,
            subtitle: L.message182(fa(p.number('progress'))),
            icon: Symbols.construction_rounded,
            onTap: () => context.push('/area/projects/${p.id}'),
            child: LinearProgressIndicator(value: p.number('progress') / 100),
          ),
        const SectionTitle(L.message314),
        for (final n in repo.local('notice'))
          InfoCard(
            title: n.title,
            subtitle:
                '${n.text('publisher')} · ${displayDate(n.text('publishedAt'))}',
            icon: Symbols.campaign_rounded,
            onTap: () => context.push('/area/notices/${n.id}'),
          ),
        OutlinedButton.icon(
          onPressed: () => context.push('/civic/reports/new'),
          icon: const Icon(Symbols.add_location_alt_rounded),
          label: const Text(L.message173),
        ),
      ],
    ),
  );
}

class LocalMap extends StatelessWidget {
  const LocalMap({
    super.key,
    required this.points,
    required this.onSelected,
    this.selectedId,
  });
  final List<Entity> points;
  final ValueChanged<Entity> onSelected;
  final String? selectedId;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: AspectRatio(
      aspectRatio: 1.35,
      child: LayoutBuilder(
        builder: (context, c) => Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter())),
            const PositionedDirectional(
              start: 12,
              top: 12,
              child: Chip(label: Text(L.message315)),
            ),
            for (final point in points)
              Positioned(
                left: (point.decimal('x', .5) * (c.maxWidth - 56)),
                top: (point.decimal('y', .5) * (c.maxHeight - 56)),
                child: Semantics(
                  label: L.message316(point.title),
                  button: true,
                  child: IconButton.filled(
                    tooltip: point.title,
                    style: IconButton.styleFrom(
                      backgroundColor: selectedId == point.id
                          ? Brand.primary
                          : Brand.teal,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => onSelected(point),
                    icon: Icon(
                      point.kind == 'shelter'
                          ? Symbols.house_rounded
                          : Symbols.location_on_rounded,
                      color: Colors.white,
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

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFEAF0E9), BlendMode.src);
    final block = Paint()..color = const Color(0xFFD3DFD4);
    for (var x = 0; x < 4; x++) {
      for (var y = 0; y < 4; y++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              x * size.width / 4 + 12,
              y * size.height / 4 + 12,
              size.width / 4 - 24,
              size.height / 4 - 24,
            ),
            const Radius.circular(8),
          ),
          block,
        );
      }
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 14;
    canvas.drawLine(
      Offset(0, size.height * .55),
      Offset(size.width, size.height * .42),
      road,
    );
    canvas.drawLine(
      Offset(size.width * .5, 0),
      Offset(size.width * .38, size.height),
      road,
    );
    final park = Paint()..color = const Color(0xFFAFCDB6);
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * .7,
        size.height * .65,
        size.width * .2,
        size.height * .22,
      ),
      park,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.initialFilter = 'all'});
  final String initialFilter;
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late String filter = widget.initialFilter;
  String? selected;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'center',
    builder: (repo) {
      final centers = filter == 'shelters'
          ? repo.local('shelter')
          : repo
                .local('center')
                .where((e) => filter == 'all' || e.text('category') == filter)
                .toList();
      final point = centers.where((e) => e.id == selected).firstOrNull;
      String route(Entity e) => e.kind == 'shelter'
          ? '/safety/shelters/${e.id}'
          : '/area/centers/${e.id}';
      return PageFrame(
        title: L.message317,
        subtitle: repo.name('region', repo.regionId),
        children: [
          const DemoLabel(text: L.message318),
          ChoiceStrip(
            values: const {
              'all': L.message319,
              'service': L.message320,
              'administrative': L.message321,
              'safety': L.message322,
              'shelters': L.message323,
            },
            selected: filter,
            onSelect: (v) => setState(() {
              filter = v;
              selected = null;
            }),
          ),
          LocalMap(
            points: centers,
            selectedId: selected,
            onSelected: (e) => setState(() => selected = e.id),
          ),
          if (point != null)
            InfoCard(
              title: point.title,
              subtitle: L.message324,
              child: FilledButton(
                onPressed: () => context.push(route(point)),
                child: const Text(L.message325),
              ),
            ),
          const SectionTitle(L.message326),
          if (centers.isEmpty)
            const EmptyState(
              message: L.message327,
              action: L.message313,
              route: '/area/selector',
            ),
          for (final c in centers)
            InfoCard(
              title: c.title,
              icon: Symbols.location_on_rounded,
              onTap: () => context.push(route(c)),
            ),
        ],
      );
    },
  );
}

class CenterScreen extends StatelessWidget {
  const CenterScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'center',
    builder: (repo) {
      final c = repo.get('center', id);
      if (c == null) {
        return const PageFrame(title: L.message328, children: [EmptyState()]);
      }
      return PageFrame(
        title: c.title,
        children: [
          KeyValue(L.message281, c.text('address')),
          KeyValue(L.message329, c.text('hours')),
          KeyValue(L.message280, repo.name('region', c.regionId)),
          KeyValue(L.message330, repo.name('authority', c.text('authorityId'))),
          KeyValue(L.message331, displayDate(c.text('updatedAt'))),
          OutlinedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text(L.message332),
                content: Text(c.text('phone')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(L.message333),
                  ),
                ],
              ),
            ),
            child: const Text(L.message334),
          ),
          const SectionTitle(L.message335),
          for (final s in c.items('serviceIds'))
            InfoCard(
              title: repo.name('service', s as String),
              onTap: () => context.push('/services/$s'),
            ),
          FilledButton(
            onPressed: () => context.push('/appointments/new?centerId=$id'),
            child: const Text(L.message336),
          ),
        ],
      );
    },
  );
}

class ProjectScreen extends StatelessWidget {
  const ProjectScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'project',
    builder: (repo) {
      final p = repo.get('project', id);
      if (p == null) {
        return const PageFrame(title: L.message337, children: [EmptyState()]);
      }
      return PageFrame(
        title: p.title,
        children: [
          Image.asset(
            'assets/illustrations/neighborhood.png',
            semanticLabel: L.message338,
          ),
          KeyValue(L.message339, repo.name('authority', p.text('authorityId'))),
          Text(p.text('description')),
          Text(
            L.message182(fa(p.number('progress'))),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          LinearProgressIndicator(value: p.number('progress') / 100),
          StatusChip(p.status),
          KeyValue(L.message282, displayDate(p.text('updatedAt'))),
          const SectionTitle(L.message340),
          for (final m in p.items('milestones'))
            InfoCard(title: m as String, icon: Symbols.timeline_rounded),
          FilledButton(
            onPressed: () => context.push(
              '/services/SRV-002/apply?title=${Uri.encodeComponent(L.message341(p.title))}',
            ),
            child: const Text(L.message342),
          ),
        ],
      );
    },
  );
}

class NoticeScreen extends StatelessWidget {
  const NoticeScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'notice',
    builder: (repo) {
      final n = repo.get('notice', id);
      return PageFrame(
        title: n?.title ?? L.message343,
        children: [
          if (n != null) ...[
            Text(n.text('body')),
            KeyValue(L.message344, n.text('publisher')),
            KeyValue(L.message345, displayDate(n.text('publishedAt'))),
            KeyValue(
              L.message346,
              n.regionId.isEmpty
                  ? L.message347
                  : repo.name('region', n.regionId),
            ),
            KeyValue(L.message348, n.text('source')),
          ] else
            const EmptyState(),
        ],
      );
    },
  );
}
