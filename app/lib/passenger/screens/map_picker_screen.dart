import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_button.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class MapPickerScreen extends ConsumerStatefulWidget {
  const MapPickerScreen({super.key, this.initialLat, this.initialLng});

  final double? initialLat;
  final double? initialLng;

  @override
  ConsumerState<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends ConsumerState<MapPickerScreen> {
  final _searchController = TextEditingController();
  LatLng _center = const LatLng(28.65, 30.84);
  String _address = '';
  bool _reverseLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLat != null &&
        widget.initialLng != null &&
        widget.initialLat != 0 &&
        widget.initialLng != 0) {
      _center = LatLng(widget.initialLat!, widget.initialLng!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return;

    try {
      final stations = await ref.read(localNearbyStationsProvider.future);
      final matches = stations
          .where(
            (station) =>
                station.latitude >= 22 &&
                station.latitude <= 31.5 &&
                station.longitude >= 24 &&
                station.longitude <= 36 &&
                (station.name.values.values.any(
                      (name) => name.toLowerCase().contains(query),
                    ) ||
                    station.governorateId.toLowerCase().contains(query)),
          )
          .toList(growable: false);
      if (matches.isNotEmpty) {
        final station = matches.first;
        final point = LatLng(station.latitude, station.longitude);
        final arabicName = station.name.values['ar'];
        final englishName = station.name.values['en'];
        setState(() {
          _center = point;
          _address = arabicName != null && englishName != null
              ? '$arabicName / $englishName'
              : station.name.of(context.langCode);
        });
        await AppMapControllerStore.instance.moveTo(
          latitude: point.latitude,
          longitude: point.longitude,
          zoom: 15,
        );
        return;
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Searching bundled map stations failed: $error\n$stackTrace');
    }

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'json',
      'limit': '1',
      'accept-language': 'ar',
      'countrycodes': 'eg',
      'q': _searchController.text.trim(),
    });
    try {
      final response = await http.get(
        uri,
        headers: const {'User-Agent': 'TransitSync/1.0'},
      );
      if (response.statusCode != 200) {
        throw HttpException('Map search returned HTTP ${response.statusCode}.');
      }
      final items = jsonDecode(response.body) as List<dynamic>;
      if (items.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.placeNotFound)));
        }
        return;
      }
      final item = items.first as Map<String, dynamic>;
      final latitude = double.tryParse(item['lat'] as String? ?? '');
      final longitude = double.tryParse(item['lon'] as String? ?? '');
      if (latitude == null || longitude == null) {
        throw const FormatException('Map search returned invalid coordinates.');
      }
      final point = LatLng(latitude, longitude);
      setState(() {
        _center = point;
        _address = item['display_name'] as String? ?? '';
      });
      await AppMapControllerStore.instance.moveTo(
        latitude: point.latitude,
        longitude: point.longitude,
        zoom: 15,
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('Searching map addresses failed: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.mapPickerSearchFailure)),
        );
      }
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    setState(() {
      _center = point;
      _reverseLoading = true;
    });
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'json',
        'accept-language': 'ar',
        'lat': '${point.latitude}',
        'lon': '${point.longitude}',
      });
      final response = await http.get(
        uri,
        headers: const {'User-Agent': 'TransitSync/1.0'},
      );
      if (response.statusCode != 200) {
        throw HttpException(
          'Reverse geocoding returned HTTP ${response.statusCode}.',
        );
      }
      final item = jsonDecode(response.body) as Map<String, dynamic>;
      final display = item['display_name'] as String?;
      _address = display ?? '';
    } on Exception catch (error, stackTrace) {
      debugPrint('Reverse geocoding map point failed: $error\n$stackTrace');
      _address = '';
    } finally {
      if (mounted) setState(() => _reverseLoading = false);
    }
  }

  Future<void> _currentLocation() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.locationDenied)));
      }
      return;
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    await AppMapControllerStore.instance.moveTo(
      latitude: position.latitude,
      longitude: position.longitude,
      zoom: 16,
    );
  }

  void _onMapTap(double latitude, double longitude) {
    _reverseGeocode(LatLng(latitude, longitude));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.manualLocationTitle)),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            AppMap(
              initialLatitude: _center.latitude,
              initialLongitude: _center.longitude,
              initialZoom: 13,
              onTap: _onMapTap,
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: Card(
                child: Row(
                  children: [
                    Expanded(
                      child: AppFieldShadow(
                        child: TextField(
                          controller: _searchController,
                          style: appTextFieldStyle(context),
                          decoration: InputDecoration(
                            hintText: l10n.mapPickerSearchHint,
                            filled: true,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                          onSubmitted: (_) => _search(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppButton.secondary(
                      onPressed: _search,
                      width: 48,
                      height: 48,
                      child: const Icon(Icons.search),
                    ),
                  ],
                ),
              ),
            ),
            const IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                  size: 48,
                  shadows: [
                    Shadow(color: AppColors.buttonShadow, blurRadius: 8),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 170,
              child: AppButton.dark(
                onPressed: _currentLocation,
                width: 52,
                height: 52,
                borderRadius: const BorderRadius.all(Radius.circular(26)),
                child: const Icon(Icons.my_location),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _reverseLoading
                            ? l10n.mapPickerResolvingAddress
                            : _address.isEmpty
                            ? l10n.meetingPointLocationNotSet
                            : _address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_center.latitude.toStringAsFixed(5)}, ${_center.longitude.toStringAsFixed(5)}',
                        style: AppTextStyles.caption(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppButton.primary(
                        onPressed: () => Navigator.of(context).pop({
                          'lat': _center.latitude,
                          'lng': _center.longitude,
                          'address': _address,
                        }),
                        child: Text(l10n.mapPickerConfirm),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
