import 'package:flutter_test/flutter_test.dart';
import 'package:padel_rental/core/validators.dart';

void main() {
  test('email validator', () {
    expect(Validators.email('player@test.com'), isNull);
    expect(Validators.email('wrong-email'), isNotNull);
  });

  test('password must be at least 6 characters', () {
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('price must be a positive number', () {
    expect(Validators.positiveNumber('50'), isNull);
    expect(Validators.positiveNumber('-1'), isNotNull);
    expect(Validators.positiveNumber('abc'), isNotNull);
  });
}
