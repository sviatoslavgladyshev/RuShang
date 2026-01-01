import 'package:shop/components/custom_country_picker.dart';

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

