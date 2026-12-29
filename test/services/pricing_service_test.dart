
import 'package:flutter_test/flutter_test.dart';

import '../../lib/services/pricing_service.dart';

void main() {
  late PricingService pricingService;

  setUp(() {
    pricingService = PricingService();
  });

  group('PricingService Tests', () {
    test('Calculate total cost correctly', () {
      final result = pricingService.calculateBeadCost(
        4,
        0.25,
      );

      expect(result, closeTo(1.00, 0.000001));
    });

    test('Return zero when bead count is zero', () {
      final result = pricingService.calculateBeadCost(
        0,
        0.25,
      );

      expect(result, 0.0);
    });

    test('Calculate decimal prices correctly', () {
      final result = pricingService.calculateBeadCost(
        3,
        0.10,
      );

      expect(result, closeTo(0.30, 0.000001));
    });
  });
}
