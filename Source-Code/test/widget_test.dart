import 'package:flutter_test/flutter_test.dart';
import 'package:capora/core/utils/validators.dart';
import 'package:capora/features/shelter/domain/entities/shelter.dart';

void main() {
  group('CAPORA Domain & Validators', () {
    test('Shelter computes available spaces and status accurately', () {
      const openShelter = Shelter(
        id: 'SH-1',
        name: 'Central Camp',
        address: '12 Main St',
        district: 'Colombo',
        capacity: 100,
        occupied: 40,
        latitude: 6.9271,
        longitude: 79.8612,
        active: true,
      );
      expect(openShelter.available, 60);
      expect(openShelter.status, 'Open');

      final fullShelter = openShelter.copyWith(occupied: 100);
      expect(fullShelter.available, 0);
      expect(fullShelter.status, 'Full');

      final closedShelter = openShelter.copyWith(active: false);
      expect(closedShelter.status, 'Closed');
    });

    test('Validators enforce email, password, and capacity rules', () {
      expect(Validators.email('bad'), isNotNull);
      expect(Validators.email('admin@capora.org'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('Admin@123'), isNull);
      expect(Validators.capacity('0'), isNotNull);
      expect(Validators.capacity('250'), isNull);
    });
  });
}
