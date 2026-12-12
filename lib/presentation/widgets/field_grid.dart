import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class FieldGrid extends StatelessWidget {
  const FieldGrid({super.key, required this.children});

  static const int _maxColumns = 3;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = ((constraints.maxWidth + AppSpacing.lg) / (AppSpacing.fieldMinWidth + AppSpacing.lg)).floor().clamp(1, _maxColumns);
      final width = (constraints.maxWidth - AppSpacing.lg * (columns - 1)) / columns;
      return Wrap(runSpacing: AppSpacing.xl, spacing: AppSpacing.lg, children: [for (final child in children) SizedBox(width: width, child: child)]);
    },
  );
}
