import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/local_transit_data.dart';
import '../../core/models/preferred_place.dart';
import '../../core/models/transit_data.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/services/saved_route_codec.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/data_source_badge.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../widgets/place_picker_sheet.dart';

class SavedItemsScreen extends ConsumerWidget {
  const SavedItemsScreen({super.key});

  Future<String?> _askName(BuildContext context, {String? initialValue}) async {
    final controller = TextEditingController(text: initialValue);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.placeName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: context.l10n.placeName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.l10n.savePlace),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return null;
    return name.trim();
  }

  Future<void> _addPlace(BuildContext context, WidgetRef ref) async {
    final selection = await showModalBottomSheet<PlaceSelection>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const PlacePickerSheet(),
    );
    if (selection == null || !context.mounted) return;
    final name = await _askName(context);
    if (name == null || !context.mounted) return;
    final places = ref.read(placesProvider);
    await ref
        .read(placesProvider.notifier)
        .upsert(
          SavedPlace(
            id: selection.station.id,
            name: name,
            place: PreferredPlace.fromStation(selection.station),
            position: places.length,
          ),
        );
  }

  Future<void> _importRoute(BuildContext context, WidgetRef ref) async {
    final existingRouteIds = ref
        .read(savedRoutesProvider)
        .map((route) => route.id)
        .toSet();
    final route = await showDialog<SavedRoute>(
      context: context,
      builder: (_) =>
          _ImportSavedRouteDialog(existingRouteIds: existingRouteIds),
    );
    if (route == null || !context.mounted) return;
    await ref.read(savedRoutesProvider.notifier).save(route);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.routeImported)));
    }
  }

  Future<void> _renamePlace(
    BuildContext context,
    WidgetRef ref,
    SavedPlace place,
  ) async {
    final name = await _askName(context, initialValue: place.name);
    if (name == null) return;
    await ref
        .read(placesProvider.notifier)
        .upsert(
          SavedPlace(
            id: place.id,
            name: name,
            place: place.place,
            position: place.position,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = context.langCode;
    final places = ref.watch(placesProvider);
    final routes = ref.watch(savedRoutesProvider);
    final recent = ref.watch(recentTripsProvider);
    final favorites = ref.watch(favoritesProvider);
    final datasetState = ref.watch(transitDatasetProvider);
    final dataset = switch (datasetState) {
      AsyncData(:final value) => value,
      _ => null,
    };

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.savedItemsTitle)),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.savedPlacesTitle,
                        style: context.text.titleLarge,
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: l10n.addPlace,
                      onPressed: () => _addPlace(context, ref),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
            if (places.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverToBoxAdapter(child: Text(l10n.emptySavedPlaces)),
              )
            else
              SliverReorderableList(
                itemCount: places.length,
                onReorderItem: (oldIndex, newIndex) => ref
                    .read(placesProvider.notifier)
                    .reorder(oldIndex, newIndex),
                itemBuilder: (context, index) {
                  final place = places[index];
                  final identity = 'saved-place-${place.id}';
                  final unavailable =
                      dataset != null &&
                      dataset.station(place.place.stationId) == null;
                  return StaggeredReveal(
                    key: ValueKey(identity),
                    identity: identity,
                    index: index,
                    child: ListTile(
                      key: ValueKey(place.id),
                      leading: ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_handle),
                      ),
                      title: Text(place.name),
                      subtitle: Wrap(
                        spacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            unavailable
                                ? l10n.savedItemUnavailable
                                : place.place.nameFor(language),
                          ),
                          DataSourceBadge(source: place.place.source.json),
                        ],
                      ),
                      onTap: () => _renamePlace(context, ref, place),
                      trailing: IconButton(
                        tooltip: l10n.deleteItem,
                        onPressed: () =>
                            ref.read(placesProvider.notifier).remove(place.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  );
                },
              ),
            _section(context, l10n.favoritesTitle),
            if (favorites.stationIds.isEmpty && favorites.lineIds.isEmpty)
              _empty(l10n.emptyFavorites)
            else ...[
              for (var index = 0; index < favorites.stationIds.length; index++)
                _sliver(
                  _staggered(
                    'favorite-station-${favorites.stationIds.elementAt(index)}',
                    index,
                    _favoriteStation(
                      context,
                      ref,
                      favorites.stationIds.elementAt(index),
                      dataset,
                    ),
                  ),
                  key: ValueKey(
                    'favorite-station-${favorites.stationIds.elementAt(index)}',
                  ),
                ),
              for (var index = 0; index < favorites.lineIds.length; index++)
                _sliver(
                  _staggered(
                    'favorite-line-${favorites.lineIds.elementAt(index)}',
                    index,
                    ListTile(
                      key: ValueKey(
                        'line-${favorites.lineIds.elementAt(index)}',
                      ),
                      leading: const Icon(Icons.route_outlined),
                      title: Text(
                        _favoriteLineName(
                          dataset,
                          favorites.lineIds.elementAt(index),
                          language,
                        ),
                      ),
                      subtitle:
                          dataset != null &&
                              _favoriteLine(
                                    dataset,
                                    favorites.lineIds.elementAt(index),
                                  ) ==
                                  null
                          ? Text(l10n.savedItemUnavailable)
                          : null,
                      trailing: IconButton(
                        tooltip: l10n.deleteItem,
                        onPressed: () => ref
                            .read(favoritesProvider.notifier)
                            .toggleLine(favorites.lineIds.elementAt(index)),
                        icon: const Icon(Icons.star),
                      ),
                    ),
                  ),
                  key: ValueKey(
                    'favorite-line-${favorites.lineIds.elementAt(index)}',
                  ),
                ),
            ],
            _savedRoutesHeading(context, ref),
            if (routes.isEmpty)
              _empty(l10n.emptySavedRoutes)
            else
              for (var index = 0; index < routes.length; index++)
                _sliver(
                  _staggered(
                    'saved-route-${routes[index].id}',
                    index,
                    _savedRouteTile(context, ref, routes[index]),
                  ),
                  key: ValueKey('saved-route-${routes[index].id}'),
                ),
            _section(context, l10n.recentTripsTitle),
            if (recent.isEmpty)
              _empty(l10n.emptyRecentTrips)
            else ...[
              for (var index = 0; index < recent.length; index++)
                _sliver(
                  _staggered(
                    'recent-${recent[index].fromId}-${recent[index].toId}',
                    index,
                    ListTile(
                      key: ValueKey(
                        'recent-${recent[index].fromId}-${recent[index].toId}',
                      ),
                      leading: const Icon(Icons.history),
                      title: Text(
                        '${recent[index].fromName} → ${recent[index].toName}',
                      ),
                      subtitle: Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          if (dataset != null &&
                              (dataset.station(recent[index].fromId) == null ||
                                  dataset.station(recent[index].toId) == null))
                            Text(l10n.savedItemUnavailable),
                          DataSourceBadge(
                            source:
                                dataset
                                    ?.station(recent[index].fromId)
                                    ?.source
                                    .json ??
                                'unknown',
                          ),
                          DataSourceBadge(
                            source:
                                dataset
                                    ?.station(recent[index].toId)
                                    ?.source
                                    .json ??
                                'unknown',
                          ),
                        ],
                      ),
                      onTap:
                          dataset != null &&
                              (dataset.station(recent[index].fromId) == null ||
                                  dataset.station(recent[index].toId) == null)
                          ? null
                          : () => context.push(
                              Uri(
                                path: '/results',
                                queryParameters: {
                                  'from': recent[index].fromId,
                                  'to': recent[index].toId,
                                },
                              ).toString(),
                            ),
                      trailing: IconButton(
                        tooltip: l10n.deleteItem,
                        onPressed: () => ref
                            .read(recentTripsProvider.notifier)
                            .remove(recent[index].fromId, recent[index].toId),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                  key: ValueKey(
                    'recent-${recent[index].fromId}-${recent[index].toId}',
                  ),
                ),
              SliverToBoxAdapter(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () =>
                        ref.read(recentTripsProvider.notifier).clear(),
                    child: Text(l10n.clearRecentTrips),
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Text(title, style: context.text.titleMedium),
    ),
  );

  Widget _staggered(String identity, int index, Widget child) =>
      StaggeredReveal(
        key: ValueKey(identity),
        identity: identity,
        index: index,
        child: child,
      );

  Widget _savedRouteTile(
    BuildContext context,
    WidgetRef ref,
    SavedRoute route,
  ) {
    final l10n = context.l10n;
    final dataset = switch (ref.watch(transitDatasetProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final unavailable =
        dataset != null &&
        (dataset.station(route.fromId) == null ||
            dataset.station(route.toId) == null);
    return ListTile(
      key: ValueKey('route-${route.id}'),
      leading: const Icon(Icons.bookmark_outline),
      title: Text('${route.fromName} → ${route.toName}'),
      subtitle: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${route.trip.totalMinutes} ${l10n.minUnit} · '
            '${formatClock(route.trip.departureMinuteOfDay)}',
          ),
          if (unavailable) Text(l10n.savedItemUnavailable),
          DataSourceBadge(source: route.source),
        ],
      ),
      onTap: () => context.push(
        '/trip/${Uri.encodeComponent(route.trip.id)}',
        extra: route,
      ),
      trailing: IconButton(
        tooltip: l10n.deleteItem,
        onPressed: () =>
            ref.read(savedRoutesProvider.notifier).remove(route.id),
        icon: const Icon(Icons.delete_outline),
      ),
    );
  }

  Widget _savedRoutesHeading(BuildContext context, WidgetRef ref) =>
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.savedRoutesTitle,
                  style: context.text.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => _importRoute(context, ref),
                icon: const Icon(Icons.download_outlined),
                label: Text(context.l10n.importRoute),
              ),
            ],
          ),
        ),
      );

  Widget _empty(String message) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    sliver: SliverToBoxAdapter(child: Text(message)),
  );

  Widget _sliver(Widget child, {Key? key}) =>
      SliverToBoxAdapter(key: key, child: child);

  Widget _favoriteStation(
    BuildContext context,
    WidgetRef ref,
    String id,
    TransitDataset? dataset,
  ) {
    final station = dataset?.station(id);
    return ListTile(
      key: ValueKey('station-$id'),
      leading: const Icon(Icons.train_outlined),
      title: station == null
          ? Text(id)
          : StationNameLabel(
              name: station.name(context.langCode),
              englishOnly: context.langCode == 'ar' && station.nameAr.isEmpty,
            ),
      subtitle: station == null
          ? dataset == null
                ? null
                : Text(context.l10n.savedItemUnavailable)
          : DataSourceBadge(source: station.source.json),
      trailing: IconButton(
        tooltip: context.l10n.deleteItem,
        onPressed: () => ref.read(favoritesProvider.notifier).toggleStation(id),
        icon: const Icon(Icons.star),
      ),
    );
  }

  TransitLine? _favoriteLine(TransitDataset? dataset, String id) {
    if (dataset == null) return null;
    return dataset.line(id) ??
        dataset.lines.where((line) => line.code == id).firstOrNull;
  }

  String _favoriteLineName(
    TransitDataset? dataset,
    String id,
    String language,
  ) => _favoriteLine(dataset, id)?.name(language) ?? id;
}

class _ImportSavedRouteDialog extends StatefulWidget {
  const _ImportSavedRouteDialog({required this.existingRouteIds});

  final Set<String> existingRouteIds;

  @override
  State<_ImportSavedRouteDialog> createState() =>
      _ImportSavedRouteDialogState();
}

class _ImportSavedRouteDialogState extends State<_ImportSavedRouteDialog> {
  final _controller = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pasteCode() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = clipboard?.text;
    if (text == null) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _errorMessage = null);
  }

  void _importCode() {
    try {
      final route = SavedRouteCodec().decode(_controller.text);
      if (widget.existingRouteIds.contains(route.id)) {
        setState(() => _errorMessage = context.l10n.routeAlreadySaved);
        return;
      }
      Navigator.of(context).pop(route);
    } on FormatException {
      setState(() => _errorMessage = context.l10n.invalidRouteCode);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.importRoute),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('saved-route-code-field'),
          controller: _controller,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          onChanged: (_) {
            if (_errorMessage != null) {
              setState(() => _errorMessage = null);
            }
          },
          decoration: InputDecoration(
            hintText: context.l10n.routeCodeHint,
            errorText: _errorMessage,
            border: const OutlineInputBorder(),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: _pasteCode,
            icon: const Icon(Icons.content_paste),
            label: Text(context.l10n.pasteRouteCode),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _importCode,
        child: Text(context.l10n.importRoute),
      ),
    ],
  );
}
