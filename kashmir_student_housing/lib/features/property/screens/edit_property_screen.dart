import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/validators.dart';
import '../../../providers/property_provider.dart';

class EditPropertyScreen extends ConsumerStatefulWidget {
  const EditPropertyScreen({
    super.key,
    required this.propertyId,
  });

  final String propertyId;

  @override
  ConsumerState<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends ConsumerState<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _address = TextEditingController();

  bool _loaded = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final propertyAsync = ref.watch(propertyDetailProvider(widget.propertyId));
    final action = ref.watch(propertyControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Property')),
      body: propertyAsync.when(
        data: (property) {
          if (!_loaded) {
            _title.text = property.title;
            _description.text = property.description;
            _price.text = property.price.toString();
            _address.text = property.address;
            _loaded = true;
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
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
                  keyboardType: TextInputType.number,
                  validator: Validators.currency,
                  decoration: const InputDecoration(labelText: 'Monthly Rent'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  validator: (v) => Validators.requiredField(v, 'Address'),
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: action.isLoading ? null : _save,
                  child: action.isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Save Changes'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref.read(propertyControllerProvider.notifier).updateProperty(widget.propertyId, {
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'price': int.parse(_price.text.trim()),
        'address': _address.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property updated.')));
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
