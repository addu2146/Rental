import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/property_model.dart';
import '../../../providers/filter_provider.dart';
import '../widgets/filter_chip_group.dart';

class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  late RangeValues _priceRange;
  int _maxDistanceKm = 10;

  @override
  void initState() {
    super.initState();
    final current = ref.read(filterStateProvider);
    _priceRange = RangeValues(
      (current.minPrice ?? 2000).toDouble(),
      (current.maxPrice ?? 10000).toDouble(),
    );
    _maxDistanceKm = ((current.maxDistanceMeters ?? 10000) / 1000).round();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(filterStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Filters')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Price Range (monthly)', style: Theme.of(context).textTheme.titleMedium),
          RangeSlider(
            min: 2000,
            max: 20000,
            divisions: 18,
            labels: RangeLabels(
              _priceRange.start.round().toString(),
              _priceRange.end.round().toString(),
            ),
            values: _priceRange,
            onChanged: (value) => setState(() => _priceRange = value),
          ),
          const SizedBox(height: 12),
          Text('Room Type', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilterChipGroup<RoomType>(
            items: RoomType.values,
            value: filter.roomType,
            onSelected: ref.read(filterStateProvider.notifier).setRoomType,
            label: (item) => item == RoomType.fullHouse ? 'FULL-HOUSE' : item.name.toUpperCase(),
          ),
          const SizedBox(height: 16),
          Text('University', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: filter.universityId,
            decoration: const InputDecoration(labelText: 'Near university'),
            items: AppConstants.universities
                .map(
                  (uni) => DropdownMenuItem(
                    value: uni.id,
                    child: Text(uni.name),
                  ),
                )
                .toList(),
            onChanged: ref.read(filterStateProvider.notifier).setUniversity,
          ),
          const SizedBox(height: 16),
          Text('Max Distance: $_maxDistanceKm km'),
          Slider(
            min: 1,
            max: 30,
            divisions: 29,
            value: _maxDistanceKm.toDouble(),
            onChanged: (v) => setState(() => _maxDistanceKm = v.round()),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(filterStateProvider.notifier).clear();
                    context.pop();
                  },
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(filterStateProvider.notifier).setPriceRange(
                          min: _priceRange.start.round(),
                          max: _priceRange.end.round(),
                        );
                    ref.read(filterStateProvider.notifier).setMaxDistanceMeters(_maxDistanceKm * 1000);
                    context.pop();
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
