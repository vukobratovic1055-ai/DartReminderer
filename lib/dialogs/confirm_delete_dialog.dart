import 'package:flutter/material.dart';
import '../../strings.dart';
import '../constants.dart';

Future<bool> showConfirmDeleteHistoryDialog(BuildContext context, Strings s) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (context) => Dialog(
      backgroundColor: Colors.grey.shade700.withOpacity(0.92),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.confirmDeleteTitle,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            Text(s.confirmDeleteBody, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: withStandardRadius(TextButton.styleFrom()),
                  child: Text(s.giveUp, style: const TextStyle(color: Colors.white70)),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: withStandardRadius(
                    FilledButton.styleFrom(backgroundColor: Colors.red),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(s.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return confirmed ?? false;
}