import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/utils/idempotency.dart';
import 'package:society_app/features/parking/domain/parking_common.dart';
import 'package:society_app/features/vehicles/domain/vehicle_number.dart';

void main() {
  group('VehicleNumber', () {
    test('normalises case, spaces, hyphens and dots', () {
      expect(VehicleNumber.normalize(' mh 12-ab.1234 '), 'MH12AB1234');
      expect(VehicleNumber.normalize(null), '');
    });

    test('accepts standard Indian, Delhi-style and Bharat-series plates', () {
      for (final plate in ['MH 12 AB 1234', 'DL 3C AF 0012', 'KA 01 1234', 'ka05mn4455', '22 BH 1234 AA']) {
        expect(VehicleNumber.validate(plate), isNull, reason: plate);
      }
    });

    test('explains what is wrong with an invalid number', () {
      expect(VehicleNumber.validate(''), 'Enter the vehicle number');
      expect(VehicleNumber.validate('MH1'), 'Vehicle number is too short');
      expect(VehicleNumber.validate('MH12AB1234567890'), 'Vehicle number is too long');
      expect(VehicleNumber.validate('MH12@B1234'), 'Use only letters and digits');
      expect(VehicleNumber.validate('MH12AB123'), contains('valid Indian number'));
      expect(VehicleNumber.validate('1234MH12'), contains('valid Indian number'));
    });

    test('the generic format allows temporary and foreign registrations', () {
      expect(VehicleNumber.validate('TN2024TEMP77'), isNotNull, reason: 'not an Indian format');
      expect(VehicleNumber.validate('TN2024TEMP77', format: VehicleNumberFormat.generic), isNull);
      expect(VehicleNumber.validate('', required: false), isNull);
    });

    test('formats plates for display', () {
      expect(VehicleNumber.display('MH12AB1234'), 'MH 12 AB 1234');
      expect(VehicleNumber.display('KA011234'), 'KA 01 1234');
      expect(VehicleNumber.display('22BH1234AA'), '22 BH 1234 AA');
      expect(VehicleNumber.display('tn2024temp77'), 'TN2024TEMP77');
    });
  });

  group('Money', () {
    test('parses server amounts without floating-point drift', () {
      expect(Money.parse('120.00').minorUnits, 12000);
      expect(Money.parse('70.8').minorUnits, 7080);
      expect(Money.parse(35).minorUnits, 3500);
      expect(Money.parse(0.1 + 0.2).minorUnits, 30);
      expect(Money.parse('-5.25').minorUnits, -525);
      expect(Money.parse('not a number').minorUnits, 0);
    });

    test('formats rupees with Indian digit grouping', () {
      expect(const Money(14160).format(), '₹141.60');
      expect(const Money(12345678).format(), '₹1,23,456.78');
      expect(const Money(7080).toDecimalString(), '70.80');
      expect(const Money(7080).toJson(), {'amount': '70.80', 'currency': 'INR'});
    });
  });

  test('idempotency keys are random UUID v4 values', () {
    final first = newIdempotencyKey();
    final second = newIdempotencyKey();
    expect(first, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(first, isNot(second));
  });
}
