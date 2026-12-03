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
