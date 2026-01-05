import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_item.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/swipe_background.dart';

/// หน้าจอแสดงรายการ Task พร้อม Dismissible (Part 3)
class DismissibleTaskScreen extends StatefulWidget {
  const DismissibleTaskScreen({super.key});

  @override
  State<DismissibleTaskScreen> createState() => _DismissibleTaskScreenState();
}

class _DismissibleTaskScreenState extends State<DismissibleTaskScreen> {
  // รายการ Task ทั้งหมด
  final List<Task> _tasks = [
    Task.create(title: 'เรียนรู้ ListView', description: 'Part 1'),
    Task.create(title: 'เข้าใจ Key', description: 'Part 2'),
    Task.create(title: 'ใช้ Dismissible', description: 'Part 3'),
    Task.create(title: 'Drag and Drop', description: 'Part 4'),
  ];

  // เก็บ task ที่ถูกลบล่าสุด (สำหรับ Undo)
  Task? _lastDeletedTask;
  int? _lastDeletedIndex;

  // เพิ่ม Task ใหม่
  void _addTask(Task task) {
    setState(() {
      _tasks.insert(0, task);
    });
  }

  // Toggle สถานะ completed
  void _toggleTask(int index, bool? value) {
    if (value == null) return;
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isCompleted: value);
    });
  }

  // ลบ Task
  void _deleteTask(int index) {
    setState(() {
      _lastDeletedTask = _tasks[index];
      _lastDeletedIndex = index;
      _tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.delete, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text('ลบ "${_lastDeletedTask!.title}" แล้ว'),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: _undoDelete,
        ),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Undo การลบ
  void _undoDelete() {
    if (_lastDeletedTask != null && _lastDeletedIndex != null) {
      setState(() {
        _tasks.insert(_lastDeletedIndex!, _lastDeletedTask!);
        _lastDeletedTask = null;
        _lastDeletedIndex = null;
      });
    }
  }

  // แสดง Dialog ยืนยันการลบ
  Future<bool> _confirmDelete(Task task) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.delete_forever, color: Colors.red, size: 48),
            title: const Text('ยืนยันการลบ'),
            content: Text('คุณต้องการลบ "${task.title}" หรือไม่?'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('ยกเลิก'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: const Text('ลบ'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // แสดง Dialog เพิ่ม Task
  Future<void> _showAddTaskDialog() async {
    final task = await showDialog<Task>(
      context: context,
      builder: (context) => const AddTaskDialog(),
    );

    if (task != null) {
      _addTask(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👆 Part 3: Dismissible'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${_tasks.length} tasks',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Instruction Card
          Card(
            margin: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '👆 วิธีใช้งาน:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('• ปัดขวา → เพื่อ Toggle Complete'),
                        Text('• ปัดซ้าย ← เพื่อลบ (มี Confirmation)'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Task List
          Expanded(
            child: _tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'ไม่มี Task คงค้าง!',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];

                      return Dismissible(
                        // ⭐ Key สำคัญมากสำหรับ Dismissible
                        key: ValueKey(task.id),

                        // Background: Swipe ขวา → Toggle Complete
                        background: SwipeBackground(
                          color: Colors.green,
                          icon: task.isCompleted
                              ? Icons.replay
                              : Icons.check_circle,
                          label: task.isCompleted ? 'ยกเลิก' : 'เสร็จแล้ว',
                          alignment: Alignment.centerLeft,
                        ),

                        // Secondary Background: Swipe ซ้าย ← Delete
                        secondaryBackground: const SwipeBackground(
                          color: Colors.red,
                          icon: Icons.delete_forever,
                          label: 'ลบ',
                          alignment: Alignment.centerRight,
                        ),

                        // Confirm before dismiss
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            // Toggle Complete - ไม่ต้อง dismiss จริง
                            _toggleTask(index, !task.isCompleted);
                            return false;
                          }
                          // Delete - ถามยืนยันก่อน
                          return await _confirmDelete(task);
                        },

                        // เมื่อ dismiss สำเร็จ
                        onDismissed: (direction) {
                          _deleteTask(index);
                        },

                        child: TaskItem(
                          key: ValueKey('item_${task.id}'),
                          task: task,
                          onToggle: (value) => _toggleTask(index, value),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่ม Task'),
      ),
    );
  }
}
