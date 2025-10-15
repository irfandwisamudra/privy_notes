import 'package:flutter/material.dart';

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? Colors.red : null,
    ),
  );
}

EdgeInsets pagePadding(BuildContext context) {
  // safe, nyaman di ponsel & web kecil
  return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
}

ButtonStyle primaryButtonStyle(BuildContext context) {
  return ElevatedButton.styleFrom(
    minimumSize: const Size.fromHeight(48), // target sentuh ≥48dp
  );
}

Widget emptyState(String title, String desc, {IconData icon = Icons.event_note}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade500),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(desc, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
