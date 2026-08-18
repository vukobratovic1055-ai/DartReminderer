import 'package:flutter/material.dart';
import '../../models/task.dart';
import '../../strings.dart';
import '../constants.dart';
/// Rezultat popunjavanja dijaloga — sirovi podaci bez id-a, boje ili pozicije.
/// Te stvari dodeljuje ekran koji poziva dijalog.
class TaskDraft {
  final String title;
  final String description;
  final int durationDays;
  final bool useStandardReminder;
  final int standardReminderMinutes;
  final List<TimeOfDayValue> customReminders;

  TaskDraft({
    required this.title,
    required this.description,
    required this.durationDays,
    required this.useStandardReminder,
    required this.standardReminderMinutes,
    required this.customReminders,
  });
}

Future<TaskDraft?> showAddTaskDialog(
    BuildContext context,
    Strings s, {
      String? initialTitle,
      String? initialDescription,
    }) {
  final titleController = TextEditingController(text: initialTitle ?? '');
  final descriptionController = TextEditingController(text: initialDescription ?? '');
  bool useStandard = false;
  int standardReminderMinutes = 120;
  List<TimeOfDay> customTimes = [];
  int durationDays = 1;
  bool showAdvanced = false;

  return showDialog<TaskDraft>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(s.newTask),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(hintText: s.taskNameHint),
                      autofocus: true,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(hintText: s.descriptionHint),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.standardReminder),
                      value: useStandard,
                      onChanged: (value) => setDialogState(() => useStandard = value),
                    ),
                    if (useStandard) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(s.every15min),
                            selected: standardReminderMinutes == 15,
                            onSelected: (_) => setDialogState(() => standardReminderMinutes = 15),
                          ),
                          ChoiceChip(
                            label: Text(s.every30min),
                            selected: standardReminderMinutes == 30,
                            onSelected: (_) => setDialogState(() => standardReminderMinutes = 30),
                          ),
                          ChoiceChip(
                            label: Text(s.every1h),
                            selected: standardReminderMinutes == 60,
                            onSelected: (_) => setDialogState(() => standardReminderMinutes = 60),
                          ),
                          ChoiceChip(
                            label: Text(s.every2h),
                            selected: standardReminderMinutes == 120,
                            onSelected: (_) => setDialogState(() => standardReminderMinutes = 120),
                          ),
                        ],
                      ),
                    ],
                    const Divider(),
                    InkWell(
                      onTap: () => setDialogState(() => showAdvanced = !showAdvanced),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.advancedOptions,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Icon(showAdvanced
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down),
                          ],
                        ),
                      ),
                    ),
                    if (showAdvanced) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s.durationLabel),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: durationDays > 1
                                    ? () => setDialogState(() => durationDays--)
                                    : null,
                              ),
                              Text('$durationDays', style: const TextStyle(fontSize: 16)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => setDialogState(() => durationDays++),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s.customReminders),
                          TextButton.icon(
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(s.addButton),
                            onPressed: () async {
                              final result = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (result != null) {
                                setDialogState(() => customTimes.add(result));
                              }
                            },
                          ),
                        ],
                      ),
                      if (customTimes.isEmpty)
                        Text(s.noRemindersAdded, style: const TextStyle(color: Colors.grey)),
                      Wrap(
                        spacing: 8,
                        children: customTimes.map((t) {
                          return Chip(
                            label: Text(t.format(context)),
                            onDeleted: () => setDialogState(() => customTimes.remove(t)),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: withStandardRadius(TextButton.styleFrom()),
                child: Text(s.cancel),
              ),
              FilledButton(
                style: withStandardRadius(FilledButton.styleFrom()),
                onPressed: () {
                  if (titleController.text.trim().isEmpty) return;
                  Navigator.pop(
                    context,
                    TaskDraft(
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim(),
                      durationDays: durationDays,
                      useStandardReminder: useStandard,
                      standardReminderMinutes: standardReminderMinutes,
                      customReminders: customTimes
                          .map((t) => TimeOfDayValue(hour: t.hour, minute: t.minute))
                          .toList(),
                    ),
                  );
                },
                child: Text(s.addButton),
              ),
            ],
          );
        },
      );
    },
  );
}