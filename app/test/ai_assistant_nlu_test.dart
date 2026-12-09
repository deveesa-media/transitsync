import 'package:app/services/transit_assistant_nlu.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('understands short Minya routes and common spelling variants', () {
    expect(TransitAssistantNlu.parseRoute('من مغاغه لمطاي'), ('مغاغة', 'مطاي'));
    expect(TransitAssistantNlu.parseRoute('المنيا - سمالوط'), (
      'المنيا',
      'سمالوط',
    ));
    expect(TransitAssistantNlu.parseRoute('من المنيا لسماوط'), (
      'المنيا',
      'سمالوط',
    ));
    expect(TransitAssistantNlu.parseRoute('ازاي اروح مطاى من منيا'), (
      'المنيا',
      'مطاي',
    ));
    expect(
      TransitAssistantNlu.parseRoute('عايز اروح من المنيا لأسيوط بسرعة ورخيص'),
      ('المنيا', 'أسيوط'),
    );
  });

  test('parses offline speed and price preferences in Arabic and English', () {
    expect(
      TransitAssistantNlu.preferenceFor(
        'عايز اروح من المنيا لأسيوط بسرعة ورخيص',
      ),
      TransitAssistantPreference.fastAndCheap,
    );
    expect(
      TransitAssistantNlu.preferenceFor('fastest from Minya to Assiut'),
      TransitAssistantPreference.fastest,
    );
    expect(
      TransitAssistantNlu.preferenceFor('cheapest trip to Cairo'),
      TransitAssistantPreference.cheapest,
    );
    expect(TransitAssistantNlu.preferenceFor('من المنيا لأسيوط'), isNull);
  });

  test('parses French and German routes and preferences offline', () {
    const french = 'Je veux aller de Minya à Assiout rapidement';
    const german = 'Ich will von Minya nach Assiut schnell';

    expect(TransitAssistantNlu.intentFor(french), TransitAssistantIntent.route);
    expect(TransitAssistantNlu.parseRoute(french), ('المنيا', 'أسيوط'));
    expect(
      TransitAssistantNlu.preferenceFor(french),
      TransitAssistantPreference.fastest,
    );
    expect(TransitAssistantNlu.intentFor(german), TransitAssistantIntent.route);
    expect(TransitAssistantNlu.parseRoute(german), ('المنيا', 'أسيوط'));
    expect(
      TransitAssistantNlu.preferenceFor(german),
      TransitAssistantPreference.fastest,
    );

    expect(
      TransitAssistantNlu.preferenceFor('Je veux un trajet bon marché'),
      TransitAssistantPreference.cheapest,
    );
    expect(
      TransitAssistantNlu.preferenceFor('Ich will eine billig Route'),
      TransitAssistantPreference.cheapest,
    );
    expect(
      TransitAssistantNlu.preferenceFor('Route verte'),
      TransitAssistantPreference.greenest,
    );
    expect(
      TransitAssistantNlu.preferenceFor('Green route'),
      TransitAssistantPreference.greenest,
    );
    expect(
      TransitAssistantNlu.preferenceFor('grüne Route'),
      TransitAssistantPreference.greenest,
    );
    expect(
      TransitAssistantNlu.preferenceFor('rapide et bon marché'),
      TransitAssistantPreference.fastAndCheap,
    );
  });

  test('resolves Egyptian colloquial travel and service intents', () {
    expect(
      TransitAssistantNlu.intentFor('عايز اروح من مغاغة لمطاي'),
      TransitAssistantIntent.route,
    );
    expect(
      TransitAssistantNlu.intentFor('وديني من المنيا لمغاغه'),
      TransitAssistantIntent.route,
    );
    expect(
      TransitAssistantNlu.intentFor('اركب ايه من المنيا لمطاي'),
      TransitAssistantIntent.route,
    );
    expect(
      TransitAssistantNlu.intentFor('اقرب حاجة ليا'),
      TransitAssistantIntent.nearestStation,
    );
    expect(
      TransitAssistantNlu.intentFor('كام الأجرة؟'),
      TransitAssistantIntent.fare,
    );
    expect(
      TransitAssistantNlu.intentFor('هوصل امتى؟'),
      TransitAssistantIntent.arrivalTime,
    );
    expect(
      TransitAssistantNlu.intentFor('في زحمة؟'),
      TransitAssistantIntent.crowd,
    );
    expect(
      TransitAssistantNlu.intentFor('الخط ده شغال ولا لأ؟'),
      TransitAssistantIntent.lineStatus,
    );
  });

  test('recognizes a single place without inventing route endpoints', () {
    expect(TransitAssistantNlu.singlePlace('منيا'), 'المنيا');
    expect(TransitAssistantNlu.singlePlace('مكان غير معروف'), isNull);
    expect(TransitAssistantNlu.parseRoute('مغاغة'), isNull);
  });
}
