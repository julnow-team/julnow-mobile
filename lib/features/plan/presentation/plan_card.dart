import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../booking/presentation/booking_widgets.dart';

// The plan card from Figma: name with a badge, a big line, rows and a button
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.name,
    required this.headline,
    required this.features,
    this.badge,
    this.suffix,
    this.action,
    this.highlighted = false,
  });

  final String name;
  final String headline;
  final String? suffix; // small text after the headline
  final String? badge;
  final List<String> features;
  final Widget? action;
  final bool highlighted; // the current plan

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? colors.accent : colors.border,
          width: highlighted ? 3 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.fill,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                headline,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (suffix != null)
                Text(
                  suffix!,
                  style: TextStyle(fontSize: 14, color: colors.textMuted),
                ),
            ],
          ),
          Divider(height: 28, color: colors.border),
          for (final feature in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('• $feature', style: mutedStyle(context)),
            ),
          if (action != null)
            Align(alignment: Alignment.centerLeft, child: action),
        ],
      ),
    );
  }
}
