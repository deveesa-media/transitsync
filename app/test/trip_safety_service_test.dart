import 'package:app/core/config/app_config.dart';
import 'package:app/core/services/trip_safety_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  final expectedArrival = DateTime(2026, 11, 26, 12);

  test(
    'simulated positions trigger arrival only inside the configured radius',
    () {
      final tracker = TripSafetyTracker(
        destination: const LatLng(0, 0),
        expectedArrival: expectedArrival,
      );

      expect(tracker.updatePosition(const LatLng(0.001, 0)), isNull);
      expect(
        tracker.updatePosition(const LatLng(0.0001, 0)),
        TripSafetyEvent.arrived,
      );
      expect(tracker.updatePosition(const LatLng(0, 0)), isNull);
      expect(
        tracker.checkDeadline(
          expectedArrival.add(
            const Duration(minutes: AppConfig.safetyLateGraceMinutes + 1),
          ),
        ),
        isNull,
      );
    },
  );

  test('delay is reported once after expected arrival and grace period', () {
    final tracker = TripSafetyTracker(
      destination: const LatLng(0, 0),
      expectedArrival: expectedArrival,
    );

    expect(tracker.updatePosition(const LatLng(0.001, 0)), isNull);
    expect(
      tracker.checkDeadline(
        expectedArrival.add(
          const Duration(minutes: AppConfig.safetyLateGraceMinutes),
        ),
      ),
      isNull,
    );
    expect(
      tracker.checkDeadline(
        expectedArrival.add(
          const Duration(minutes: AppConfig.safetyLateGraceMinutes + 1),
        ),
      ),
      TripSafetyEvent.delayed,
    );
    expect(
      tracker.checkDeadline(
        expectedArrival.add(
          const Duration(minutes: AppConfig.safetyLateGraceMinutes + 2),
        ),
      ),
      isNull,
    );
  });

  test('WhatsApp links encode message text and support missing recipients', () {
    final withRecipient = WhatsAppMessageLauncher.messageUri(
      message: 'وصلت بالسلامة ✅',
      phoneNumber: '+20 (123) 456-7890',
    );
    expect(withRecipient.host, 'wa.me');
    expect(withRecipient.path, '/201234567890');
    expect(withRecipient.queryParameters['text'], 'وصلت بالسلامة ✅');

    final withoutRecipient = WhatsAppMessageLauncher.messageUri(
      message: 'Still on the way',
    );
    expect(withoutRecipient.path, '/');
    expect(withoutRecipient.queryParameters['text'], 'Still on the way');
  });
}
