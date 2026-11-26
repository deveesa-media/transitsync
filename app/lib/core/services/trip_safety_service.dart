import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import 'nearest_station_service.dart';

enum TripSafetyEvent { arrived, delayed }

class TripSafetyTracker {
  TripSafetyTracker({
    required this.destination,
    required this.expectedArrival,
    int? arrivalRadiusMeters,
    int? lateGraceMinutes,
  }) : arrivalRadiusMeters =
           arrivalRadiusMeters ?? AppConfig.arrivalRadiusMeters,
       lateGraceMinutes = lateGraceMinutes ?? AppConfig.safetyLateGraceMinutes;

  final LatLng destination;
  final DateTime expectedArrival;
  final int arrivalRadiusMeters;
  final int lateGraceMinutes;

  bool _arrived = false;
  bool _delayReported = false;

  TripSafetyEvent? updatePosition(LatLng position) {
    if (_arrived) return null;
    final distanceMeters = NearestStationService.distanceMeters(
      position.latitude,
      position.longitude,
      destination.latitude,
      destination.longitude,
    );
    if (distanceMeters > arrivalRadiusMeters) return null;
    _arrived = true;
    return TripSafetyEvent.arrived;
  }

  TripSafetyEvent? checkDeadline(DateTime now) {
    if (_arrived || _delayReported) return null;
    final deadline = expectedArrival.add(Duration(minutes: lateGraceMinutes));
    if (!now.isAfter(deadline)) return null;
    _delayReported = true;
    return TripSafetyEvent.delayed;
  }
}

class WhatsAppMessageLauncher {
  const WhatsAppMessageLauncher();

  static Uri messageUri({required String message, String? phoneNumber}) {
    final digits = phoneNumber == null
        ? ''
        : phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    return Uri.https('wa.me', digits.isEmpty ? '/' : '/$digits', {
      'text': message,
    });
  }

  Future<bool> open({required String message, String? phoneNumber}) async {
    final whatsappAvailable = await canLaunchUrl(
      Uri(scheme: 'whatsapp', host: 'send'),
    );
    if (!whatsappAvailable) return false;
    return launchUrl(
      messageUri(message: message, phoneNumber: phoneNumber),
      mode: LaunchMode.externalApplication,
    );
  }
}
