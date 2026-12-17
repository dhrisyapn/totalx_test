import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/core/widgets/floating_bottom_sheet.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/states/home_state.dart';

/// Modal bottom sheet allowing the user to filter the users list by age.
class UserFilterBottomSheet extends StatelessWidget {
  const UserFilterBottomSheet({
    super.key,
    required this.homeNotifier,
  });

  final HomeNotifier homeNotifier;

  static const _options = [
    (filter: AgeFilter.all, label: 'All'),
    (filter: AgeFilter.below60, label: 'Age: Below 60'),
    (filter: AgeFilter.above60, label: 'Age: Above 60'),
  ];

  /// Shows the age filter bottom sheet UI.
  static Future<void> show(
    BuildContext context, {
    required HomeNotifier homeNotifier,
  }) {
    return showFloatingBottomSheet<void>(
      context: context,
      builder: (_) => UserFilterBottomSheet(homeNotifier: homeNotifier),
    );
  }

  void _selectFilter(BuildContext context, AgeFilter filter) {
    homeNotifier.updateAgeFilter(filter);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: homeNotifier,
      builder: (context, _) {
        final selectedFilter = homeNotifier.state.ageFilter;

        return Material(
          color: AppTheme.homeCardBackground,
          borderRadius: BorderRadius.circular(AppTheme.addUserSheetRadius),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Sort', style: AppTheme.filterTitleStyle),
                ),
                const SizedBox(height: 12),
                for (final option in _options)
                  _FilterOptionTile(
                    label: option.label,
                    isSelected: selectedFilter == option.filter,
                    onTap: () => _selectFilter(context, option.filter),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterOptionTile extends StatelessWidget {
  const _FilterOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            _FilterRadioIndicator(isSelected: isSelected),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label, style: AppTheme.filterOptionStyle),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRadioIndicator extends StatelessWidget {
  const _FilterRadioIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTheme.filterRadioSize,
      height: AppTheme.filterRadioSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.homeCardBackground,
        border: Border.all(
          color: isSelected
              ? AppTheme.linkBlue
              : AppTheme.filterRadioUnselectedBorder,
          width: isSelected
              ? AppTheme.filterRadioSelectedBorderWidth
              : AppTheme.filterRadioUnselectedBorderWidth,
        ),
      ),
    );
  }
}
