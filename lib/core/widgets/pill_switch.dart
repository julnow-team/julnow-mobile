import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';

typedef PillOption<T> = ({T value, String label, Widget child});

// Two choices side by side, the purple part slides to the picked one
class PillSwitch<T> extends StatelessWidget {
  const PillSwitch({
    super.key,
    required this.first,
    required this.second,
    required this.value,
    required this.onChanged,
  });

  final PillOption<T> first;
  final PillOption<T> second;
  final T value;
  final ValueChanged<T> onChanged;

  static const _width = 44.0;
  static const _height = 34.0;

  @override
  Widget build(BuildContext context) {
    // Higher than the pill, so it is easy to tap
    return SizedBox(
      width: _width * 2 + 6,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: _height + 6,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: context.colors.fill,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: value == first.value
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: Container(
                width: _width,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
          ),
          // Very large system text would not fit in the pill
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              children: [
                for (final option in [first, second]) _option(context, option),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, PillOption<T> option) {
    final selected = option.value == value;
    final color = selected ? Colors.white : context.colors.textSecondary;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: option.label,
        excludeSemantics: true,
        onTap: () => onChanged(option.value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(option.value),
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(color: color, size: 18),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                child: option.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
