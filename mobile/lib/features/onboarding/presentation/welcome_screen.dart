import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';
import 'iran_outline_illustration.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});
  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  int slide = 0;
  String selected = 'USR-DEMO-001';
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    final onboarding = !repo.settings.flag('onboarded');

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              key: const PageStorageKey('welcome'),
              padding: const EdgeInsetsDirectional.fromSTEB(
                Brand.spaceLg,
                Brand.spaceMd,
                Brand.spaceLg,
                Brand.spaceXl,
              ),
              children: [
                const _WelcomeHero(
                  brand: L.message698,
                  tagline: L.message594,
                ),
                const SizedBox(height: Brand.spaceXl),
                if (onboarding) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: i == slide ? 28 : 8,
                        height: 8,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: i == slide
                              ? Brand.primary
                              : Colors.blueGrey.shade200,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Brand.spaceLg),
                  FilledButton(
                    onPressed: () => slide < 2
                        ? setState(() => slide++)
                        : repo.configure({'onboarded': true}),
                    child: Text(slide < 2 ? L.message597 : L.message598),
                  ),
                  if (slide > 0) ...[
                    const SizedBox(height: Brand.spaceMd),
                    OutlinedButton(
                      onPressed: () => setState(() => slide--),
                      child: const Text(L.message599),
                    ),
                  ],
                  TextButton(
                    onPressed: () => repo.configure({'onboarded': true}),
                    child: const Text(L.message600),
                  ),
                ] else ...[
                  Text(
                    L.message601,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: Brand.spaceMd),
                  RadioGroup<String>(
                    groupValue: selected,
                    onChanged: (value) => setState(() => selected = value!),
                    child: Column(
                      children: [
                        for (final profile in repo.all('profile'))
                          RadioListTile<String>(
                            value: profile.id,
                            title: Text(profile.title),
                            subtitle: const Text(L.message602),
                            contentPadding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Brand.spaceMd),
                  FilledButton(
                    key: const Key('login'),
                    onPressed: busy
                        ? null
                        : () async {
                            setState(() => busy = true);
                            await runAction(
                              context,
                              () => repo.login(selected),
                            );
                            if (mounted) setState(() => busy = false);
                          },
                    child: const Text(L.message603),
                  ),
                  const SizedBox(height: Brand.spaceXl),
                  Text(
                    demoDisclaimer,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withValues(alpha: .85),
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero({required this.brand, required this.tagline});

  final String brand, tagline;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Brand.radiusXl),
      child: SizedBox(
        height: 320,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF05080F)),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                Brand.spaceLg,
                Brand.spaceMd,
                Brand.spaceLg,
                88,
              ),
              child: IranOutlineIllustration(),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x0005080F),
                    Color(0x2205080F),
                    Color(0xB3173B68),
                    Brand.primary,
                  ],
                  stops: [0, .5, .78, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Brand.spaceXl,
                Brand.spaceLg,
                Brand.spaceXl,
                Brand.spaceXl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  Text(
                    brand,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF8EE5DA).withValues(alpha: .95),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
