import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../core/design_system/theme.dart';

class HomeRegionWeatherChip extends StatelessWidget {
  const HomeRegionWeatherChip({
    super.key,
    required this.regionName,
    required this.onPressed,
  });

  final String regionName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: ActionChip(
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: Brand.teal),
        avatar: const Icon(
          Symbols.location_on_rounded,
          size: 16,
          color: Brand.teal,
        ),
        label: Text(
          regionName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
