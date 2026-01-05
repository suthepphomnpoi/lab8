import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/add_task_dialog.dart';

/// หน้าจอแสดงรายการ Task พร้อม ReorderableListView (Part 4)
class ReorderableTaskScreen extends StatefulWidget {
  const ReorderableTaskScreen({super.key});

  @override
  State<ReorderableTaskScreen> createState() => _ReorderableTaskScreenState();
}

class _ReorderableTaskScreenState extends State<ReorderableTaskScreen> {
  // รายการ Task ทั้งหมด
  final List<Task> _tasks = [
    Task.create(
      title: '🏆 Priority 1',
      description: 'งานสำคัญที่สุด',
      priority: Priority.high,
    ),
    Task.create(
      title: '🥈 Priority 2',
      description: 'งานสำคัญรองลงมา',
      priority: Priority.high,
    ),
    Task.create(
      title: '🥉 Priority 3',
      description: 'งานทั่วไป',
      priority: Priority.medium,
    ),
    Task.create(
      title: '📋 Priority 4',
      description: 'งานรอดำเนินการ',
      priority: Priority.low,
    ),
  ];

  // เพิ่ม Task ใหม่
  void _addTask(Task task) {
    setState(() {
      _tasks.insert(0, task);
    });
  }

  // Toggle สถานะ completed
  void _toggleTask(int index) {
    setState(() {
      _tasks[index] = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
    });
  }

  // ลบ Task
  void _deleteTask(int index) {
    final task = _tasks[index];
    setState(() {
      _tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบ "${task.title}" แล้ว'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Reorder callback
  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      // ⚠️ สำคัญ: ปรับ newIndex เมื่อย้ายลง
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final task = _tasks.removeAt(oldIndex);
      _tasks.insert(newIndex, task);
    });
  }

  // Decoration ขณะลาก
  Widget _proxyDecorator(
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double scale = lerpDouble(1.0, 1.05, animation.value)!;
        final double elevation = lerpDouble(0, 8, animation.value)!;
        return Transform.scale(
          scale: scale,
          child: Material(
            elevation: elevation,
            borderRadius: BorderRadius.circular(12),
            shadowColor: Colors.black26,
            child: child,
          ),
        );
      },
      child: child,
    );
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
        title: const Text('🔀 Part 4: Drag & Drop'),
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
                  Icon(Icons.info_outline, color: Colors.purple),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🔀 วิธีใช้งาน:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('• กดค้างที่ไอคอน ≡ ด้านซ้ายแล้วลากเพื่อจัดลำดับ'),
                        Text('• ปล่อยเพื่อวาง Task ในตำแหน่งใหม่'),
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
                        Icon(Icons.list_alt,
                            size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'ไม่มี Task',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    buildDefaultDragHandles: false,
                    itemCount: _tasks.length,
                    onReorder: _onReorder,
                    proxyDecorator: _proxyDecorator,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];

                      return Card(
                        // ⭐ Key ต้องอยู่ที่ root widget
                        key: ValueKey(task.id),
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: task.priority.color.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          // Custom Drag Handle ด้านซ้าย
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ReorderableDragStartListener(
                                index: index,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.drag_indicator,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              CircleAvatar(
                                backgroundColor: task.priority.color,
                                radius: 18,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted ? Colors.grey : null,
                            ),
                          ),
                          subtitle: Text(
                            task.description,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Priority Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: task.priority.color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      task.priority.icon,
                                      size: 14,
                                      color: task.priority.color,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      task.priority.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: task.priority.color,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Actions
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'toggle') {
                                    _toggleTask(index);
                                  } else if (value == 'delete') {
                                    _deleteTask(index);
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'toggle',
                                    child: Row(
                                      children: [
                                        Icon(
                                          task.isCompleted
                                              ? Icons.replay
                                              : Icons.check_circle,
                                          color: Colors.green,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          task.isCompleted
                                              ? 'ยกเลิก'
                                              : 'เสร็จแล้ว',
                                        ),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, color: Colors.red),
                                        SizedBox(width: 8),
                                        Text('ลบ'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
