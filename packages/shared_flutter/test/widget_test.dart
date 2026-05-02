import 'package:flutter_test/flutter_test.dart';

import 'package:expandly/app/product_context.dart';

void main() {
  test('Product context switches between Expandly client and business apps',
      () {
    ProductContext.configure(RuShangProduct.client);

    expect(ProductContext.isClientApp, isTrue);
    expect(ProductContext.appTitle, 'Expandly Client');

    ProductContext.configure(RuShangProduct.business);

    expect(ProductContext.isBusinessApp, isTrue);
    expect(ProductContext.appTitle, 'Expandly Business');
  });
}
