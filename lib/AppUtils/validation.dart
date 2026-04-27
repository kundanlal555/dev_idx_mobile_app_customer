import '../AppUtils/app_export_file.dart';
import 'package:flutter/services.dart';
String firstNameValidation(String name) {
  if (name == "") {
    return "This field can’t remain empty";
  } else {
    return "";
  }
}

// Validation errors map
Map<String, String> validationMap = {
  "firstName": "",
  "lastName": "",
  "email": "",
  "phone": "",
  "password": "",
  "passwordConfirm": "",
  "phoneOTP": "",
  "emailOTP": "",
};

bool isValidEmail(String email) {
  final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
  return emailRegex.hasMatch(email);
}
class PhoneNumbersFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (!oldValue.text.contains("(") &&
        oldValue.text.length >= 10 &&
        newValue.text.length != oldValue.text.length) {
      return TextEditingValue(
        text: "",
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    if (oldValue.text.length > newValue.text.length) {
      return TextEditingValue(
        text: newValue.text.toString(),
        selection: TextSelection.collapsed(offset: newValue.text.length),
      );
    }

    var newText = newValue.text;
    if (newText.length == 1) newText = "($newText";
    if (newText.length == 4) newText = "$newText) ";
    if (newText.length == 9) newText = "$newText-";

    return TextEditingValue(
      text: newText.toString(),
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

enum PasswordStrength { Weak, Medium, Strong }

PasswordStrength checkPasswordStrength(String password) {
  final hasUppercase = password.contains(RegExp(r'[A-Z]'));
  final hasDigits = password.contains(RegExp(r'\d'));
  final hasLowercase = password.contains(RegExp(r'[a-z]'));
  final hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  final hasMinLength = password.length >= 8;

  if (hasMinLength && hasUppercase && hasLowercase && hasDigits && hasSpecialCharacters) {
    return PasswordStrength.Strong;
  } else if (hasMinLength && (hasUppercase || hasLowercase) && hasDigits) {
    return PasswordStrength.Medium;
  } else {
    return PasswordStrength.Weak;
  }
}
