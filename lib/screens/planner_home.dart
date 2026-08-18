import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';
import '../../strings.dart';
import '../../history_store.dart';
import '../../constants.dart';
import '../../logic/task_rules.dart';
import '../../widgets/task_card.dart';
import '../../dialogs/add_task_dialog.dart';
import '../../dialogs/history_detail_dialog.dart';
import '../../dialogs/confirm_delete_dialog.dart';
import 'package:flutter/gestures.dart';
import '../constants.dart';
import '../services/notification_service.dart';
import '../task_store.dart';
import '../dialogs/task_detail_dialog.dart';
import '../widgets/canvas_background.dart';

class PlannerHome extends StatefulWidget {
  final bool isDark;
  final bool isEnglish;
  final VoidCallback onToggleDark;
  final VoidCallback onToggleLanguage;


  const PlannerHome({
    super.key,
    required this.isDark,
    required this.isEnglish,
    required this.onToggleDark,
    required this.onToggleLanguage,
  });

  @override
  State<PlannerHome> createState() => _PlannerHomeState();
}

class _PlannerHomeState extends State<PlannerHome> {
  DateTime _selectedDate = DateTime.now();
  final List<Task> _tasks = [];
  List<HistoryEntry> _history = [];
  int _colorCounter = 0;
  late Timer _refreshTimer;
  final GlobalKey _viewportKey = GlobalKey();
  double _scrollX = 0;
  double _scrollY = 0;
  Timer? _autoScrollTimer;
  Offset? _lastDragGlobalPos;
  Task? _draggingTask;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
    _loadHistory();
    _loadTasks();
  }
  Future<void> _loadTasks() async {
    final loaded = await TaskStore.load();
    setState(() => _tasks.addAll(loaded));
    // Osiguraj da novi taskovi dobijaju boje posle onih učitanih, da se boje ne ponavljaju odmah
    if (loaded.isNotEmpty) {
      _colorCounter = loaded.length;
    }
  }

  void _saveTasks() {
    TaskStore.saveAll(_tasks);
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    _autoScrollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final loaded = await HistoryStore.load();
    setState(() => _history = loaded);
  }

  List<Task> _tasksForDate(DateTime day) {
    return _tasks.where((t) => t.isVisibleOn(day)).toList();
  }

  List<Task> get _tasksForSelectedDay => _tasksForDate(_selectedDate);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _deleteTask(Task task) {
    NotificationService.cancelForTask(task);
    if (task.isDone) {
      final entry = HistoryEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: task.title,
        description: task.description,
        dateAdded: task.date,
        createdAt: task.createdAt,
        finishedAt: DateTime.now(),
      );
      setState(() {
        _history.add(entry);
        _tasks.remove(task);
      });
      HistoryStore.add(entry);
    } else {
      setState(() => _tasks.remove(task));
    }
    _saveTasks();
  }
  void _updateTaskPosition(Task task, Offset delta) {
    setState(() {
      task.posX = (task.posX + delta.dx).clamp(0.0, canvasWidth - task.width);
      task.posY = (task.posY + delta.dy).clamp(0.0, canvasHeight - task.height);
    });
    _saveTasks();
  }

  void _updateTaskSize(Task task, Offset delta) {
    setState(() {
      task.width = (task.width + delta.dx).clamp(minCardWidth, maxCardWidth);
      task.height = (task.height + delta.dy).clamp(minCardHeight, maxCardHeight);
    });
    _saveTasks();
  }

  Offset _scrollBy(double dx, double dy) {
    final renderBox = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return Offset.zero;
    final viewport = renderBox.size;
    final maxX = (canvasWidth - viewport.width).clamp(0.0, double.infinity);
    final maxY = (canvasHeight - viewport.height).clamp(0.0, double.infinity);

    final oldX = _scrollX;
    final oldY = _scrollY;
    final newX = (_scrollX + dx).clamp(0.0, maxX);
    final newY = (_scrollY + dy).clamp(0.0, maxY);

    setState(() {
      _scrollX = newX;
      _scrollY = newY;
    });

    return Offset(newX - oldX, newY - oldY);
  }

  void _onCardDragStart(Task task) {
    _draggingTask = task;
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (_lastDragGlobalPos != null && _draggingTask != null) {
        _autoScrollTick(_lastDragGlobalPos!);
      }
    });
  }

  void _onCardDragEnd() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _draggingTask = null;
    _lastDragGlobalPos = null;
  }

  void _autoScrollTick(Offset globalPosition) {
    final renderBox = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || _draggingTask == null) return;
    final size = renderBox.size;
    final local = renderBox.globalToLocal(globalPosition);
    const edgeZone = 70.0;
    const step = 4.0;

    double dx = 0, dy = 0;
    if (local.dy >= 0 && local.dy < edgeZone) dy = -step;
    if (local.dy > size.height - edgeZone && local.dy <= size.height) dy = step;
    if (local.dx >= 0 && local.dx < edgeZone) dx = -step;
    if (local.dx > size.width - edgeZone && local.dx <= size.width) dx = step;

    if (dx == 0 && dy == 0) return;

    final applied = _scrollBy(dx, dy);
    if (applied != Offset.zero) {
      final task = _draggingTask!;
      setState(() {
        task.posX = (task.posX + applied.dx).clamp(0.0, canvasWidth - cardWidth);
        task.posY = (task.posY + applied.dy).clamp(0.0, canvasHeight - cardHeight);
      });
    }
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      _scrollBy(event.scrollDelta.dx, event.scrollDelta.dy);
    }
  }

  void _toggleTaskDone(Task task) {
    setState(() => task.isDone = !task.isDone);
    if (task.isDone) {
      NotificationService.cancelForTask(task);
    } else {
      NotificationService.scheduleForTask(task);
    }
    _saveTasks();
  }

  Future<void> _openAddTaskDialog(
      Strings s, {
        String? initialTitle,
        String? initialDescription,
        DateTime? initialDate,
      }) async {
    final taskDate = initialDate ?? _selectedDate;
    final draft = await showAddTaskDialog(
      context,
      s,
      initialTitle: initialTitle,
      initialDescription: initialDescription,
    );
    if (draft == null) return;

    final existingCount = _tasksForDate(taskDate).length;
    final col = existingCount % 4;
    final row = existingCount ~/ 4;

    final newTask = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: draft.title,
      description: draft.description,
      date: taskDate,
      createdAt: DateTime.now(),
      colorIndex: _colorCounter++,
      durationDays: draft.durationDays,
      posX: 20 + col * (cardWidth + cardSpacing),
      posY: 20 + row * (cardHeight + cardSpacing),
      useStandardReminder: draft.useStandardReminder,
      standardReminderMinutes: draft.standardReminderMinutes,
      customReminders: draft.customReminders,
    );

    setState(() => _tasks.add(newTask));
    NotificationService.scheduleForTask(newTask);
    _saveTasks();
  }

  Future<void> _openHistoryDetail(HistoryEntry entry, Strings s) async {
    final action = await showHistoryDetailDialog(context, entry, s);
    if (action == HistoryDetailAction.restore) {
      _openAddTaskDialog(
        s,
        initialTitle: entry.title,
        initialDescription: entry.description,
        initialDate: DateTime.now(),
      );
    } else if (action == HistoryDetailAction.delete) {
      setState(() => _history.removeWhere((e) => e.id == entry.id));
      await HistoryStore.deleteById(entry.id);
    }
  }

  Future<void> _confirmDeleteHistory(Strings s) async {
    final confirmed = await showConfirmDeleteHistoryDialog(context, s);
    if (confirmed) {
      await HistoryStore.clear();
      setState(() => _history.clear());
    }
  }

  Widget _historyButton(HistoryEntry entry, Strings s) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _openHistoryDetail(entry, s),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.4),
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.finishedLabel} ${DateFormat('dd-MM HH:mm').format(entry.finishedAt)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildHistoryWidgets(Strings s) {
    final sorted = List<HistoryEntry>.from(_history)
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));

    final widgets = <Widget>[];
    DateTime? lastDate;
    for (final entry in sorted) {
      final entryDateOnly = DateTime(entry.dateAdded.year, entry.dateAdded.month, entry.dateAdded.day);
      if (lastDate == null || !isSameDay(lastDate, entryDateOnly)) {
        widgets.add(
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceVariant,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              DateFormat('dd-MM-yyyy').format(entryDateOnly),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        );
        lastDate = entryDateOnly;
      }
      widgets.add(_historyButton(entry, s));
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings(widget.isEnglish);
    final dayLabel = DateFormat('EEEE, MMM d', widget.isEnglish ? 'en' : 'sr_Latn')
        .format(_selectedDate);
    final tasks = _tasksForSelectedDay;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.appTitle),
        actions: [
          IconButton(
            iconSize: 26,
            icon: const Icon(Icons.bug_report),
            tooltip: 'Test notifikacija',
            onPressed: () => NotificationService.sendTestNotification(),
          ),
          TextButton(
            onPressed: widget.onToggleLanguage,
            child: Text(
              widget.isEnglish ? 'SR' : 'EN',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: widget.isDark ? const Color(0xFF69F0AE) : null,
              ),
            ),
          ),
          IconButton(
            iconSize: 30,
            icon: Icon(
              widget.isDark ? Icons.light_mode : Icons.dark_mode,
              color: widget.isDark ? const Color(0xFF69F0AE) : null,
            ),
            onPressed: widget.onToggleDark,
          ),
          IconButton(
            iconSize: 34,
            icon: const Icon(Icons.calendar_month),
            onPressed: _pickDate,
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        width: 460,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(s.historyTitle, style: Theme.of(context).textTheme.titleLarge),
              ),
              const Divider(height: 1),
              Expanded(
                child: _history.isEmpty
                    ? Center(child: Text(s.noHistoryYet))
                    : ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: _buildHistoryWidgets(s),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _history.isEmpty ? null : () => _confirmDeleteHistory(s),
                    style: withStandardRadius(TextButton.styleFrom()),
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    label: Text(s.deleteHistoryButton, style: const TextStyle(color: Colors.red)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              dayLabel,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text(s.noTasksForDay))
                : Container(
              key: _viewportKey,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewportW = constraints.maxWidth;
                  final viewportH = constraints.maxHeight;
                  final maxScrollX = (canvasWidth - viewportW).clamp(0.0, double.infinity);
                  final maxScrollY = (canvasHeight - viewportH).clamp(0.0, double.infinity);

                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CanvasBackground(
                          isDark: widget.isDark,
                          scrollX: _scrollX,
                          scrollY: _scrollY,
                        ),
                      ),
                      Positioned.fill(
                        child: ClipRect(
                          child: Listener(
                            onPointerSignal: _handlePointerSignal,
                            behavior: HitTestBehavior.opaque,
                            child: Stack(
                              children: tasks.map((task) {
                                return Positioned(
                                  left: task.posX - _scrollX,
                                  top: task.posY - _scrollY,
                                  child: SizedBox(
                                    width: task.width,
                                    height: task.height,
                                    child: TaskCard(
                                      task: task,
                                      color: cardColors[task.colorIndex % cardColors.length],
                                      nextReminder: task.nextStandardReminder(),
                                      isLate: task.isLateOn(_selectedDate),
                                      s: s,
                                      onToggleDone: () => _toggleTaskDone(task),
                                      onDelete: () => _deleteTask(task),
                                      onDragStart: () => _onCardDragStart(task),
                                      onDragEnd: _onCardDragEnd,
                                      onDragUpdate: (delta, globalPos) {
                                        _updateTaskPosition(task, delta);
                                        _lastDragGlobalPos = globalPos;
                                      },
                                      onOpenDetails: () => showTaskDetailDialog(
                                        context,
                                        task,
                                        s,
                                        task.isDone
                                            ? Colors.grey.shade400
                                            : cardColors[task.colorIndex % cardColors.length],
                                      ),
                                      isDark: widget.isDark,
                                      onResizeUpdate: (delta) => _updateTaskSize(task, delta),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      if (maxScrollY > 0)
                        Positioned(
                          top: 0,
                          right: 0,
                          bottom: 12,
                          width: 12,
                          child: _ScrollThumb(
                            axis: Axis.vertical,
                            viewportExtent: viewportH,
                            contentExtent: canvasHeight,
                            offset: _scrollY,
                            onDrag: (delta) => _scrollBy(0, delta),
                          ),
                        ),
                      if (maxScrollX > 0)
                        Positioned(
                          left: 0,
                          right: 12,
                          bottom: 0,
                          height: 12,
                          child: _ScrollThumb(
                            axis: Axis.horizontal,
                            viewportExtent: viewportW,
                            contentExtent: canvasWidth,
                            offset: _scrollX,
                            onDrag: (delta) => _scrollBy(delta, 0),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _openAddTaskDialog(s),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }
}

class _ScrollThumb extends StatelessWidget {
  final Axis axis;
  final double viewportExtent;
  final double contentExtent;
  final double offset;
  final void Function(double delta) onDrag;

  const _ScrollThumb({
    required this.axis,
    required this.viewportExtent,
    required this.contentExtent,
    required this.offset,
    required this.onDrag,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = (viewportExtent / contentExtent).clamp(0.05, 1.0);
    final thumbExtent = (viewportExtent * ratio).clamp(24.0, viewportExtent);
    final maxOffset = (contentExtent - viewportExtent).clamp(0.0, double.infinity);
    final thumbPosition =
    maxOffset > 0 ? (offset / maxOffset) * (viewportExtent - thumbExtent) : 0.0;

    final handle = GestureDetector(
      onPanUpdate: (details) {
        final screenDelta = axis == Axis.vertical ? details.delta.dy : details.delta.dx;
        onDrag(screenDelta / ratio);
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );

    return Container(
      color: Colors.black12,
      child: axis == Axis.vertical
          ? Stack(children: [
        Positioned(top: thumbPosition, left: 0, right: 0, height: thumbExtent, child: handle),
      ])
          : Stack(children: [
        Positioned(left: thumbPosition, top: 0, bottom: 0, width: thumbExtent, child: handle),
      ]),
    );
  }
}