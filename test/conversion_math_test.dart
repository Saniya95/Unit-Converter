import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/main.dart';

void main() {
  group('UnitConverterMath', () {
    test('length conversion uses exact factors', () {
      final meters = UnitConverterMath.convert(
        category: 'Length',
        value: 1.0,
        fromUnit: 'km',
        toUnit: 'm',
      );

      expect(meters, 1000.0);

      final centimeters = UnitConverterMath.convert(
        category: 'Length',
        value: 2.5,
        fromUnit: 'm',
        toUnit: 'cm',
      );

      expect(centimeters, 250.0);
    });

    test('weight conversion uses exact pound definition', () {
      final pounds = UnitConverterMath.convert(
        category: 'Weight',
        value: 1.0,
        fromUnit: 'kg',
        toUnit: 'lb',
      );

      expect(pounds, closeTo(2.20462262185, 1e-11));
    });

    test('temperature conversion follows formula', () {
      final fahrenheit = UnitConverterMath.convert(
        category: 'Temperature',
        value: 100.0,
        fromUnit: 'Celsius',
        toUnit: 'Fahrenheit',
      );

      expect(fahrenheit, 212.0);

      final celsius = UnitConverterMath.convert(
        category: 'Temperature',
        value: 32.0,
        fromUnit: 'Fahrenheit',
        toUnit: 'Celsius',
      );

      expect(celsius, 0.0);
    });

    test('speed conversion is mathematically consistent both ways', () {
      final metersPerSecond = UnitConverterMath.convert(
        category: 'Speed',
        value: 36.0,
        fromUnit: 'km/h',
        toUnit: 'm/s',
      );
      expect(metersPerSecond, closeTo(10.0, 1e-12));

      final kmPerHour = UnitConverterMath.convert(
        category: 'Speed',
        value: metersPerSecond,
        fromUnit: 'm/s',
        toUnit: 'km/h',
      );
      expect(kmPerHour, closeTo(36.0, 1e-12));
    });

    test('throws for unsupported categories or units', () {
      expect(
        () => UnitConverterMath.convert(
          category: 'Volume',
          value: 1.0,
          fromUnit: 'L',
          toUnit: 'mL',
        ),
        throwsArgumentError,
      );

      expect(
        () => UnitConverterMath.convert(
          category: 'Length',
          value: 1.0,
          fromUnit: 'm',
          toUnit: 'inch',
        ),
        throwsArgumentError,
      );
    });
  });
}
