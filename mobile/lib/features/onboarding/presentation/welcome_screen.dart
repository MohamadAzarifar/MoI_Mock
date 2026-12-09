import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/app_providers.dart';
import '../../../core/design_system/components.dart';
import '../../../core/design_system/theme.dart';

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
    const titles = [L.message588, L.message589, L.message590];
    const descriptions = [L.message591, L.message592, L.message593];
    return Scaffold(
      body: PageFrame(
        title: L.message003,
        subtitle: L.message594,
        assistant: false,
        showDemoLabel: true,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Brand.primary,
              borderRadius: BorderRadius.circular(Brand.radiusXl),
            ),
            child: Column(
              children: [
                const Icon(Icons.hub_outlined, size: 72, color: Colors.white),
                const SizedBox(height: 18),
                Text(
                  onboarding ? titles[slide] : L.message595,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  onboarding ? descriptions[slide] : L.message596,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, height: 1.7),
                ),
              ],
            ),
          ),
          if (onboarding) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Container(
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
            FilledButton(
              onPressed: () => slide < 2
                  ? setState(() => slide++)
                  : repo.configure({'onboarded': true}),
              child: Text(slide < 2 ? L.message597 : L.message598),
            ),
            if (slide > 0)
              OutlinedButton(
                onPressed: () => setState(() => slide--),
                child: const Text(L.message599),
              ),
            TextButton(
              onPressed: () => repo.configure({'onboarded': true}),
              child: const Text(L.message600),
            ),
          ] else ...[
            const DemoLabel(text: L.message601),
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
                    ),
                ],
              ),
            ),
            FilledButton(
              key: const Key('login'),
              onPressed: busy
                  ? null
                  : () async {
                      setState(() => busy = true);
                      await runAction(context, () => repo.login(selected));
                      if (mounted) setState(() => busy = false);
                    },
              child: const Text(L.message603),
            ),
          ],
        ],
      ),
    );
  }
}
