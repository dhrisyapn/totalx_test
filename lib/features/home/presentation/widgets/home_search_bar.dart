import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Search input pill paired with the dark filter button.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.onClear,
    this.onFilterTap,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onFilterTap;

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
                controller: controller,
                onChanged: onChanged,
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
                  suffixIcon: controller == null
                      ? null
                      : ValueListenableBuilder<TextEditingValue>(
                          valueListenable: controller!,
                          builder: (_, value, _) {
                            if (value.text.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return InkWell(
                              onTap: () {
                                controller!.clear();
                                onClear?.call();
                              },
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppTheme.homeSearchIconColor,
                                ),
                              ),
                            );
                          },
                        ),
                  hintText: 'search by name or phone',
                  hintStyle: AppTheme.homeSearchHintStyle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppTheme.homeDarkSurface,
            borderRadius: BorderRadius.circular(AppTheme.homeFilterRadius),
            child: InkWell(
              onTap: onFilterTap,
              borderRadius: BorderRadius.circular(AppTheme.homeFilterRadius),
              child: const SizedBox(
                width: AppTheme.homeFilterSize,
                height: AppTheme.homeFilterSize,
                child: Icon(
                  Icons.filter_list,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
