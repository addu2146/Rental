import 'package:flutter_test/flutter_test.dart';
import 'package:kashmir_student_housing/models/property_model.dart';

void main() {
  test('PropertyModel.fromJson maps fields correctly', () {
    final json = {
      'id': 'prop-1',
      'owner_id': 'owner-1',
      'title': 'Shared room near KU',
      'description': 'Test description',
      'price': 4500,
      'deposit': 2000,
      'address': 'Hazratbal',
      'district': 'Srinagar',
      'lat': 34.1,
      'lng': 74.8,
      'room_type': 'shared',
      'capacity': 2,
      'amenities': ['wifi'],
      'available': true,
      'approved': true,
      'views': 1,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'property_images': [
        {'image_url': 'https://example.com/a.webp', 'display_order': 0}
      ],
      'property_university_distances': [
        {'university_id': 'ku', 'distance_meters': 1500}
      ],
    };

    final model = PropertyModel.fromJson(json);

    expect(model.id, 'prop-1');
    expect(model.price, 4500);
    expect(model.imageUrls.first, 'https://example.com/a.webp');
    expect(model.distances.first.universityId, 'ku');
  });
}
