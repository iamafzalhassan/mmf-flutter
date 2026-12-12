import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class TwoPane extends StatelessWidget {
  const TwoPane({super.key, required this.leading, required this.trailing});

  final List<Widget> leading;
  final List<Widget> trailing;

  Widget _buildStack(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[if (index > 0) const SizedBox(height: AppSpacing.lg), child],
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < AppSpacing.twoPaneMinWidth) return _buildStack([...leading, ...trailing]);
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _buildStack(leading)), const SizedBox(width: AppSpacing.lg), Expanded(child: _buildStack(trailing))]);
    },
  );
}
