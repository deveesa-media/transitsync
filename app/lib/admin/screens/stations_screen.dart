import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/arabic_normalize.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../admin_strings.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_page.dart';

const _adminRegions = [
  'إقليم القاهرة الكبرى',
  'إقليم الإسكندرية',
  'إقليم الدلتا',
  'إقليم القناة وسيناء',
  'إقليم شمال الصعيد',
  'إقليم جنوب الصعيد والبحر الأحمر',
  'إقليم مطروح',
];

const _adminGovernorates = [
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

class StationsScreen extends ConsumerStatefulWidget {
  const StationsScreen({super.key, this.initialSearch = ''});

  final String initialSearch;

  @override
  ConsumerState<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends ConsumerState<StationsScreen> {
  late final TextEditingController _searchController;
  String _searchQuery = '';
  String? _selectedLineId;
  String? _selectedMode;
  String? _selectedCity;
  int _currentPage = 0;

  static const _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearch);
    _searchQuery = widget.initialSearch;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editStation(
    BuildContext context,
    WidgetRef ref, [
    AdminStationRecord? station,
  ]) async {
    final values = await showDialog<_StationFormValue>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) => _StationEditorDialog(station: station),
    );
    if (values == null || !context.mounted) return;
    try {
      await ref
          .read(firestoreAdminServiceProvider)
          .saveStation(values.toRecord(station), existingId: station?.id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _deleteStation(
    BuildContext context,
    WidgetRef ref,
    AdminStationRecord station,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.adminDeleteStationTitle),
        content: Text(station.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.trustedContactsDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(firestoreAdminServiceProvider).deleteStation(station.id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final stations = ref.watch(firestoreAdminStationsProvider);
    final lines = ref.watch(firestoreAdminLinesProvider);
    final lineRecords = lines.asData?.value ?? const <AdminLineRecord>[];
    final lineById = {for (final line in lineRecords) line.id: line};
    final cities =
        (stations.asData?.value ?? const <AdminStationRecord>[])
            .map(_stationCity)
            .where((city) => city.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminStationsLabel,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final filterWidth = constraints.maxWidth < 760
                ? constraints.maxWidth
                : 190.0;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: constraints.maxWidth < 760
                          ? constraints.maxWidth
                          : 260,
                      child: SizedBox(
                        height: 56,
                        child: TextField(
                          key: const ValueKey<String>('admin_station_search'),
                          controller: _searchController,
                          onChanged: (value) => setState(() {
                            _searchQuery = value;
                            _currentPage = 0;
                          }),
                          decoration: _stationFilterDecoration(
                            context,
                            hintText: l10n.adminStationSearchHint,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    key: const ValueKey<String>(
                                      'admin_station_search_clear',
                                    ),
                                    tooltip: l10n.cancel,
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {
                                        _searchQuery = '';
                                        _currentPage = 0;
                                      });
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: filterWidth,
                      child: SizedBox(
                        height: 56,
                        child: DropdownButtonFormField<String?>(
                          key: const ValueKey<String>(
                            'admin_station_mode_filter',
                          ),
                          initialValue: _selectedMode,
                          isExpanded: true,
                          decoration: _stationFilterDecoration(
                            context,
                            labelText: l10n.adminTransportMode,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                l10n.adminAllOption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            for (final mode in _stationModeOptions(context))
                              DropdownMenuItem<String?>(
                                value: mode.$1,
                                child: Text(
                                  mode.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) => setState(() {
                            _selectedMode = value;
                            _currentPage = 0;
                          }),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: filterWidth,
                      child: SizedBox(
                        height: 56,
                        child: DropdownButtonFormField<String?>(
                          key: const ValueKey<String>(
                            'admin_station_city_filter',
                          ),
                          initialValue: cities.contains(_selectedCity)
                              ? _selectedCity
                              : null,
                          isExpanded: true,
                          decoration: _stationFilterDecoration(
                            context,
                            labelText: l10n.adminCity,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                l10n.adminAllOption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            for (final city in cities)
                              DropdownMenuItem<String?>(
                                value: city,
                                child: Text(
                                  AdminStrings.of(context).cityName(city),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) => setState(() {
                            _selectedCity = value;
                            _currentPage = 0;
                          }),
                        ),
                      ),
                    ),
                    if (lineRecords.isNotEmpty)
                      SizedBox(
                        width: filterWidth,
                        child: SizedBox(
                          height: 56,
                          child: DropdownButtonFormField<String?>(
                            key: const ValueKey<String>(
                              'admin_station_line_filter',
                            ),
                            initialValue:
                                lineRecords.any(
                                  (line) => line.id == _selectedLineId,
                                )
                                ? _selectedLineId
                                : null,
                            isExpanded: true,
                            decoration: _stationFilterDecoration(
                              context,
                              labelText: l10n.adminLineLabel,
                            ),
                            items: [
                              DropdownMenuItem<String?>(
                                value: null,
                                child: Text(
                                  l10n.adminAllOption,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              for (final line in lineRecords)
                                DropdownMenuItem<String?>(
                                  value: line.id,
                                  child: Text(
                                    line.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (lineId) => setState(() {
                              _selectedLineId = lineId;
                              _currentPage = 0;
                            }),
                          ),
                        ),
                      ),
                  ],
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.tonalIcon(
                      key: const ValueKey<String>(
                        'admin_pending_coordinates_open',
                      ),
                      onPressed: () =>
                          context.go('/stations/pending-coordinates'),
                      icon: const Icon(Icons.location_searching_outlined),
                      label: Text(l10n.adminMissingCoordsTitle),
                    ),
                    FilledButton.tonalIcon(
                      key: const ValueKey<String>(
                        'admin_duplicate_stations_open',
                      ),
                      onPressed: () => context.go('/stations/duplicates'),
                      icon: const Icon(Icons.compare_arrows_outlined),
                      label: Text(l10n.adminOpenDuplicates),
                    ),
                    FilledButton.icon(
                      key: const ValueKey<String>('admin_add_station'),
                      onPressed: () => context.push('/stations/add'),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.adminAddRealStation),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        stations.when(
          data: (items) {
            final query = _normalizeStationSearch(_searchQuery);
            final filtered = items
                .where((station) {
                  if (_selectedLineId != null &&
                      station.lineId != _selectedLineId &&
                      !(station.lineIds?.contains(_selectedLineId) ?? false)) {
                    return false;
                  }
                  if (_selectedMode != null &&
                      _stationModeCode(station, lineById) != _selectedMode) {
                    return false;
                  }
                  if (_selectedCity != null &&
                      _stationCity(station) != _selectedCity) {
                    return false;
                  }
                  if (query.isEmpty) return true;
                  return _normalizeStationSearch(station.name)
                          .contains(query) ||
                      _normalizeStationSearch(station.englishName ?? '')
                          .contains(query);
                })
                .toList(growable: false);
            final pageCount = (filtered.length / _pageSize).ceil();
            final page = pageCount == 0
                ? 0
                : _currentPage.clamp(0, pageCount - 1).toInt();
            final start = page * _pageSize;
            final pageItems = filtered.skip(start).take(_pageSize).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.adminStationCount(filtered.length)),
                const SizedBox(height: AppSpacing.sm),
                if (filtered.isEmpty)
                  BorderedCard(
                    margin: EdgeInsets.zero,
                    child: Text(
                      items.isEmpty
                          ? l10n.adminNoStations
                          : l10n.adminNoMatchingStations,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  BorderedCard(
                    margin: EdgeInsets.zero,
                    padding: EdgeInsets.zero,
                    child: AdminDataTable(
                      height: 560,
                      minWidth: 1100,
                      columns: [
                        DataColumn(
                          columnWidth: const FixedColumnWidth(200),
                          label: _stationHeaderLabel(
                            l10n.adminRealStationName,
                            140,
                          ),
                        ),
                        DataColumn(
                          columnWidth: const FixedColumnWidth(130),
                          label: _stationHeaderLabel(l10n.adminCity, 70),
                        ),
                        DataColumn(
                          columnWidth: const FixedColumnWidth(140),
                          label: _stationHeaderLabel(
                            l10n.adminTransportMode,
                            80,
                          ),
                        ),
                        DataColumn(
                          columnWidth: const FixedColumnWidth(180),
                          label: _stationHeaderLabel(
                            l10n.adminStationCoordinates,
                            120,
                          ),
                        ),
                        DataColumn(
                          columnWidth: const FixedColumnWidth(100),
                          label: _stationHeaderLabel(l10n.adminStatus, 40),
                        ),
                        DataColumn(
                          columnWidth: const FixedColumnWidth(156),
                          label: _stationHeaderLabel(l10n.adminActions, 96),
                        ),
                      ],
                      rows: [
                        for (final station in pageItems)
                          DataRow(
                            key: ValueKey<String>(
                              'admin_station_row_${station.id}',
                            ),
                            cells: [
                              DataCell(
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 180,
                                  ),
                                  child: Text(
                                    station.name,
                                    key: ValueKey<String>(
                                      'admin_station_${station.id}',
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.start,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  AdminStrings.of(context)
                                      .cityName(_stationCity(station)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              DataCell(
                                Text(
                                  _stationModeLabel(
                                    context,
                                    _stationModeCode(station, lineById),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.start,
                                ),
                              ),
                              DataCell(
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    station.lat == null || station.lng == null
                                        ? l10n.adminCoordinatesUnverifiedEstimate
                                        : '${station.lat}, ${station.lng}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.start,
                                  ),
                                ),
                              ),
                              DataCell(
                                _StationStatus(isActive: station.isActive),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      key: ValueKey<String>(
                                        'admin_station_edit_${station.id}',
                                      ),
                                      tooltip: l10n.adminEditStation,
                                      onPressed: () =>
                                          _editStation(context, ref, station),
                                      constraints:
                                          const BoxConstraints.tightFor(
                                            width: 40,
                                            height: 40,
                                          ),
                                      visualDensity: VisualDensity.compact,
                                      iconSize: 20,
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(40, 40),
                                        maximumSize: const Size(40, 40),
                                        padding: EdgeInsets.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                    IconButton(
                                      key: ValueKey<String>(
                                        'admin_station_delete_${station.id}',
                                      ),
                                      tooltip: l10n.adminDeleteStationTitle,
                                      onPressed: () =>
                                          _deleteStation(context, ref, station),
                                      constraints:
                                          const BoxConstraints.tightFor(
                                            width: 40,
                                            height: 40,
                                          ),
                                      visualDensity: VisualDensity.compact,
                                      iconSize: 20,
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(40, 40),
                                        maximumSize: const Size(40, 40),
                                        padding: EdgeInsets.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                if (pageCount > 1)
                  _StationPagination(
                    currentPage: page,
                    pageCount: pageCount,
                    onPageChanged: (newPage) =>
                        setState(() => _currentPage = newPage),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Loading admin stations failed: $error\n$stackTrace');
            return Text(
              l10n.adminCouldNotLoadStations,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            );
          },
        ),
      ],
    );
  }
}

String _normalizeStationSearch(String value) =>
    normalizeArabic(value)
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]'), '')
        .replaceAll(RegExp(r'\s+'), '');

InputDecoration _stationFilterDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    floatingLabelBehavior: labelText == null
        ? FloatingLabelBehavior.never
        : FloatingLabelBehavior.always,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
  );
}

Widget _stationHeaderLabel(String text, double width) => SizedBox(
  width: width,
  child: Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textAlign: TextAlign.start,
  ),
);

String _stationCity(AdminStationRecord station) =>
    station.city?.trim().isNotEmpty == true
    ? station.city!.trim()
    : station.governorate?.trim() ?? '';

String _stationModeCode(
  AdminStationRecord station,
  Map<String, AdminLineRecord> lineById,
) {
  final rawMode =
      station.transportType ??
      station.transportTypes?.firstOrNull ??
      lineById[station.lineId]?.mode ??
      '';
  return _normalizeStationMode(rawMode);
}

String _normalizeStationMode(String rawMode) =>
    switch (rawMode.toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_')) {
      'rail' || 'train' || 'railway' => 'train',
      'metro' || 'subway' => 'metro',
      'brt' => 'brt',
      'monorail' => 'monorail',
      'lrt' || 'electric_train' || 'light_rail' => 'lrt',
      _ => rawMode.toLowerCase(),
    };

List<(String, String)> _stationModeOptions(BuildContext context) => [
  ('train', context.l10n.modeTrain),
  ('metro', context.l10n.modeMetro),
  ('brt', context.l10n.modeBrt),
  ('monorail', context.l10n.modeMonorail),
  ('lrt', context.l10n.modeElectricTrain),
];

String _stationModeLabel(BuildContext context, String mode) {
  for (final option in _stationModeOptions(context)) {
    if (option.$1 == mode) return option.$2;
  }
  return mode.isEmpty ? context.l10n.adminCoordinatesUnverifiedEstimate : mode;
}

class _StationStatus extends StatelessWidget {
  const _StationStatus({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = isActive ? colors.primary : colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive
            ? context.l10n.adminStatusActive
            : context.l10n.adminStatusInactive,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StationPagination extends StatelessWidget {
  const _StationPagination({
    required this.currentPage,
    required this.pageCount,
    required this.onPageChanged,
  });

  final int currentPage;
  final int pageCount;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          key: const ValueKey<String>('admin_station_previous_page'),
          tooltip: context.l10n.adminPreviousPage,
          onPressed: currentPage == 0
              ? null
              : () => onPageChanged(currentPage - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          context.l10n.adminPageOfPages(
            context.localizeDigits('${currentPage + 1}'),
            context.localizeDigits('$pageCount'),
          ),
        ),
        IconButton(
          key: const ValueKey<String>('admin_station_next_page'),
          tooltip: context.l10n.adminNextPage,
          onPressed: currentPage >= pageCount - 1
              ? null
              : () => onPageChanged(currentPage + 1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}

class _StationFormValue {
  const _StationFormValue({
    required this.name,
    required this.lineId,
    required this.transportType,
    required this.lat,
    required this.lng,
    required this.order,
    required this.isActive,
    required this.region,
    required this.governorate,
    required this.city,
  });

  final String name;
  final String lineId;
  final String transportType;
  final double? lat;
  final double? lng;
  final int order;
  final bool isActive;
  final String? region;
  final String? governorate;
  final String? city;

  AdminStationRecord toRecord(AdminStationRecord? existing) {
    final lineIds = <String>{
      ...?existing?.lineIds,
      if (existing != null) existing.lineId,
      lineId,
    }.toList();
    return AdminStationRecord(
      id: existing?.id ?? '',
      name: name,
      englishName: existing?.englishName,
      lineId: lineId,
      lineIds: lineIds,
      transportType: transportType,
      transportTypes: <String>{
        ...?existing?.transportTypes,
        transportType,
      }.toList(),
      lat: lat,
      lng: lng,
      order: order,
      isActive: isActive,
      region: region,
      governorate: governorate,
      city: city,
      coordPending: lat == null || lng == null,
    );
  }
}

class _StationEditorDialog extends ConsumerStatefulWidget {
  const _StationEditorDialog({required this.station});

  final AdminStationRecord? station;

  @override
  ConsumerState<_StationEditorDialog> createState() =>
      _StationEditorDialogState();
}

class _StationEditorDialogState extends ConsumerState<_StationEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _orderController;
  late final TextEditingController _cityController;
  String? _selectedLineId;
  String? _selectedMode;
  String? _selectedRegion;
  String? _selectedGovernorate;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final station = widget.station;
    _nameController = TextEditingController(text: station?.name ?? '');
    _selectedLineId = station?.lineId;
    _selectedMode =
        station?.transportType ?? station?.transportTypes?.firstOrNull;
    _latController = TextEditingController(
      text: station?.lat?.toString() ?? '',
    );
    _lngController = TextEditingController(
      text: station?.lng?.toString() ?? '',
    );
    _orderController = TextEditingController(
      text: station?.order.toString() ?? '',
    );
    _cityController = TextEditingController(text: station?.city ?? '');
    _selectedRegion = station?.region;
    _selectedGovernorate = station?.governorate;
    _isActive = station?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _orderController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final lines =
        ref.read(firestoreAdminLinesProvider).asData?.value ??
        const <AdminLineRecord>[];
    final selectedLineMode = lines
        .where((line) => line.id == _selectedLineId)
        .firstOrNull
        ?.mode;
    final mode = _selectedMode ?? _normalizeStationMode(selectedLineMode ?? '');
    if (!_stationModeOptions(context).any((option) => option.$1 == mode)) {
      return;
    }
    Navigator.pop(
      context,
      _StationFormValue(
        name: _nameController.text.trim(),
        lineId: _selectedLineId ?? '',
        transportType: mode,
        lat: double.parse(_latController.text.trim()),
        lng: double.parse(_lngController.text.trim()),
        order: int.parse(_orderController.text.trim()),
        isActive: _isActive,
        region: _selectedRegion,
        governorate: _selectedGovernorate,
        city: _cityController.text.trim().isEmpty
            ? _selectedGovernorate ?? ''
            : _cityController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.station != null;
    final lines = ref.watch(firestoreAdminLinesProvider);
    final lineRecords = lines.asData?.value ?? const <AdminLineRecord>[];
    final hasSelectedLine = lineRecords.any(
      (line) => line.id == _selectedLineId,
    );
    final selectedLineMode = lineRecords
        .where((line) => line.id == _selectedLineId)
        .firstOrNull
        ?.mode;
    final normalizedMode =
        _selectedMode ?? _normalizeStationMode(selectedLineMode ?? '');
    final modeOptions = _stationModeOptions(context);
    final selectedMode =
        modeOptions.any((option) => option.$1 == normalizedMode)
        ? normalizedMode
        : null;
    return AlertDialog(
      title: Text(isEditing ? l10n.adminEditStation : l10n.adminAddRealStation),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width >= 700 ? 600 : 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.adminRealStationName,
                  ),
                  validator: _required,
                ),
                lines.when(
                  data: _lineDropdown,
                  loading: () => const LinearProgressIndicator(),
                  error: (error, stackTrace) {
                    debugPrint(
                      'Loading admin lines failed: $error\n$stackTrace',
                    );
                    return Text(
                      l10n.adminOperationFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    );
                  },
                ),
                DropdownButtonFormField<String>(
                  key: const ValueKey<String>('admin_station_mode'),
                  initialValue: selectedMode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.adminTransportMode,
                  ),
                  items: [
                    for (final option in modeOptions)
                      DropdownMenuItem(
                        value: option.$1,
                        child: Text(option.$2),
                      ),
                  ],
                  validator: (value) =>
                      value == null ? l10n.adminRequiredField : null,
                  onChanged: (value) => setState(() => _selectedMode = value),
                ),
                DropdownButtonFormField<String>(
                  key: const ValueKey<String>('admin_station_region'),
                  isExpanded: true,
                  initialValue: _adminRegions.contains(_selectedRegion)
                      ? _selectedRegion
                      : null,
                  decoration: InputDecoration(labelText: l10n.adminRegion),
                  items: [
                    for (final region in _adminRegions)
                      DropdownMenuItem(
                        value: region,
                        child: Text(
                          AdminStrings.of(context).regionName(region),
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _selectedRegion = value),
                ),
                DropdownButtonFormField<String>(
                  key: const ValueKey<String>('admin_station_governorate'),
                  isExpanded: true,
                  initialValue:
                      _adminGovernorates.contains(_selectedGovernorate)
                      ? _selectedGovernorate
                      : null,
                  decoration: InputDecoration(labelText: l10n.adminGovernorate),
                  items: [
                    for (final governorate in _adminGovernorates)
                      DropdownMenuItem(
                        value: governorate,
                        child: Text(
                          AdminStrings.of(context).governorateName(governorate),
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedGovernorate = value),
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_station_city'),
                  controller: _cityController,
                  decoration: InputDecoration(labelText: l10n.adminCity),
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_station_latitude'),
                  controller: _latController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.adminLatitude),
                  validator: (value) => _requiredExactCoordinate(
                    value,
                    minimum: -90,
                    maximum: 90,
                  ),
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_station_longitude'),
                  controller: _lngController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.adminLongitude),
                  validator: (value) => _requiredExactCoordinate(
                    value,
                    minimum: -180,
                    maximum: 180,
                  ),
                ),
                TextFormField(
                  controller: _orderController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.adminOrder),
                  validator: (value) => _number(value, int.parse),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.adminLineActive),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('admin_station_save'),
          onPressed: hasSelectedLine ? _save : null,
          child: Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.l10n.adminRequiredField
      : null;

  Widget _lineDropdown(List<AdminLineRecord> lines) {
    final selectedLineId = lines.any((line) => line.id == _selectedLineId)
        ? _selectedLineId
        : null;
    return DropdownButtonFormField<String>(
      key: const ValueKey<String>('admin_station_line'),
      initialValue: selectedLineId,
      decoration: InputDecoration(labelText: context.l10n.adminLineLabel),
      items: [
        for (final line in lines)
          DropdownMenuItem<String>(value: line.id, child: Text(line.name)),
      ],
      onChanged: (lineId) => setState(() => _selectedLineId = lineId),
      validator: (value) =>
          value == null ? context.l10n.adminRequiredField : null,
    );
  }

  String? _number<T>(String? value, T Function(String) parse) {
    if (value == null || value.trim().isEmpty) {
      return context.l10n.adminRequiredField;
    }

    try {
      parse(value.trim());
      return null;
    } on FormatException {
      return context.l10n.adminRequiredField;
    }
  }

  String? _requiredExactCoordinate(
    String? value, {
    required double minimum,
    required double maximum,
  }) {
    final message = context.l10n.adminExactCoordinatesRequired;
    if (value == null || value.trim().isEmpty) return message;
    final coordinate = double.tryParse(value.trim());
    if (coordinate == null ||
        !coordinate.isFinite ||
        coordinate < minimum ||
        coordinate > maximum) {
      return message;
    }
    return null;
  }
}

void _showError(BuildContext context, Object error) {
  debugPrint('Firestore station operation failed: $error');
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.l10n.adminOperationFailed)));
}
