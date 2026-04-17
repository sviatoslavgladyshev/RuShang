import 'package:flutter/services.dart';
import 'package:expandly/components/custom_country_picker.dart';

class PhoneInputFormatter extends TextInputFormatter {
  final String? countryCode;

  PhoneInputFormatter({this.countryCode});

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Remove all non-digit characters
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    
    // Limit input length based on country
    int maxLength = _getMaxLength(countryCode);
    if (digitsOnly.length > maxLength) {
      // Don't allow more digits than max length - return old value
      return oldValue;
    }
    
    // Format the phone number
    String formattedValue = _formatPhoneNumber(digitsOnly, countryCode);
    
    // Calculate cursor position
    int cursorPosition = _calculateCursorPosition(
      oldValue.text,
      newValue.text,
      formattedValue,
      newValue.selection.baseOffset,
    );
    
    return TextEditingValue(
      text: formattedValue,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }

  int _getMaxLength(String? countryCode) {
    switch (countryCode) {
      case 'US':
      case 'CA':
        return 10;
      case 'CN':
        return 11;
      case 'RU':
        return 10;
      case 'GB':
        return 10;
      case 'IN':
        return 10;
      case 'DE':
        return 11;
      case 'FR':
        return 10;
      case 'JP':
        return 11;
      case 'AU':
        return 10;
      case 'BR':
        return 11;
      case 'MX':
        return 10;
      case 'ES':
        return 9;
      case 'IT':
        return 10;
      default:
        return 11; // Default to 11 digits for unknown countries
    }
  }

  String _formatPhoneNumber(String digitsOnly, String? countryCode) {
    if (digitsOnly.isEmpty) return '';

    switch (countryCode) {
      case 'US':
      case 'CA':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3)}';
        } else {
          return '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}';
        }
      
      case 'GB':
        if (digitsOnly.length <= 5) {
          return digitsOnly;
        } else {
          return '${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
        }
      
      case 'CN':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 7) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 7)} ${digitsOnly.substring(7)}';
        }
      
      case 'RU':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else if (digitsOnly.length <= 8) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6, 8)}-${digitsOnly.substring(8)}';
        }
      
      case 'IN':
        if (digitsOnly.length <= 5) {
          return digitsOnly;
        } else {
          return '${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
        }
      
      case 'DE':
        if (digitsOnly.length <= 4) {
          return digitsOnly;
        } else if (digitsOnly.length <= 8) {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4)}';
        } else {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4, 8)} ${digitsOnly.substring(8)}';
        }
      
      case 'FR':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 4) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2)}';
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 4)} ${digitsOnly.substring(4)}';
        } else if (digitsOnly.length <= 8) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 4)} ${digitsOnly.substring(4, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 4)} ${digitsOnly.substring(4, 6)} ${digitsOnly.substring(6, 8)} ${digitsOnly.substring(8)}';
        }
      
      case 'JP':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 2)}-${digitsOnly.substring(2)}';
        } else if (digitsOnly.length <= 10) {
          return '${digitsOnly.substring(0, 2)}-${digitsOnly.substring(2, 6)}-${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 2)}-${digitsOnly.substring(2, 6)}-${digitsOnly.substring(6, 10)}';
        }
      
      case 'AU':
        if (digitsOnly.length <= 4) {
          return digitsOnly;
        } else {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4)}';
        }
      
      case 'BR':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 7) {
          return '(${digitsOnly.substring(0, 2)}) ${digitsOnly.substring(2)}';
        } else {
          return '(${digitsOnly.substring(0, 2)}) ${digitsOnly.substring(2, 7)}-${digitsOnly.substring(7)}';
        }
      
      case 'MX':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2)}';
        } else {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 6)} ${digitsOnly.substring(6)}';
        }
      
      case 'ES':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6)}';
        }
      
      case 'IT':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6)}';
        }
      
      default:
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else if (digitsOnly.length <= 9) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6, 9)} ${digitsOnly.substring(9)}';
        }
    }
  }

  int _calculateCursorPosition(String oldText, String newText, String formattedText, int cursorPos) {
    // Count digits before cursor in the new input
    int digitsBeforeCursor = newText.substring(0, cursorPos).replaceAll(RegExp(r'[^\d]'), '').length;
    
    // Find position in formatted text that has same number of digits
    int count = 0;
    int position = 0;
    
    for (int i = 0; i < formattedText.length; i++) {
      if (RegExp(r'\d').hasMatch(formattedText[i])) {
        count++;
        if (count == digitsBeforeCursor) {
          position = i + 1;
          break;
        }
      }
    }
    
    return position.clamp(0, formattedText.length);
  }
}

class PhoneFormatter {
  /// Formats a phone number based on the country code
  static String formatPhoneNumber(String value, Country? country) {
    if (country == null || value.isEmpty) return value;
    
    // Remove all non-digit characters
    String digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    
    // Format based on country code
    switch (country.code) {
      // US, Canada, and other +1 countries
      case 'US':
      case 'CA':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3)}';
        } else {
          return '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}';
        }
      
      // UK
      case 'GB':
        if (digitsOnly.length <= 5) {
          return digitsOnly;
        } else if (digitsOnly.length <= 10) {
          return '${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
        } else {
          return '${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5, 10)} ${digitsOnly.substring(10)}';
        }
      
      // China
      case 'CN':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 7) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 7)} ${digitsOnly.substring(7)}';
        }
      
      // Russia
      case 'RU':
        if (digitsOnly.length <= 1) {
          return digitsOnly;
        } else if (digitsOnly.length <= 4) {
          return '${digitsOnly.substring(0, 1)} (${digitsOnly.substring(1)})';
        } else if (digitsOnly.length <= 7) {
          return '${digitsOnly.substring(0, 1)} (${digitsOnly.substring(1, 4)}) ${digitsOnly.substring(4)}';
        } else {
          return '${digitsOnly.substring(0, 1)} (${digitsOnly.substring(1, 4)}) ${digitsOnly.substring(4, 7)}-${digitsOnly.substring(7, 9)}-${digitsOnly.substring(9)}';
        }
      
      // India
      case 'IN':
        if (digitsOnly.length <= 5) {
          return digitsOnly;
        } else if (digitsOnly.length <= 10) {
          return '${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5)}';
        } else {
          return '${digitsOnly.substring(0, 5)} ${digitsOnly.substring(5, 10)} ${digitsOnly.substring(10)}';
        }
      
      // Germany
      case 'DE':
        if (digitsOnly.length <= 4) {
          return digitsOnly;
        } else if (digitsOnly.length <= 8) {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4)}';
        } else {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4, 8)} ${digitsOnly.substring(8)}';
        }
      
      // France
      case 'FR':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 4) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2)}';
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 4)} ${digitsOnly.substring(4)}';
        } else if (digitsOnly.length <= 8) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 4)} ${digitsOnly.substring(4, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 4)} ${digitsOnly.substring(4, 6)} ${digitsOnly.substring(6, 8)} ${digitsOnly.substring(8)}';
        }
      
      // Japan
      case 'JP':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 2)}-${digitsOnly.substring(2)}';
        } else if (digitsOnly.length <= 10) {
          return '${digitsOnly.substring(0, 2)}-${digitsOnly.substring(2, 6)}-${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 2)}-${digitsOnly.substring(2, 6)}-${digitsOnly.substring(6, 10)}-${digitsOnly.substring(10)}';
        }
      
      // Australia
      case 'AU':
        if (digitsOnly.length <= 4) {
          return digitsOnly;
        } else if (digitsOnly.length <= 8) {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4)}';
        } else {
          return '${digitsOnly.substring(0, 4)} ${digitsOnly.substring(4, 8)} ${digitsOnly.substring(8)}';
        }
      
      // Brazil
      case 'BR':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 7) {
          return '(${digitsOnly.substring(0, 2)}) ${digitsOnly.substring(2)}';
        } else if (digitsOnly.length <= 11) {
          return '(${digitsOnly.substring(0, 2)}) ${digitsOnly.substring(2, 7)}-${digitsOnly.substring(7)}';
        } else {
          return '(${digitsOnly.substring(0, 2)}) ${digitsOnly.substring(2, 7)}-${digitsOnly.substring(7, 11)}-${digitsOnly.substring(11)}';
        }
      
      // Mexico
      case 'MX':
        if (digitsOnly.length <= 2) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2)}';
        } else if (digitsOnly.length <= 10) {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 6)} ${digitsOnly.substring(6, 10)} ${digitsOnly.substring(10)}';
        }
      
      // Spain
      case 'ES':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else if (digitsOnly.length <= 9) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6, 9)} ${digitsOnly.substring(9)}';
        }
      
      // Italy
      case 'IT':
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else if (digitsOnly.length <= 10) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6, 10)} ${digitsOnly.substring(10)}';
        }
      
      // Default formatting: groups of 3-4 digits
      default:
        if (digitsOnly.length <= 3) {
          return digitsOnly;
        } else if (digitsOnly.length <= 6) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3)}';
        } else if (digitsOnly.length <= 9) {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6)}';
        } else {
          return '${digitsOnly.substring(0, 3)} ${digitsOnly.substring(3, 6)} ${digitsOnly.substring(6, 9)} ${digitsOnly.substring(9)}';
        }
    }
  }
  
  /// Removes formatting from a phone number
  static String unformatPhoneNumber(String value) {
    return value.replaceAll(RegExp(r'[^\d]'), '');
  }
}

