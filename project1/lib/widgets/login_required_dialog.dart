import 'package:flutter/material.dart';

import '../screens/login_screen.dart';

// Dialog untuk Tamu yang mencoba mengajukan peminjaman (otorisasi sederhana).
Future<void> showLoginRequiredDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Login diperlukan'),
      content: const Text(
        'Masuk sebagai mahasiswa untuk mengajukan peminjaman ruangan.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          },
          child: const Text('Masuk'),
        ),
      ],
    ),
  );
}