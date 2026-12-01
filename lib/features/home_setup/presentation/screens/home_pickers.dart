import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/home_setup_providers.dart';
import '../../domain/home_setup.dart';

/// App bar whose search icon turns the title into a search field, as on the
/// Select Country and Select City screens.
class _SearchableAppBar extends StatefulWidget implements PreferredSizeWidget {
  const _SearchableAppBar({required this.title, required this.hint, required this.onQuery});

  final String title;
  final String hint;
  final ValueChanged<String> onQuery;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<_SearchableAppBar> createState() => _SearchableAppBarState();
}

class _SearchableAppBarState extends State<_SearchableAppBar> {
  bool _searching = false;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: _searching
          ? TextField(
              key: const ValueKey('picker-search'),
              autofocus: true,
              decoration: InputDecoration(hintText: widget.hint, border: InputBorder.none, filled: false),
              onChanged: widget.onQuery,
            )
          : Text(widget.title),
      actions: [
        IconButton(
          tooltip: _searching ? 'Close search' : 'Search',
          icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
          onPressed: () {
            setState(() => _searching = !_searching);
            if (!_searching) widget.onQuery('');
          },
        ),
      ],
    );
  }
}

bool _matches(String text, String query) => query.isEmpty || text.toLowerCase().contains(query.toLowerCase());

/// Select Country: returns the country name.
class SelectCountryScreen extends ConsumerStatefulWidget {
  const SelectCountryScreen({super.key});

  @override
  ConsumerState<SelectCountryScreen> createState() => _SelectCountryScreenState();
}

class _SelectCountryScreenState extends ConsumerState<SelectCountryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(homeCountriesProvider);
    return Scaffold(
      appBar: _SearchableAppBar(
        title: 'Select Country',
        hint: 'Search country',
        onQuery: (q) => setState(() => _query = q.trim()),
      ),
      body: AsyncValueView<List<CountryOption>>(
        value: countries,
        onRetry: () => ref.invalidate(homeCountriesProvider),
        data: (all) {
          final shown = all.where((c) => _matches(c.name, _query)).toList();
          if (shown.isEmpty) {
            return const EmptyState(icon: Icons.public_off_rounded, title: 'No country found');
          }
          return ListView.separated(
            itemCount: shown.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => ListTile(
              title: Text(shown[i].name),
              onTap: () => Navigator.of(context).pop(shown[i].name),
            ),
          );
        },
      ),
    );
  }
}

/// Select City: popular cities as a grid, then every city A-Z. Returns the
/// city name.
class SelectCityScreen extends ConsumerStatefulWidget {
  const SelectCityScreen({super.key, this.country});

  final String? country;

  @override
  ConsumerState<SelectCityScreen> createState() => _SelectCityScreenState();
}

class _SelectCityScreenState extends ConsumerState<SelectCityScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cities = ref.watch(homeCitiesProvider(widget.country));
    final theme = Theme.of(context);
    return Scaffold(
      appBar: _SearchableAppBar(
        title: 'Select City',
        hint: 'Search city',
        onQuery: (q) => setState(() => _query = q.trim()),
      ),
      body: AsyncValueView<List<CityOption>>(
        value: cities,
        onRetry: () => ref.invalidate(homeCitiesProvider(widget.country)),
        data: (all) {
          final shown = all.where((c) => _matches(c.name, _query)).toList();
          final popular = _query.isEmpty ? all.where((c) => c.popular).toList() : const <CityOption>[];
          if (shown.isEmpty) {
            return const EmptyState(
              icon: Icons.location_off_outlined,
              title: 'No city found',
              message: 'Only cities with societies on the app are listed.',
            );
          }
          void pick(CityOption city) => Navigator.of(context).pop(city.name);
          return CustomScrollView(
            slivers: [
              if (popular.isNotEmpty)
                SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1.15),
                  itemCount: popular.length,
                  itemBuilder: (context, i) => DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        right: BorderSide(color: theme.colorScheme.outlineVariant),
                        bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                    ),
                    child: InkWell(
                      key: ValueKey('popular-city-${popular[i].name}'),
                      onTap: () => pick(popular[i]),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_city_outlined, size: AppSizes.iconXl, color: theme.colorScheme.outline),
                          const SizedBox(height: AppSpacing.sm),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            child: Text(
                              popular[i].name,
                              style: theme.textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SliverList.separated(
                itemCount: shown.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) => ListTile(
                  title: Text(shown[i].name),
                  subtitle: shown[i].state == null ? null : Text(shown[i].state!),
                  onTap: () => pick(shown[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Society search ("Enter Society Name"). Returns the [SocietyOption].
class SocietySearchScreen extends ConsumerStatefulWidget {
  const SocietySearchScreen({super.key, this.country, this.city});

  final String? country;
  final String? city;

  @override
  ConsumerState<SocietySearchScreen> createState() => _SocietySearchScreenState();
}

class _SocietySearchScreenState extends ConsumerState<SocietySearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final args = (country: widget.country, city: widget.city, query: _query);
    final results = ref.watch(homeSocietiesProvider(args));
    return Scaffold(
      appBar: AppBar(title: const Text('Select Society')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: AppSearchField(
              key: const ValueKey('society-search'),
              hint: 'Enter Society Name',
              autofocus: true,
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          if (widget.city != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Societies in ${widget.city}', style: Theme.of(context).textTheme.labelLarge),
              ),
            ),
          Expanded(
            child: AsyncValueView<List<SocietyOption>>(
              value: results,
              onRetry: () => ref.invalidate(homeSocietiesProvider(args)),
              data: (societies) {
                if (societies.isEmpty) {
                  return const EmptyState(
                    icon: Icons.apartment_rounded,
                    title: 'No society found',
                    message: 'Check the spelling, or ask your society office whether your society uses the app.',
                  );
                }
                return ListView.separated(
                  itemCount: societies.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final society = societies[i];
                    return ListTile(
                      leading: const Icon(Icons.apartment_rounded),
                      title: Text(society.name),
                      subtitle: society.subtitle.isEmpty ? null : Text(society.subtitle),
                      onTap: () => Navigator.of(context).pop(society),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Flat list of one building with "Enter Flat to Search". Returns the
/// [FlatOption].
class FlatPickerScreen extends ConsumerStatefulWidget {
  const FlatPickerScreen({super.key, required this.building});

  final BuildingOption building;

  @override
  ConsumerState<FlatPickerScreen> createState() => _FlatPickerScreenState();
}

class _FlatPickerScreenState extends ConsumerState<FlatPickerScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final flats = ref.watch(homeFlatsProvider(widget.building.id));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.lg),
          child: TextField(
            key: const ValueKey('flat-search'),
            decoration: const InputDecoration(
              hintText: 'Enter Flat to Search',
              prefixIcon: Icon(Icons.search_rounded),
              isDense: true,
            ),
            keyboardType: TextInputType.text,
            onChanged: (q) => setState(() => _query = q.trim()),
          ),
        ),
      ),
      body: AsyncValueView<List<FlatOption>>(
        value: flats,
        onRetry: () => ref.invalidate(homeFlatsProvider(widget.building.id)),
        data: (all) {
          final shown = all.where((f) => _matches(f.display, _query) || _matches(f.label, _query)).toList();
          return ListView.separated(
            itemCount: shown.length + 1,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
                  child: Text(
                    shown.isEmpty ? 'No flat matches "$_query" in ${widget.building.name}' : widget.building.name,
                    style: theme.textTheme.titleSmall,
                  ),
                );
              }
              final flat = shown[i - 1];
              return ListTile(
                key: ValueKey('flat-${flat.id}'),
                leading: Icon(Icons.home_outlined, color: theme.colorScheme.outline),
                title: Text(flat.display),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).pop(flat),
              );
            },
          );
        },
      ),
    );
  }
}
