import 'package:barber/core/constants/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Phase 1 defaults are configured', () {
    expect(AppConstants.databaseName, 'barber_cashier.db');
    expect(AppConstants.defaultUsername, 'admin');
    expect(AppConstants.defaultPassword, 'admin123');
    expect(AppConstants.defaultRole, 'owner');
  });
}
