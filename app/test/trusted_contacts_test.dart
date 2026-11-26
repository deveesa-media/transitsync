import 'package:app/core/models/trusted_contact.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'requires consent and supports local contact CRUD and revocation',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      final service = container.read(preferencesServiceProvider);

      expect(service.trustedContactsConsent, isFalse);
      await expectLater(
        service.saveTrustedContact(
          const TrustedContact(name: 'Trusted person', phone: '+201234567890'),
        ),
        throwsStateError,
      );

      await service.setTrustedContactsConsent();
      await service.saveTrustedContact(
        const TrustedContact(
          name: 'Trusted person',
          phone: '+20 (123) 456-7890',
        ),
      );
      expect(service.trustedContacts.single.phone, '201234567890');
      await expectLater(
        service.saveTrustedContact(
          const TrustedContact(name: 'Duplicate', phone: '201234567890'),
        ),
        throwsArgumentError,
      );

      await service.saveTrustedContact(
        const TrustedContact(name: 'Updated name', phone: '+201111111111'),
        previousPhone: '201234567890',
      );
      expect(service.trustedContacts.single.name, 'Updated name');
      expect(service.trustedContacts.single.phone, '201111111111');

      await service.removeTrustedContact('201111111111');
      expect(service.trustedContacts, isEmpty);
      await service.saveTrustedContact(
        const TrustedContact(name: 'Trusted person', phone: '201234567890'),
      );
      await service.revokeTrustedContactsConsent();
      expect(service.trustedContactsConsent, isFalse);
      expect(service.trustedContacts, isEmpty);
    },
  );
}
