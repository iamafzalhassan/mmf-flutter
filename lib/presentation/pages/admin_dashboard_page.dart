import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/presentation/cubits/admin_auth_cubit.dart';
import 'package:mmf/presentation/cubits/households_cubit.dart';
import 'package:mmf/presentation/cubits/households_state.dart';
import 'package:mmf/presentation/pages/household_detail_page.dart';
import 'package:mmf/presentation/widgets/app_loader.dart';
import 'package:mmf/presentation/widgets/eyebrow_label.dart';
import 'package:mmf/presentation/widgets/household_filter_panel.dart';
import 'package:mmf/presentation/widgets/household_tile.dart';
import 'package:mmf/presentation/widgets/member_tile.dart';
import 'package:mmf/presentation/widgets/page_title.dart';
import 'package:mmf/presentation/widgets/segmented_pills.dart';
import 'package:mmf/presentation/widgets/snack_bars.dart';
import 'package:mmf/presentation/widgets/stat_tile.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  static const int _maxColumns = 4;

  Widget _buildHeader(BuildContext context, HouseholdsState state, {required bool hasSidePanel}) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [EyebrowLabel('Admin panel'), SizedBox(height: AppSpacing.md), PageTitle('Mahalla Members')])),
      if (hasSidePanel) ...[Flexible(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: AppSpacing.searchMaxWidth), child: _buildSearch(context))), const SizedBox(width: AppSpacing.md)],
      IconButton(
        icon: state.isLoading ? const AppLoader() : const Icon(Icons.refresh_rounded, size: AppSpacing.iconMd),
        onPressed: state.isLoading ? null : context.read<HouseholdsCubit>().load,
        style: IconButton.styleFrom(backgroundColor: AppColors.surface, disabledBackgroundColor: AppColors.surface, fixedSize: const Size.square(AppSpacing.minTouchTarget), foregroundColor: AppColors.ink),
        tooltip: 'Refresh',
      ),
      const SizedBox(width: AppSpacing.sm),
      IconButton(
        icon: const Icon(Icons.logout_rounded, size: AppSpacing.iconMd),
        onPressed: context.read<AdminAuthCubit>().signOut,
        style: IconButton.styleFrom(backgroundColor: AppColors.ink, fixedSize: const Size.square(AppSpacing.minTouchTarget), foregroundColor: AppColors.onInk),
        tooltip: 'Sign out',
      ),
    ],
  );

  Widget _buildSearch(BuildContext context) => TextField(
    decoration: const InputDecoration(fillColor: AppColors.fieldStrong, hintText: 'Search name, NIC, phone, reference no or address', prefixIcon: Icon(Icons.search_rounded, color: AppColors.muted, size: AppSpacing.iconMd)),
    onChanged: context.read<HouseholdsCubit>().search,
    style: const TextStyle(color: AppColors.ink, fontSize: 16),
  );

  Widget _buildStats(HouseholdsState state) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= AppSpacing.maxContentWidth ? 4 : 2;
      final width = (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns;
      return Wrap(
        runSpacing: AppSpacing.md,
        spacing: AppSpacing.md,
        children: [
          for (final (label, value) in [('Households', state.visibleHouseholds.length), ('Members', state.visibleMembers.length), ('Males', state.maleCount), ('Females', state.femaleCount)])
            SizedBox(width: width, child: StatTile(label: label, value: '$value')),
        ],
      );
    },
  );

  Widget _buildToolbar(BuildContext context, HouseholdsState state, {required bool hasSidePanel}) {
    final cubit = context.read<HouseholdsCubit>();
    final activeCount = state.filter.activeCount;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: AppSpacing.sm,
      spacing: AppSpacing.sm,
      children: [
        SegmentedPills(labels: const ['Households', 'Members'], onSelected: (index) => cubit.showView(HouseholdsView.values[index]), selectedIndex: state.view.index),
        if (!hasSidePanel)
          OutlinedButton.icon(
            icon: const Icon(Icons.tune_rounded, size: AppSpacing.iconMd),
            label: Text(activeCount == 0 ? 'Filters' : 'Filters ($activeCount)'),
            onPressed: Scaffold.of(context).openDrawer,
            style: OutlinedButton.styleFrom(minimumSize: const Size(AppSpacing.none, AppSpacing.minTouchTarget)),
          ),
        if (activeCount > 0) TextButton(onPressed: cubit.clearFilters, child: const Text('Clear filters', style: TextStyle(color: AppColors.danger))),
      ],
    );
  }

  Widget _buildResults(BuildContext context, HouseholdsState state) {
    if (state.isLoading && state.households.isEmpty) return const SliverFillRemaining(hasScrollBody: false, child: Center(child: AppLoader()));
    final isHouseholds = state.view == HouseholdsView.households;
    final count = isHouseholds ? state.visibleHouseholds.length : state.visibleMembers.length;
    if (count == 0) {
      return SliverFillRemaining(hasScrollBody: false, child: Center(child: Text(state.households.isEmpty ? 'No submissions yet.' : 'Nothing matches your search and filters.', style: const TextStyle(color: AppColors.muted, fontSize: 15))));
    }
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.crossAxisExtent / AppSpacing.tileMinWidth).floor().clamp(1, _maxColumns);
        return SliverList.separated(
          itemBuilder:
              (context, row) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: AppSpacing.md),
                      Expanded(child: row * columns + column < count ? _buildTile(context, state, row * columns + column) : const SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
          itemCount: (count / columns).ceil(),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        );
      },
    );
  }

  Widget _buildTile(BuildContext context, HouseholdsState state, int index) {
    if (state.view == HouseholdsView.households) {
      final household = state.visibleHouseholds[index];
      return HouseholdTile(key: ObjectKey(household), household: household, onTap: () => _openHousehold(context, household));
    }
    final (household, member) = state.visibleMembers[index];
    return MemberTile(key: ObjectKey(member), household: household, member: member, onTap: () => _openHousehold(context, household));
  }

  void _openHousehold(BuildContext context, Household household) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => HouseholdDetailPage(household: household)));

  Widget _buildFilterPanel(BuildContext context, HouseholdsState state) => HouseholdFilterPanel(filter: state.filter, onChanged: context.read<HouseholdsCubit>().applyFilter);

  Widget _buildContent(BuildContext context, HouseholdsState state, {required bool hasSidePanel}) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.xl),
        sliver: SliverList.list(
          children: [
            _buildHeader(context, state, hasSidePanel: hasSidePanel),
            if (!hasSidePanel) ...[const SizedBox(height: AppSpacing.xl), _buildSearch(context)],
            const SizedBox(height: AppSpacing.xxl),
            _buildStats(state),
            const SizedBox(height: AppSpacing.xl),
            _buildToolbar(context, state, hasSidePanel: hasSidePanel),
          ],
        ),
      ),
      SliverPadding(padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.none, AppSpacing.xl, AppSpacing.xxl), sliver: _buildResults(context, state)),
    ],
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final hasSidePanel = constraints.maxWidth >= AppSpacing.twoPaneMinWidth;
      return Scaffold(
        drawer:
            hasSidePanel
                ? null
                : Drawer(
                  backgroundColor: AppColors.canvas,
                  width: AppSpacing.filterPanelWidth,
                  child: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(AppSpacing.lg), child: BlocBuilder<HouseholdsCubit, HouseholdsState>(builder: _buildFilterPanel))),
                ),
        body: BlocConsumer<HouseholdsCubit, HouseholdsState>(
          builder:
              (context, state) => SafeArea(
                child:
                    hasSidePanel
                        ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: AppSpacing.filterPanelWidth,
                              child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxl, AppSpacing.none, AppSpacing.xxl), child: _buildFilterPanel(context, state)),
                            ),
                            Expanded(child: _buildContent(context, state, hasSidePanel: true)),
                          ],
                        )
                        : _buildContent(context, state, hasSidePanel: false),
              ),
          listener: (context, state) => context.showErrorSnackBar(state.errorMessage!),
          listenWhen: (previous, current) => current.errorMessage != null && previous.errorMessage != current.errorMessage,
        ),
      );
    },
  );
}
