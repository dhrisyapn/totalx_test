import 'package:country_picker/country_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Bottom sheet displaying all countries with search by name or dial code.
class CountryBottomSheet extends StatefulWidget {
  const CountryBottomSheet({
    super.key,
    required this.selectedCountry,
  });

  final Country selectedCountry;

  /// Opens the country picker bottom sheet and returns the selected [Country].
  static Future<Country?> show(
    BuildContext context, {
    required Country selectedCountry,
  }) {
    return showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppTheme.homeCardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.loginIconBoxRadius),
        ),
      ),
      builder: (_) => CountryBottomSheet(selectedCountry: selectedCountry),
    );
  }

  @override
  State<CountryBottomSheet> createState() => _CountryBottomSheetState();
}

class _CountryBottomSheetState extends State<CountryBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  late final List<Country> _allCountries;
  late List<Country> _filteredCountries;

  @override
  void initState() {
    super.initState();
    _allCountries = CountryService().getAll();
    _filteredCountries = _allCountries;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCountries = _allCountries;
        return;
      }

      final hasPlus = query.startsWith('+');
      final dialQuery = hasPlus ? query.substring(1).trim() : query;
      if (hasPlus && dialQuery.isEmpty) {
        _filteredCountries = _allCountries;
        return;
      }

      _filteredCountries = _allCountries.where((country) {
        final matchesName =
            !hasPlus && country.name.toLowerCase().contains(query);
        final matchesDialCode =
            dialQuery.isNotEmpty && country.phoneCode.startsWith(dialQuery);
        return matchesName || matchesDialCode;
      }).toList();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;
    final availableHeight = mediaQuery.size.height - bottomInset;
    final maxSheetHeight = availableHeight * 0.8;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: maxSheetHeight > 240 ? maxSheetHeight : availableHeight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.loginHorizontalPadding,
                4,
                AppTheme.loginHorizontalPadding,
                12,
              ),
              child: Text(
                'Select country',
                style: AppTheme.loginHeaderStyle,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.loginHorizontalPadding,
                0,
                AppTheme.loginHorizontalPadding,
                12,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: AppTheme.loginInputTextStyle,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search country or dial code',
                  hintStyle: AppTheme.loginInputHintStyle,
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: AppTheme.loginSubtitleColor,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? InkWell(
                          onTap: _clearSearch,
                          borderRadius: BorderRadius.circular(
                            AppTheme.buttonRadius,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: AppTheme.loginSubtitleColor,
                          ),
                        )
                      : null,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.loginInputRadius,
                    ),
                    borderSide: const BorderSide(
                      color: AppTheme.loginInputBorder,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.loginInputRadius,
                    ),
                    borderSide: const BorderSide(
                      color: AppTheme.loginInputBorder,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.loginInputRadius,
                    ),
                    borderSide: const BorderSide(
                      color: AppTheme.loginTitleColor,
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: AppTheme.loginDividerColor),
            Expanded(
              child: _filteredCountries.isEmpty
                  ? Center(
                      child: Text(
                        'No countries found',
                        style: AppTheme.loginSubtitleStyle,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = _filteredCountries[index];
                        final isSelected =
                            country.countryCode ==
                            widget.selectedCountry.countryCode;

                        return InkWell(
                          onTap: () => Navigator.pop(context, country),
                          child: Container(
                            color: isSelected ? AppTheme.loginSoftBlue : null,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.loginHorizontalPadding,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  country.flagEmoji,
                                  style: AppTheme.loginCountryCodeStyle,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    country.name,
                                    style: isSelected
                                        ? AppTheme.loginCountryCodeStyle
                                        : AppTheme.loginInputTextStyle,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '+${country.phoneCode}',
                                  style: AppTheme.loginCountryCodeStyle,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
