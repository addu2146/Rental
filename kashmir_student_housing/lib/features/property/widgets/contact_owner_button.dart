import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactOwnerButton extends StatelessWidget {
  const ContactOwnerButton({
    super.key,
    required this.phone,
    required this.propertyTitle,
  });

  final String phone;
  final String propertyTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _call,
            icon: const Icon(Icons.phone),
            label: const Text('Call'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _whatsapp,
            icon: const Icon(Icons.message),
            label: const Text('WhatsApp'),
          ),
        ),
      ],
    );
  }

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: phone);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _whatsapp() async {
    final encoded = Uri.encodeComponent('Hi, I am interested in "$propertyTitle".');
    final uri = Uri.parse('https://wa.me/$phone?text=$encoded');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
