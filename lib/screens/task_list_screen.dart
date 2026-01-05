import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_item.dart';
import '../widgets/add_task_dialog.dart';

/// หน้าจอแสดงรายการ Task แบบพื้นฐาน (Part 1)
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  // รายการ Task ทั้งหมด
  final List<Task> _tasks = [
    // ข้อมูลตัวอย่างเริ่มต้น
    Task.create(title: 'เรียนรู้ Flutter', description: 'ศึกษา Widget พื้นฐาน'),
    Task.create(title: 'ทำ Lab ListView', description: 'ทำตาม Part 1'),
    Task.create(title: 'อ่านเอกสาร'),
  ];

  // เพิ่ม Task ใหม่
  void _addTask(Task task) {
    setState(() {
      _tasks.insert(0, task); // เพิ่มด้านบนสุด
    });
  }

  // Toggle สถานะ completed
  void _toggleTask(int index, bool? value) {
    if (value == null) return;
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isCompleted: value);
    });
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
        title: const Text('📋 Part 1: ListView'),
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
      body: _tasks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_outlined,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'ยังไม่มี Task',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'กดปุ่ม + เพื่อเพิ่ม Task ใหม่',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            )
          // ⭐ นี่คือ ListView.builder ที่เราใช้
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                // ⚠️ Part 1: ยังไม่มี Key - จะเพิ่มใน Part 2
                return TaskItem(
                  task: task,
                  onToggle: (value) => _toggleTask(index, value),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('เพิ่ม Task'),
      ),
    );
  }
}
