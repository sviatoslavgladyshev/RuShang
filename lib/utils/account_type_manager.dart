// Simple account type manager for demo purposes
// In a real app, this would be stored in a database or secure storage
class AccountTypeManager {
  static String? _accountType;

  static void setAccountType(String? type) {
    _accountType = type;
  }

  static String? getAccountType() {
    return _accountType;
  }

  static bool isBusiness() {
    return _accountType == 'business';
  }

  static bool isIndividual() {
    return _accountType == 'individual';
  }
}

