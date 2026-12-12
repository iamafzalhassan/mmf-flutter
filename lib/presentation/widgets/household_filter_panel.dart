import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/filter_criterion.dart';
import 'package:mmf/domain/entities/household_filter.dart';
import 'package:mmf/presentation/widgets/app_dropdown.dart';
import 'package:mmf/presentation/widgets/app_text_field.dart';
import 'package:mmf/presentation/widgets/filter_criterion_labels.dart';
import 'package:mmf/presentation/widgets/surface_card.dart';

class HouseholdFilterPanel extends StatefulWidget {
  const HouseholdFilterPanel({super.key, required this.filter, required this.onChanged});

  static const String anyOption = 'Any';

  final HouseholdFilter filter;

  final ValueChanged<HouseholdFilter> onChanged;

  @override
  State<HouseholdFilterPanel> createState() => _HouseholdFilterPanelState();
}

class _HouseholdFilterPanelState extends State<HouseholdFilterPanel> {
  bool _isEditingAge = false;

  int _resetCount = 0;

  void _reset() {
    setState(() => _resetCount++);
    widget.onChanged(widget.filter.cleared());
  }

  Widget _buildCriterion(FilterCriterion criterion) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: AppDropdown(
      items: [HouseholdFilterPanel.anyOption, ...criterion.options],
      label: criterion.label,
      onChanged: (value) => _setCriterion(criterion, value),
      value: widget.filter.criteria[criterion] ?? HouseholdFilterPanel.anyOption,
    ),
  );

  void _setCriterion(FilterCriterion criterion, String value) {
    final criteria = Map.of(widget.filter.criteria);
    if (value == HouseholdFilterPanel.anyOption) {
      criteria.remove(criterion);
    } else {
      criteria[criterion] = value;
    }
    widget.onChanged(HouseholdFilter(criteria: Map.unmodifiable(criteria), maxAge: widget.filter.maxAge, minAge: widget.filter.minAge, query: widget.filter.query));
  }

  Widget _buildAgeField(String label, int? value, ValueChanged<String> onChanged) => AppTextField(
    key: ValueKey('$label-$_resetCount'),
    hintText: HouseholdFilterPanel.anyOption,
    initialValue: value?.toString() ?? '',
    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
    keyboardType: TextInputType.number,
    label: label,
    onChanged: onChanged,
  );

  void _setMaxAge(String value) => widget.onChanged(HouseholdFilter(criteria: widget.filter.criteria, maxAge: int.tryParse(value), minAge: widget.filter.minAge, query: widget.filter.query));

  void _setMinAge(String value) => widget.onChanged(HouseholdFilter(criteria: widget.filter.criteria, maxAge: widget.filter.maxAge, minAge: int.tryParse(value), query: widget.filter.query));

  @override
  void didUpdateWidget(HouseholdFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditingAge && widget.filter.activeCount == 0 && oldWidget.filter.activeCount > 0) _resetCount++;
  }

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Filters', style: TextStyle(color: AppColors.ink, fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: -0.3))),
            if (widget.filter.activeCount > 0) TextButton(onPressed: _reset, child: const Text('Reset', style: TextStyle(color: AppColors.danger))),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final criterion in FilterCriterion.values) _buildCriterion(criterion),
        Focus(
          onFocusChange: (hasFocus) => _isEditingAge = hasFocus,
          child: Row(children: [Expanded(child: _buildAgeField('Min Age', widget.filter.minAge, _setMinAge)), const SizedBox(width: AppSpacing.md), Expanded(child: _buildAgeField('Max Age', widget.filter.maxAge, _setMaxAge))]),
        ),
      ],
    ),
  );
}
