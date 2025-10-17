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
  return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
}

ButtonStyle primaryButtonStyle(BuildContext context) {
  return ElevatedButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );
}

ButtonStyle outlineButtonStyle(BuildContext context) {
  return OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );
}

class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxContentWidth;
  const ResponsiveCenter({super.key, required this.child, this.maxContentWidth = 720});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: child,
      ),
    );
  }
}

Widget emptyState(String title, String desc, {IconData icon = Icons.event_note}) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Colors.grey.shade500),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text(desc, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
