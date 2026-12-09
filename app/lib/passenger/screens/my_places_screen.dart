import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../models/saved_place.dart';
import '../../services/saved_places_service.dart';
import '../../theme/app_theme.dart';

class MyPlacesScreen extends StatefulWidget {
  const MyPlacesScreen({super.key});

  @override
  State<MyPlacesScreen> createState() => _MyPlacesScreenState();
}

class _MyPlacesScreenState extends State<MyPlacesScreen> {
  final _service = SavedPlacesService();
  late Future<List<SavedPlace>> _placesFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _placesFuture = _service.getAll();
  }

  Future<void> _openEditor(SavedPlace place) async {
    await context.push('/my-places/add', extra: place);
    if (mounted) setState(_reload);
  }

  Future<void> _delete(SavedPlace place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.placeDeleteTitle),
          content: Text(
            l10n.placeDeleteConfirmation(_displayName(dialogContext, place)),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: AppColors.textOnDark,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.deleteItem),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await _service.delete(place.id);
    if (!mounted) return;
    setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final text = isDark
        ? AppColors.textOnScaffoldDark
        : AppColors.textOnScaffoldLight;
    final subtitle = isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard;
    final l10n = context.l10n;

    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.savedPlacesTitle)),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<SavedPlace>>(
          future: _placesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final places = snapshot.data ?? const <SavedPlace>[];
            final fixed = places
                .where((place) => place.type != PlaceType.custom)
                .toList();
            final custom = places
                .where((place) => place.type == PlaceType.custom)
                .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed:
                        custom.length >= SavedPlacesService.maxCustomPlaces
                        ? () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.savedPlacesLimit(
                                  SavedPlacesService.maxCustomPlaces,
                                ),
                              ),
                            ),
                          )
                        : () => _openEditor(
                            SavedPlace(
                              id: '',
                              name: '',
                              address: '',
                              lat: 0,
                              lng: 0,
                              type: PlaceType.custom,
                              createdAt: DateTime.now(),
                            ),
                          ),
                    child: Text('${l10n.addPlace} +'),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.placesFixedTitle,
                  style: AppTextStyles.sectionHeader(color: subtitle),
                ),
                const SizedBox(height: 12),
                for (final place in fixed)
                  _PlaceRow(place: place, onEdit: () => _openEditor(place)),
                const SizedBox(height: 16),
                Text(
                  l10n.savedPlacesTitle,
                  style: AppTextStyles.sectionHeader(color: subtitle),
                ),
                const SizedBox(height: 12),
                if (custom.isEmpty)
                  BorderedCard(
                    child: SizedBox(
                      height: 220,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 64,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.emptyCustomPlacesTitle,
                            style: AppTextStyles.listRowTitle(color: text),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.emptyCustomPlacesHint,
                            style: AppTextStyles.cardBody(color: subtitle),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => _openEditor(
                              SavedPlace(
                                id: '',
                                name: '',
                                address: '',
                                lat: 0,
                                lng: 0,
                                type: PlaceType.custom,
                                createdAt: DateTime.now(),
                              ),
                            ),
                            child: Text(l10n.addPlace),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final place in custom)
                    _PlaceRow(
                      place: place,
                      onEdit: () => _openEditor(place),
                      onDelete: () => _delete(place),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place, required this.onEdit, this.onDelete});

  final SavedPlace place;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard;
    final icon = place.type == PlaceType.home
        ? Icons.home
        : place.type == PlaceType.work
        ? Icons.work
        : Icons.place;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BorderedCard(
        onTap: onEdit,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayName(context, place),
                    style: AppTextStyles.listRowTitle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    !place.hasLocation || place.address.isEmpty
                        ? l10n.meetingPointLocationNotSet
                        : place.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.listRowSubtitle(color: subtitle),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              iconSize: 20,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            ),
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                iconSize: 20,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _displayName(BuildContext context, SavedPlace place) =>
    switch (place.type) {
      PlaceType.home => context.l10n.homePlace,
      PlaceType.work => context.l10n.workPlace,
      PlaceType.custom => place.name,
    };
