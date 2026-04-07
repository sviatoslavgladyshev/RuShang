import 'package:shop/app/product_context.dart';

class AccountTypeManager {
  static String? _accountType;

  static void setAccountType(String? type) {
    _accountType = type;
  }

  static String? getAccountType() {
    return _accountType ?? ProductContext.defaultAccountType;
  }

  static bool isBusiness() {
    return getAccountType() == 'business';
  }

  static bool isIndividual() {
    return getAccountType() == 'individual';
  }
}
