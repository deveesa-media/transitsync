import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../models/saved_place.dart';
import '../../services/saved_places_service.dart';
import '../../theme/app_theme.dart';

class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key, this.place});

  final SavedPlace? place;

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _service = SavedPlacesService();
  final _nameController = TextEditingController();
  late SavedPlace _place;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _place =
        widget.place ??
        SavedPlace(
          id: '',
          name: '',
          address: '',
          lat: 0,
          lng: 0,
          type: PlaceType.custom,
          createdAt: DateTime.now(),
        );
    _nameController.text = _place.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final result = await context.push<Map<String, dynamic>>(
      '/map-picker',
      extra: _place.hasLocation ? {'lat': _place.lat, 'lng': _place.lng} : null,
    );
    if (result == null || !mounted) return;
    setState(() {
      _place.lat = (result['lat'] as num).toDouble();
      _place.lng = (result['lng'] as num).toDouble();
      _place.address = result['address'] as String;
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (_place.type == PlaceType.custom && name.isEmpty) {
      setState(() => _nameError = l10n.placeNameRequired);
      return;
    }
    if (_place.type == PlaceType.custom &&
        (name.length < 2 || name.length > 20)) {
      setState(() => _nameError = l10n.placeNameLength(2, 20));
      return;
    }
    if (!_place.hasLocation) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.placeSelectOnMap)));
      return;
    }
    if (_place.lat < 22.0 ||
        _place.lat > 31.7 ||
        _place.lng < 24.5 ||
        _place.lng > 36.9) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.placeOutsideEgypt)));
      return;
    }

    _place.name = name;
    try {
      if (_place.id.isEmpty) {
        _place.id = 'place_${DateTime.now().microsecondsSinceEpoch}';
        await _service.add(_place);
      } else {
        await _service.update(_place);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.placeSaved(_place.name))));
      context.pop();
    } on SavedPlaceException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        SavedPlaceError.maximumReached => l10n.savedPlacesLimit(
          SavedPlacesService.maxCustomPlaces,
        ),
        SavedPlaceError.notFound => l10n.placeNotFound,
        SavedPlaceError.nameRequired => l10n.placeNameRequired,
        SavedPlaceError.nameLength => l10n.placeNameLength(2, 20),
        SavedPlaceError.selectOnMap => l10n.placeSelectOnMap,
        SavedPlaceError.outsideEgypt => l10n.placeOutsideEgypt,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard;
    final titleColor = isDark ? Colors.white : subtitle;
    final isEdit = widget.place != null;
    final l10n = context.l10n;

    return Scaffold(
      appBar: TransitAppBar(
        title: Text(isEdit ? l10n.editPlace : l10n.addPlace),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            if (_place.type == PlaceType.custom) ...[
              Text(
                l10n.placeName,
                style: AppTextStyles.sectionHeader(color: titleColor),
              ),
              const SizedBox(height: 8),
              AppFieldShadow(
                child: TextField(
                  controller: _nameController,
                  style: appTextFieldStyle(context),
                  maxLength: 20,
                  buildCounter: (
                    context, {
                    required currentLength,
                    required isFocused,
                    required maxLength,
                  }) => null,
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                  decoration: InputDecoration(
                    hintText: l10n.placeNameExample,
                    errorText: _nameError,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              l10n.placeOnMap,
              style: AppTextStyles.sectionHeader(color: titleColor),
            ),
            const SizedBox(height: 8),
            BorderedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _place.hasLocation ? _place.address : l10n.placeChooseOnMap,
                    style: AppTextStyles.cardTitle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (_place.hasLocation) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${_place.lat.toStringAsFixed(5)}, ${_place.lng.toStringAsFixed(5)}',
                      style: AppTextStyles.caption(color: subtitle),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _pickLocation,
                    child: Text(l10n.manualLocationTitle),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _save,
                child: Text(l10n.savePlace),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
