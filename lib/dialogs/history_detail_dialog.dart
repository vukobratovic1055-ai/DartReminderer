import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../history_store.dart';
import '../strings.dart';
import '../constants.dart';

enum HistoryDetailAction { closed, restore, delete }

Future<HistoryDetailAction?> showHistoryDetailDialog(
    BuildContext context,
    HistoryEntry entry,
    Strings s,
    ) {
  return showDialog<HistoryDetailAction>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(entry.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.description.isNotEmpty) ...[
            Text(entry.description),
            const SizedBox(height: 16),
          ],
          Text('${s.dateAddedLabel} ${DateFormat('dd-MM-yyyy').format(entry.dateAdded)}'),
          const SizedBox(height: 4),
          Text('${s.createdLabel} ${DateFormat('dd-MM-yyyy HH:mm').format(entry.createdAt)}'),
          const SizedBox(height: 4),
          Text('${s.finishedLabel} ${DateFormat('dd-MM-yyyy HH:mm').format(entry.finishedAt)}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, HistoryDetailAction.delete),
          style: withStandardRadius(TextButton.styleFrom(foregroundColor: Colors.red)),
          child: Text(s.deleteEntry),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, HistoryDetailAction.closed),
          style: withStandardRadius(TextButton.styleFrom()),
          child: Text(s.close),
        ),
        FilledButton.icon(
          style: withStandardRadius(FilledButton.styleFrom()),
          icon: const Icon(Icons.replay, size: 18),
          label: Text(s.restoreButton),
          onPressed: () => Navigator.pop(context, HistoryDetailAction.restore),
        ),
      ],
    ),
  );
}