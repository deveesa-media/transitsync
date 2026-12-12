import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/egypt_governorates.dart';
import '../../core/models/network.dart';
import '../../core/models/enums.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_normalize.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/governorate_display.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/mode_ui.dart';

const _allLocationFilters = 'الكل';
const _passengerGovernorateNames = [
  'القاهرة',
  'الجيزة',
  'القليوبية',
  'الإسكندرية',
  'البحيرة',
  'مطروح',
  'الدقهلية',
  'الشرقية',
  'الغربية',
  'المنوفية',
  'كفر الشيخ',
  'دمياط',
  'بورسعيد',
  'الإسماعيلية',
  'السويس',
  'شمال سيناء',
  'جنوب سيناء',
  'البحر الأحمر',
  'الفيوم',
  'بني سويف',
  'المنيا',
  'أسيوط',
  'سوهاج',
  'قنا',
  'الأقصر',
  'أسوان',
  'الوادي الجديد',
];

/// Bottom sheet with every station in one simple list.
class StationPickerSheet extends ConsumerStatefulWidget {
  const StationPickerSheet({super.key});

  @override
  ConsumerState<StationPickerSheet> createState() => _StationPickerSheetState();
}

class _StationPickerSheetState extends ConsumerState<StationPickerSheet> {
  String _query = '';
  String _governorate = _allLocationFilters;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final desiredHeight = mediaQuery.size.height * 0.7;
    final availableHeight =
        (mediaQuery.size.height - mediaQuery.viewInsets.bottom)
            .clamp(0.0, mediaQuery.size.height)
            .toDouble();
    final height = availableHeight < desiredHeight
        ? availableHeight
        : desiredHeight;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.chooseStation,
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AppFieldShadow(
                child: TextField(
                  style: appTextFieldStyle(context),
                  onChanged: (value) => setState(() => _query = value),
                  decoration: appInputDecoration(
                    context,
                    context.l10n.stationSearchHint,
                  ).copyWith(prefixIcon: const Icon(Icons.search)),
                ),
              ),
            ),
            _LocationFilters(
              governorate: _governorate,
              onGovernorateChanged: (value) =>
                  setState(() => _governorate = value),
            ),
            Expanded(
              child: AsyncView<List<Station>>(
                value: ref.watch(passengerFinalStationsProvider),
                onRetry: () => ref.invalidate(passengerFinalStationsProvider),
                builder: (allStations) {
                  final languageCode = context.langCode;
                  final normalized = normalizeArabic(_query.trim());
                  final seenStations = <String>{};
                  String displayName(Station station) =>
                      metroStationDisplayName(
                        context,
                        station.name.of(languageCode),
                        fallbackName: station.name.of('en'),
                      );
                  final stations =
                      allStations.where((station) {
                        if (station.modes.any(
                          (mode) =>
                              mode == TransitMode.tram ||
                              mode == TransitMode.ferry,
                        )) {
                          return false;
                        }
                        if (_governorate != _allLocationFilters &&
                            _governorateName(station) != _governorate) {
                          return false;
                        }
                        final name = displayName(station);
                        if (!isUsableStationName(name)) return false;
                        if (normalized.isNotEmpty &&
                            ![
                              name,
                              station.name.of('ar'),
                              station.name.of('en'),
                            ].any(
                              (searchName) =>
                                  normalizeArabic(searchName)
                                      .contains(normalized),
                            )) {
                          return false;
                        }
                        return seenStations.add(
                          stationNameGovernorateKey(
                            name,
                            station.governorateId,
                          ),
                        );
                      }).toList()..sort(
                        (first, second) => normalizeArabic(displayName(first))
                            .compareTo(normalizeArabic(displayName(second))),
                      );
                  if (stations.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: BorderedCard(
                          child: Text(
                            context.l10n.mapNoStations,
                            style: AppTextStyles.cardTitle(
                              color: context.colors.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    itemCount: stations.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final station = stations[index];
                      return BorderedCard(
                        margin: EdgeInsets.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        onTap: () => Navigator.of(context).pop(station),
                        child: Row(
                          children: [
                            ModeIcon(
                              mode:
                                  station.modes.firstOrNull ??
                                  TransitMode.train,
                              size: 32,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    displayName(station),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.bodyMedium,
                                  ),
                                  if (_stationLocationLabel(context, station)
                                      case final location?)
                                    Text(
                                      location,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.bodySmall?.copyWith(
                                        color: context.colors.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 20),
                          ],
                        ),
                      );
                    },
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

class _LocationFilters extends StatelessWidget {
  const _LocationFilters({
    required this.governorate,
    required this.onGovernorateChanged,
  });

  final String governorate;
  final ValueChanged<String> onGovernorateChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: _LocationDropdown(
      key: const ValueKey<String>('station_governorate_filter'),
      label: context.l10n.adminGovernorate,
      value: _passengerGovernorateNames.contains(governorate)
          ? governorate
          : _allLocationFilters,
      options: [_allLocationFilters, ..._passengerGovernorateNames],
      onChanged: onGovernorateChanged,
    ),
  );
}

class _LocationDropdown extends StatelessWidget {
  const _LocationDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 180,
    child: DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: options.contains(value) ? value : _allLocationFilters,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option,
            child: Text(_localizedFilterOption(context, option)),
          ),
      ],
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    ),
  );
}

String _localizedFilterOption(BuildContext context, String option) {
  if (option == _allLocationFilters) return context.l10n.adminAllOption;
  final l10n = context.l10n;
  return switch (option) {
    'القاهرة' => l10n.governorateCairo,
    'الجيزة' => l10n.governorateGiza,
    'القليوبية' => l10n.governorateQalyubia,
    'الإسكندرية' => l10n.governorateAlexandriaDemo,
    'البحيرة' => l10n.governorateBeheira,
    'مطروح' => l10n.governorateMatrouh,
    'الدقهلية' => l10n.governorateDakahlia,
    'الشرقية' => l10n.governorateSharqia,
    'الغربية' => l10n.governorateGharbia,
    'المنوفية' => l10n.governorateMonufia,
    'كفر الشيخ' => l10n.governorateKafrElSheikh,
    'دمياط' => l10n.governorateDamietta,
    'بورسعيد' => l10n.governoratePortSaid,
    'الإسماعيلية' => l10n.governorateIsmailia,
    'السويس' => l10n.governorateSuez,
    'شمال سيناء' => l10n.governorateNorthSinai,
    'جنوب سيناء' => l10n.governorateSouthSinai,
    'البحر الأحمر' => l10n.governorateRedSea,
    'الفيوم' => l10n.governorateFayoum,
    'بني سويف' => l10n.governorateBeniSuef,
    'المنيا' => l10n.governorateMinya,
    'أسيوط' => l10n.governorateAssiut,
    'سوهاج' => l10n.governorateSohag,
    'قنا' => l10n.governorateQena,
    'الأقصر' => l10n.governorateLuxor,
    'أسوان' => l10n.governorateAswan,
    'الوادي الجديد' => l10n.governorateNewValley,
    _ => option,
  };
}

String _governorateName(Station station) =>
    egyptGovernorates
        .where((governorate) => governorate.id == station.governorateId)
        .map((governorate) => governorate.name.of('ar'))
        .firstOrNull ??
    '';

String? _stationLocationLabel(BuildContext context, Station station) {
  final governorate = _governorateName(station);
  final region = station.region?.trim() ?? '';
  final location = [
    governorateTextDisplayName(
      context,
      governorate,
      governorateId: station.governorateId,
    ),
    region,
  ].where((value) => value.isNotEmpty).toList(growable: false);
  return location.isEmpty ? null : location.join(' - ');
}
