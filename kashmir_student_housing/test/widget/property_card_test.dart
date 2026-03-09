import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kashmir_student_housing/features/home/widgets/property_card.dart';
import 'package:kashmir_student_housing/models/property_model.dart';

void main() {
  testWidgets('PropertyCard displays property title and monthly rent', (tester) async {
    final now = DateTime.now();
    final property = PropertyModel(
      id: 'prop-1',
      ownerId: 'owner-1',
      title: 'Test Property',
      description: 'Desc',
      price: 5000,
      address: 'Address',
      district: 'Srinagar',
      lat: 34.1,
      lng: 74.8,
      roomType: RoomType.shared,
      capacity: 1,
      amenities: const [],
      available: true,
      approved: true,
      views: 0,
      imageUrls: const [],
      distances: const [],
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: PropertyCard(property: property))),
    );

    expect(find.text('Test Property'), findsOneWidget);
    expect(find.textContaining('/month'), findsOneWidget);
  });
}
