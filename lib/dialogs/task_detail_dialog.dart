import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../strings.dart';

Color _darkenDialog(Color color, [double amount = 0.25]) {
  final hsl = HSLColor.fromColor(color);
  final darker = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
  return darker.toColor();
}

void showTaskDetailDialog(BuildContext context, Task task, Strings s, Color cardColor) {
  final deadline = DateTime(task.date.year, task.date.month, task.date.day)
      .add(Duration(days: task.durationDays - 1));

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: cardColor.withOpacity(0.94),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _darkenDialog(cardColor, 0.25), width: 3),
      ),
      title: Text(task.title),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.description.isNotEmpty ? task.description : s.noDescriptionText,
                style: TextStyle(
                  fontStyle: task.description.isEmpty ? FontStyle.italic : FontStyle.normal,
                  color: task.description.isEmpty ? Colors.grey : Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              Text('${s.createdLabel} ${DateFormat('dd-MM-yyyy HH:mm').format(task.createdAt)}'),
              const SizedBox(height: 4),
              Text('${s.deadlineLabel} ${DateFormat('dd-MM-yyyy').format(deadline)}'),
              const SizedBox(height: 16),
              Text(s.remindersLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              if (task.useStandardReminder)
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text('• Standardno (svaka 2h)'),
                ),
              if (task.customReminders.isEmpty && !task.useStandardReminder)
                Text(s.noRemindersText, style: const TextStyle(color: Colors.grey)),
              ...task.customReminders.map(
                    (r) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${r.format()}'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.black, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: Text(s.close),
        ),
      ],
    ),
  );
}