import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';

class PhoneInputField extends StatelessWidget {
  const PhoneInputField({
    super.key,
    required this.controller,
  });

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      validator: Validators.indianPhone,
      decoration: const InputDecoration(
        labelText: 'Phone Number',
        hintText: '9876543210',
        prefixText: '+91 ',
        prefixIcon: Icon(Icons.phone_android),
      ),
    );
  }
}
