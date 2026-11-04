import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/utils/validators.dart';

void main() {
  group('Validators.mobile', () {
    test('accepts 10-digit Indian numbers, with or without spaces / +91', () {
      expect(Validators.mobile('9876543210'), isNull);
      expect(Validators.mobile('98765 43210'), isNull);
      expect(Validators.mobile('+91 98765 43210'), isNull);
    });

    test('rejects empty, short and invalid prefixes', () {
      expect(Validators.mobile(''), isNotNull);
      expect(Validators.mobile('98765'), 'Mobile number must be 10 digits');
      expect(Validators.mobile('1234567890'), 'Enter a valid Indian mobile number');
    });

    test('optional mobile allows empty', () {
      expect(Validators.optionalMobile(''), isNull);
      expect(Validators.optionalMobile('123'), isNotNull);
    });
  });

  test('Validators.otp requires exactly six digits', () {
    expect(Validators.otp('123456'), isNull);
    expect(Validators.otp('12345'), isNotNull);
    expect(Validators.otp('12a456'), isNotNull);
    expect(Validators.otp(null), isNotNull);
  });

  test('Validators.personName', () {
    expect(Validators.personName('Priya Sharma'), isNull);
    expect(Validators.personName("D'Souza"), isNull);
    expect(Validators.personName('A'), isNotNull);
    expect(Validators.personName('R2D2'), isNotNull);
    expect(Validators.personName('   '), isNotNull);
  });

  test('Validators.optionalEmail', () {
    expect(Validators.optionalEmail(''), isNull);
    expect(Validators.optionalEmail('a.b+c@example.co.in'), isNull);
    expect(Validators.optionalEmail('not-an-email'), isNotNull);
  });

  test('Validators.optionalVehicleNumber', () {
    expect(Validators.optionalVehicleNumber(''), isNull);
    expect(Validators.optionalVehicleNumber('mh12 ab 1234'), isNull);
    expect(Validators.optionalVehicleNumber('!!'), isNotNull);
  });

  test('Validators.text enforces min and max length', () {
    expect(Validators.text('Hello world', field: 'Title', min: 5, max: 20), isNull);
    expect(Validators.text('Hi', field: 'Title', min: 5, max: 20), 'Title must be at least 5 characters');
    expect(Validators.text('x' * 21, field: 'Title', max: 20), 'Title must be under 20 characters');
  });
}
