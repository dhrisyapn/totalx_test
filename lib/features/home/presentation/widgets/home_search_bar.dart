import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Search input pill paired with the dark filter button.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.homeHorizontalPadding,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: AppTheme.homeSearchHeight,
              decoration: BoxDecoration(
                color: AppTheme.homeSearchFill,
                borderRadius: BorderRadius.circular(AppTheme.homeSearchRadius),
                border: Border.all(
                  color: AppTheme.homeSearchBorder,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: TextField(
                style: AppTheme.homeSearchInputStyle,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 46,
                    minHeight: 18,
                  ),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 18, right: 10),
                    child: Icon(
                      Icons.search,
                      size: 18,
                      color: AppTheme.homeSearchIconColor,
                    ),
                  ),
                  hintText: 'search by name',
                  hintStyle: AppTheme.homeSearchHintStyle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: AppTheme.homeFilterSize,
            height: AppTheme.homeFilterSize,
            decoration: BoxDecoration(
              color: AppTheme.homeDarkSurface,
              borderRadius: BorderRadius.circular(AppTheme.homeFilterRadius),
            ),
            child: const Icon(
              Icons.filter_list,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
