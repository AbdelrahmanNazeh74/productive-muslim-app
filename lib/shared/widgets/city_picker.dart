import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../features/quran/domain/search_form.dart';
import '../l10n/labels.dart';
import '../theme/app_theme.dart';
import 'form_rows.dart';

class CityChoice {
  final String name;
  final double latitude;
  final double longitude;
  const CityChoice(this.name, this.latitude, this.longitude);
}

/// A searchable list of cities, for people who keep their location private.
Future<CityChoice?> showCityPicker(BuildContext context) =>
    showModalBottomSheet<CityChoice>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CityPicker(),
    );

class _CityPicker extends StatefulWidget {
  const _CityPicker();

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = searchForm(_query.toLowerCase());
    final found = [
      for (final city in CityConstants.cities)
        if ((city['label'] as String).toLowerCase().contains(query) ||
            searchForm(city['ar'] as String).contains(query))
          city,
    ];
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.obChooseCity,
                style: context.text.headlineMedium),
            const SizedBox(height: 12),
            TextField(
              style: context.text.bodyLarge,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: context.l10n.fieldCity,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: found.length,
                itemBuilder: (context, i) {
                  final city = found[i];
                  return LinkRow(
                    title: context.labelOf(city),
                    onTap: () => Navigator.pop(
                      context,
                      CityChoice(context.labelOf(city), city['lat'] as double,
                          city['lng'] as double),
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
