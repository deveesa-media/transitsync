import 'package:flutter/foundation.dart';

@immutable
class TrustedContact {
  const TrustedContact({required this.name, required this.phone});

  factory TrustedContact.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final phone = json['phone'];
    if (name is! String || name.trim().isEmpty || phone is! String) {
      throw const FormatException(
        'Trusted contact must have a name and phone.',
      );
    }
    final normalizedPhone = normalizePhone(phone);
    if (!_isValidPhone(normalizedPhone)) {
      throw const FormatException('Trusted contact phone is invalid.');
    }
    return TrustedContact(name: name.trim(), phone: normalizedPhone);
  }

  final String name;
  final String phone;

  static String normalizePhone(String value) =>
      value.replaceAll(RegExp(r'[^0-9]'), '');

  static bool isValidPhone(String value) =>
      _isValidPhone(normalizePhone(value));

  static bool _isValidPhone(String value) =>
      value.length >= 8 && value.length <= 15;

  Map<String, String> toJson() => {'name': name, 'phone': phone};
}
