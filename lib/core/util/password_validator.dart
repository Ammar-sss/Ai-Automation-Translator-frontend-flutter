import 'dart:convert';

/// Client-side password policy matching the backend's `PasswordPolicy`.
class PasswordValidator {
  new _();

  static final RegExp _uppercase = RegExp('[A-Z]');
  static final RegExp _lowercase = RegExp('[a-z]');
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _special = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  static String? validate(
    String? value, {
    required String emptyMessage,
    required String minLengthMessage,
    required String uppercaseMessage,
    required String lowercaseMessage,
    required String digitMessage,
    required String specialCharacterMessage,
    required String tooLongMessage,
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    if (value.length < 8) {
      return minLengthMessage;
    }
    if (!_uppercase.hasMatch(value)) {
      return uppercaseMessage;
    }
    if (!_lowercase.hasMatch(value)) {
      return lowercaseMessage;
    }
    if (!_digit.hasMatch(value)) {
      return digitMessage;
    }
    if (!_special.hasMatch(value)) {
      return specialCharacterMessage;
    }
    if (utf8.encode(value).length > 72) {
      return tooLongMessage;
    }
    return null;
  }
}
