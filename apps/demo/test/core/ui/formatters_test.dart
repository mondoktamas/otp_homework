import 'package:demo/core/ui/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formatters.axisPrice', () {
    test('uses whole numbers for whole steps', () {
      expect(Formatters.axisPrice(31600, 20), '31,600');
      expect(Formatters.axisPrice(1342, 1), '1,342');
    });

    test('takes its precision from the step, not the price', () {
      expect(Formatters.axisPrice(1342.2, 0.2), '1,342.2');
      expect(Formatters.axisPrice(31602.5, 2.5), '31,602.5');
      expect(Formatters.axisPrice(74.21, 0.01), '74.21');
      expect(Formatters.axisPrice(1.08525, 0.00005), '1.08525');
    });

    test('ignores floating point noise in the step', () {
      expect(Formatters.axisPrice(0.3, 0.1 + 0.2), '0.3');
    });

    test('keeps neighbouring labels apart on a narrow range', () {
      final labels = [
        for (var i = 0; i < 6; i++) Formatters.axisPrice(1342 + i * 0.2, 0.2),
      ];
      expect(labels.toSet(), hasLength(labels.length));
    });
  });

  group('Formatters.money', () {
    test('signs positive amounts', () {
      expect(Formatters.money(6246629.4, 'HUF'), '+6,246,629 HUF');
      expect(Formatters.money(-1000, 'HUF'), '-1,000 HUF');
    });
  });

  group('Formatters.count', () {
    test('groups thousands', () {
      expect(Formatters.count(12345), '12,345');
      expect(Formatters.count(0), '0');
    });
  });
}
