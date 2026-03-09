import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/validators.dart';
import '../../../models/property_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/property_provider.dart';

class AddPropertyScreen extends ConsumerStatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _deposit = TextEditingController();
  final _address = TextEditingController();
  final _district = TextEditingController(text: 'Srinagar');
  final _lat = TextEditingController();
  final _lng = TextEditingController();

  final _picker = ImagePicker();
  List<XFile> _images = [];
  RoomType _roomType = RoomType.shared;
  final _amenities = <String>[];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _deposit.dispose();
    _address.dispose();
    _district.dispose();
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(propertyControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Property')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            OutlinedButton.icon(
              onPressed: _pickImages,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text('Select Images (${_images.length}/${AppConstants.maxPropertyImages})'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              validator: (v) => Validators.requiredField(v, 'Title'),
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              validator: (v) => Validators.requiredField(v, 'Description'),
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              validator: Validators.currency,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Monthly Rent'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _deposit,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Deposit (optional)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RoomType>(
              value: _roomType,
              decoration: const InputDecoration(labelText: 'Room Type'),
              items: RoomType.values
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(r == RoomType.fullHouse ? 'FULL-HOUSE' : r.name.toUpperCase()),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _roomType = value);
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['wifi', 'parking', 'laundry', 'meals', 'geyser']
                  .map(
                    (item) => FilterChip(
                      label: Text(item.toUpperCase()),
                      selected: _amenities.contains(item),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _amenities.add(item);
                          } else {
                            _amenities.remove(item);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              validator: (v) => Validators.requiredField(v, 'Address'),
              decoration: const InputDecoration(labelText: 'Address'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _district,
              validator: (v) => Validators.requiredField(v, 'District'),
              decoration: const InputDecoration(labelText: 'District'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lat,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.requiredField(v, 'Latitude'),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _lng,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.requiredField(v, 'Longitude'),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: action.isLoading ? null : _submit,
              child: action.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Submit for Approval'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    final remaining = AppConstants.maxPropertyImages - _images.length;
    if (remaining <= 0) return;

    final picks = await _picker.pickMultiImage(imageQuality: 85, maxHeight: 1400, maxWidth: 1400);
    if (picks.isEmpty) return;

    setState(() {
      _images = [..._images, ...picks.take(remaining)];
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one image.')));
      return;
    }

    final lat = double.tryParse(_lat.text.trim());
    final lng = double.tryParse(_lng.text.trim());
    if (lat == null || lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid location coordinates.')));
      return;
    }

    final authUser = ref.read(authUserProvider);
    if (authUser == null) return;

    try {
      await ref.read(propertyControllerProvider.notifier).createProperty(
            propertyData: {
              'owner_id': authUser.id,
              'title': _title.text.trim(),
              'description': _description.text.trim(),
              'price': int.parse(_price.text.trim()),
              'deposit': int.tryParse(_deposit.text.trim()),
              'address': _address.text.trim(),
              'district': _district.text.trim(),
              'lat': lat,
              'lng': lng,
              'room_type': _roomType == RoomType.fullHouse ? 'full-house' : _roomType.name,
              'capacity': 1,
              'amenities': _amenities,
              'available': true,
              'approved': false,
            },
            images: _images,
            lat: lat,
            lng: lng,
          );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Property submitted for admin approval.')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
