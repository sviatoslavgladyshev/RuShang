import 'package:expandly/app/product_context.dart';

class AccountTypeManager {
  static String? _accountType;

  static void setAccountType(String? type) {
    _accountType = type;
  }

  static String? getAccountType() {
    return _accountType;
  }

  static bool isBusiness() {
    return getAccountType() == 'business';
  }

  static bool isIndividual() {
    return getAccountType() == 'individual';
  }

  static bool matchesCurrentProduct() {
    final accountType = getAccountType();
    return accountType == null || accountType == ProductContext.expectedAccountType;
  }
}
