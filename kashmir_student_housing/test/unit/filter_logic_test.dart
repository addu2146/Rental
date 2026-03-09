import 'package:flutter_test/flutter_test.dart';
import 'package:kashmir_student_housing/models/property_model.dart';

void main() {
  test('distance filter keeps only near properties', () {
    const distances = [
      PropertyUniversityDistance(universityId: 'ku', distanceMeters: 500),
      PropertyUniversityDistance(universityId: 'ku', distanceMeters: 6500),
    ];

    final filtered = distances.where((d) => d.distanceMeters <= 5000).toList();
    expect(filtered.length, 1);
  });
}
