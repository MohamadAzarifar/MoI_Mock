import '../../../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/components.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'profile',
    builder: (repo) {
      final profile = repo.profile;
      // Logout clears userId (and thus profile) before the router redirect
      // finishes; avoid bang operators during that rebuild.
      if (profile == null) return const SkeletonList();
      return PageFrame(
        title: L.message427,
        children: [
          InfoCard(
            title: profile.title,
            subtitle: L.message428(repo.userId),
            icon: Symbols.person_rounded,
          ),
          KeyValue(
            L.message429,
            repo.name('region', profile.text('residenceRegionId')),
          ),
          InfoCard(
            title: L.message430,
            subtitle: repo.name('region', repo.regionId),
            icon: Symbols.location_on_rounded,
            onTap: () => context.push('/area/selector'),
          ),
          const SectionTitle(L.message431),
          Wrap(
            spacing: 8,
            children: [L.message432, L.message433, L.message434, L.message365]
                .map(
                  (interest) => FilterChip(
                    label: Text(interest),
                    selected: profile.items('interests').contains(interest),
                    onSelected: (selected) {
                      final interests = profile
                          .items('interests')
                          .cast<String>()
                          .toSet();
                      selected
                          ? interests.add(interest)
                          : interests.remove(interest);
                      repo.updateProfile(interests: interests.toList());
                    },
                  ),
                )
                .toList(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(L.message435),
            subtitle: const Text(L.message436),
            value: profile.flag('notifications', true),
            onChanged: (v) => repo.updateProfile(notifications: v),
          ),
          InfoCard(
            title: L.message437,
            icon: Symbols.settings_rounded,
            onTap: () => context.push('/settings'),
          ),
          InfoCard(
            title: L.message014,
            subtitle: L.message438,
            icon: Symbols.tune_rounded,
            onTap: () => context.push('/demo'),
          ),
          InfoCard(
            title: L.message439,
            icon: Symbols.info_rounded,
            onTap: () => context.push('/help'),
          ),
          OutlinedButton(
            onPressed: () async {
              final yes = await confirmAction(
                context,
                L.message440,
                L.message441,
              );
              if (yes && context.mounted) await runAction(context, repo.logout);
            },
            child: const Text(L.message440),
          ),
        ],
      );
    },
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => RepositoryGate(
    kind: 'settings',
    builder: (repo) => PageFrame(
      title: L.message442,
      children: [
        const InfoCard(
          title: L.message443,
          subtitle: L.message444,
          icon: Symbols.language_rounded,
        ),
        const SectionTitle(L.message445),
        ChoiceStrip(
          values: const {
            'system': L.message446,
            'light': L.message447,
            'dark': L.message448,
          },
          selected: repo.settings.text('theme', 'system'),
          onSelect: (v) => repo.configure({'theme': v}),
        ),
        const SectionTitle(L.message449),
        Slider(
          min: 1,
          max: 2,
          divisions: 4,
          label: L.message450(
            (repo.settings.decimal('textScale', 1) * 100).round(),
          ),
          value: repo.settings.decimal('textScale', 1),
          onChanged: (v) => repo.configure({'textScale': v}),
        ),
        const Text(L.message451),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(L.message452),
          value: repo.settings.flag('highContrast'),
          onChanged: (v) => repo.configure({'highContrast': v}),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(L.message453),
          value: repo.settings.flag('reduceMotion'),
          onChanged: (v) => repo.configure({'reduceMotion': v}),
        ),
        InfoCard(
          title: L.message454,
          onTap: () => context.push('/public/privacy'),
        ),
        OutlinedButton(
          onPressed: () => context.push('/demo'),
          child: const Text(L.message455),
        ),
      ],
    ),
  );
}
