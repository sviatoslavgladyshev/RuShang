enum RuShangProduct {
  client,
  business,
}

class ProductContext {
  ProductContext._();

  static RuShangProduct _current = RuShangProduct.client;

  static RuShangProduct get current => _current;

  static void configure(RuShangProduct product) {
    _current = product;
  }

  static bool get isClientApp => _current == RuShangProduct.client;
  static bool get isBusinessApp => _current == RuShangProduct.business;

  static String get appTitle =>
      isBusinessApp ? 'Expandly Business' : 'Expandly Client';

  static String get expectedAccountType =>
      isBusinessApp ? 'business' : 'individual';

  static String get onboardingCompletedKey => isBusinessApp
      ? 'business_app_onboarding_completed'
      : 'client_app_onboarding_completed';

  static String get defaultAccountType => expectedAccountType;
}
