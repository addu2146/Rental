import 'package:flutter/material.dart';

class AmenitiesGrid extends StatelessWidget {
  const AmenitiesGrid({
    super.key,
    required this.amenities,
  });

  final List<String> amenities;

  @override
  Widget build(BuildContext context) {
    if (amenities.isEmpty) {
      return const Text('No amenities listed.');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: amenities
          .map((item) => Chip(label: Text(item)))
          .toList(),
    );
  }
}
