import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_dialog.dart';
import '../widgets/filter_widgets.dart';
import '../services/storage_service.dart';

/// Advanced Task Manager Screen (Part 5)
/// รวม ListView, Key, Dismissible, ReorderableListView พร้อม Search, Filter และ Persistence
class AdvancedTaskScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  const AdvancedTaskScreen({
    super.key,
    this.onToggleTheme,
    this.isDarkMode = false,
  });

  @override
  State<AdvancedTaskScreen> createState() => _AdvancedTaskScreenState();
}

class _AdvancedTaskScreenState extends State<AdvancedTaskScreen> {
  // Task List
  List<Task> _tasks = [];
  bool _isLoading = true;

  // Search & Filter
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Priority? _selectedPriority;
  Category? _selectedCategory;
  bool _showCompleted = true;

  // Undo
  Task? _lastDeletedTask;
  int? _lastDeletedIndex;

  // Storage
  StorageService? _storage;

  @override
  void initState() {
    super.initState();
    _initStorage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initStorage() async {
    _storage = await StorageService.getInstance();
    await _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _storage?.loadTasks() ?? [];
    if (tasks.isEmpty) {
      // สร้างข้อมูลตัวอย่าง
      tasks.addAll([
        Task.create(
          title: 'เรียนรู้ Flutter',
          description: 'ศึกษา Widget, State Management และ Navigation',
          priority: Priority.high,
          category: Category.study,
          dueDate: DateTime.now().add(const Duration(days: 3)),
        ),
        Task.create(
          title: 'ทำ Lab ListView & Key',
          description: 'Part 1-5 ของ Lab นี้',
          priority: Priority.high,
          category: Category.study,
          dueDate: DateTime.now().add(const Duration(days: 1)),
        ),
        Task.create(
          title: 'ซื้อของใช้',
          description: 'น้ำดื่ม, ขนม, ผลไม้',
          priority: Priority.medium,
          category: Category.shopping,
        ),
        Task.create(
          title: 'ออกกำลังกาย',
          description: 'วิ่ง 30 นาที',
          priority: Priority.low,
          category: Category.personal,
        ),
      ]);
    }

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  Future<void> _saveTasks() async {
    await _storage?.saveTasks(_tasks);
  }

  // Filtered Tasks
  List<Task> get _filteredTasks {
    return _tasks.where((task) {
      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!task.title.toLowerCase().contains(query) &&
            !task.description.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Filter by priority
      if (_selectedPriority != null && task.priority != _selectedPriority) {
        return false;
      }

      // Filter by category
      if (_selectedCategory != null &&
          task.category.id != _selectedCategory!.id) {
        return false;
      }

      // Filter by completion status
      if (!_showCompleted && task.isCompleted) {
        return false;
      }

      return true;
    }).toList();
  }

  // CRUD Operations
  void _addTask(Task task) {
    setState(() {
      _tasks.insert(0, task);
    });
    _saveTasks();
  }

  void _updateTask(int originalIndex, Task updatedTask) {
    setState(() {
      _tasks[originalIndex] = updatedTask;
    });
    _saveTasks();
  }

  void _toggleComplete(int filteredIndex) {
    final task = _filteredTasks[filteredIndex];
    final originalIndex = _tasks.indexWhere((t) => t.id == task.id);
    if (originalIndex != -1) {
      setState(() {
        _tasks[originalIndex] = task.copyWith(isCompleted: !task.isCompleted);
      });
      _saveTasks();
    }
  }

  void _deleteTask(int filteredIndex) {
    final task = _filteredTasks[filteredIndex];
    _deleteTaskById(task.id);
  }

  // ลบ Task โดยใช้ ID แทน index เพื่อป้องกัน error
  void _deleteTaskById(String taskId) {
    final originalIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (originalIndex != -1) {
      final task = _tasks[originalIndex];
      setState(() {
        _lastDeletedTask = task;
        _lastDeletedIndex = originalIndex;
        _tasks.removeAt(originalIndex);
      });
      _saveTasks();

      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.delete, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text('ลบ "${task.title}" แล้ว')),
            ],
          ),
          backgroundColor: Colors.red.shade700,
          action: SnackBarAction(
            label: 'Undo',
            textColor: Colors.white,
            onPressed: _undoDelete,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _undoDelete() {
    if (_lastDeletedTask != null && _lastDeletedIndex != null) {
      setState(() {
        _tasks.insert(_lastDeletedIndex!, _lastDeletedTask!);
        _lastDeletedTask = null;
        _lastDeletedIndex = null;
      });
      _saveTasks();
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    // Get the tasks in filtered view
    final filteredTasks = _filteredTasks;
    if (oldIndex >= filteredTasks.length || newIndex > filteredTasks.length) {
      return;
    }

    // Adjust newIndex for reorderable list behavior
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    // Get the task being moved
    final movedTask = filteredTasks[oldIndex];

    // Find original indices
    final originalOldIndex = _tasks.indexWhere((t) => t.id == movedTask.id);

    // Determine target position in original list
    int targetIndex;
    if (newIndex == 0) {
      // Moving to first position in filtered list
      // Find the first task in filtered list and insert before it
      if (filteredTasks.length > 1) {
        final firstFilteredTask = filteredTasks[1];
        targetIndex = _tasks.indexWhere((t) => t.id == firstFilteredTask.id);
        if (targetIndex > originalOldIndex) targetIndex--;
      } else {
        targetIndex = 0;
      }
    } else if (newIndex >= filteredTasks.length - 1) {
      // Moving to last position
      targetIndex = _tasks.length - 1;
    } else {
      // Moving to middle position
      final targetTask = filteredTasks[newIndex];
      targetIndex = _tasks.indexWhere((t) => t.id == targetTask.id);
      if (targetIndex > originalOldIndex) targetIndex--;
    }

    setState(() {
      final task = _tasks.removeAt(originalOldIndex);
      _tasks.insert(targetIndex.clamp(0, _tasks.length), task);
    });
    _saveTasks();
  }

  // Dialogs
  Future<void> _showAddTaskDialog() async {
    showDialog(
      context: context,
      builder: (context) => TaskDialog(
        onSave: (title, description, priority, dueDate, category) {
          _addTask(Task.create(
            title: title,
            description: description,
            priority: priority,
            dueDate: dueDate,
            category: category,
          ));
        },
      ),
    );
  }

  Future<void> _showEditTaskDialog(int filteredIndex) async {
    final task = _filteredTasks[filteredIndex];
    final originalIndex = _tasks.indexWhere((t) => t.id == task.id);

    showDialog(
      context: context,
      builder: (context) => TaskDialog(
        isEditing: true,
        initialTitle: task.title,
        initialDescription: task.description,
        initialPriority: task.priority,
        initialDueDate: task.dueDate,
        initialCategory: task.category,
        onSave: (title, description, priority, dueDate, category) {
          _updateTask(
            originalIndex,
            task.copyWith(
              title: title,
              description: description,
              priority: priority,
              dueDate: dueDate,
              category: category,
            ),
          );
        },
      ),
    );
  }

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
                onPressed: () => Navigator.pop(context, false),
                child: const Text('ยกเลิก'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('ลบ'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // ย้าย Task ขึ้น/ลง
  void _moveTask(int filteredIndex, int direction) {
    final task = _filteredTasks[filteredIndex];
    final originalIndex = _tasks.indexWhere((t) => t.id == task.id);
    final newIndex = originalIndex + direction;
    
    if (newIndex < 0 || newIndex >= _tasks.length) return;
    
    setState(() {
      final item = _tasks.removeAt(originalIndex);
      _tasks.insert(newIndex, item);
    });
    _saveTasks();
  }

  // สร้าง Task Card พร้อมปุ่มจัดลำดับ
  Widget _buildTaskCard(Task task, int index, int totalCount) {
    final isOverdue = task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now()) &&
        !task.isCompleted;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: task.isCompleted ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: task.isCompleted
              ? Colors.grey.withOpacity(0.3)
              : isOverdue
                  ? Colors.red.withOpacity(0.5)
                  : task.priority.color.withOpacity(0.3),
          width: isOverdue ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => _showEditTaskDialog(index),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Move Up/Down Buttons
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: index > 0 ? () => _moveTask(index, -1) : null,
                    child: Icon(
                      Icons.keyboard_arrow_up,
                      color: index > 0 ? Colors.grey.shade600 : Colors.grey.shade300,
                    ),
                  ),
                  InkWell(
                    onTap: index < totalCount - 1 ? () => _moveTask(index, 1) : null,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: index < totalCount - 1 ? Colors.grey.shade600 : Colors.grey.shade300,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),

              // Checkbox
              GestureDetector(
                onTap: () => _toggleComplete(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isCompleted ? task.priority.color : Colors.transparent,
                    border: Border.all(color: task.priority.color, width: 2),
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Priority
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              color: task.isCompleted ? Colors.grey : null,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: task.priority.color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(task.priority.icon, size: 12, color: task.priority.color),
                              const SizedBox(width: 2),
                              Text(
                                task.priority.label,
                                style: TextStyle(fontSize: 10, color: task.priority.color),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Description
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ],

                    // Category + Due Date
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: task.category.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(task.category.icon, size: 10, color: task.category.color),
                              const SizedBox(width: 4),
                              Text(task.category.name, style: TextStyle(fontSize: 10, color: task.category.color)),
                            ],
                          ),
                        ),
                        if (task.dueDate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isOverdue ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isOverdue ? Icons.warning : Icons.calendar_today,
                                  size: 10,
                                  color: isOverdue ? Colors.red : Colors.blue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatDate(task.dueDate!),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isOverdue ? Colors.red : Colors.blue,
                                    fontWeight: isOverdue ? FontWeight.bold : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Delete Button
              IconButton(
                onPressed: () async {
                  if (await _confirmDelete(task)) {
                    _deleteTaskById(task.id);
                  }
                },
                icon: const Icon(Icons.close, size: 20),
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    final difference = targetDate.difference(today).inDays;

    if (difference == 0) return 'วันนี้';
    if (difference == 1) return 'พรุ่งนี้';
    if (difference == -1) return 'เมื่อวาน';
    if (difference < -1) return 'เกิน ${-difference} วัน';
    if (difference <= 7) return 'อีก $difference วัน';

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Task Manager'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          // Dark Mode Toggle
          if (widget.onToggleTheme != null)
            IconButton(
              onPressed: widget.onToggleTheme,
              icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
              tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
            ),
          // Task Count
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${filteredTasks.length}/${_tasks.length}',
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TaskSearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    onClear: () {
                      setState(() {
                        _searchController.clear();
                        _searchQuery = '';
                      });
                    },
                  ),
                ),

                // Filter Chips
                FilterChips(
                  selectedPriority: _selectedPriority,
                  selectedCategory: _selectedCategory,
                  showCompleted: _showCompleted,
                  onPriorityChanged: (priority) {
                    setState(() {
                      _selectedPriority = priority;
                    });
                  },
                  onCategoryChanged: (category) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  onShowCompletedChanged: (value) {
                    setState(() {
                      _showCompleted = value;
                    });
                  },
                ),

                const SizedBox(height: 8),

                // Task List
                Expanded(
                  child: filteredTasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _searchQuery.isNotEmpty ||
                                        _selectedPriority != null ||
                                        _selectedCategory != null
                                    ? Icons.search_off
                                    : Icons.check_circle_outline,
                                size: 80,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isNotEmpty ||
                                        _selectedPriority != null ||
                                        _selectedCategory != null
                                    ? 'ไม่พบ Task ที่ตรงกับการค้นหา'
                                    : 'ไม่มี Task',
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
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];

                            return Dismissible(
                              key: ValueKey(task.id),
                              background: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 20),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text('เสร็จแล้ว', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              secondaryBackground: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('ลบ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                    SizedBox(width: 8),
                                    Icon(Icons.delete_forever, color: Colors.white),
                                  ],
                                ),
                              ),
                              confirmDismiss: (direction) async {
                                if (direction == DismissDirection.startToEnd) {
                                  // Toggle Complete
                                  _toggleComplete(index);
                                  return false;
                                } else {
                                  // Delete - ถามยืนยัน
                                  return await _confirmDelete(task);
                                }
                              },
                              onDismissed: (direction) {
                                if (direction == DismissDirection.endToStart) {
                                  _deleteTaskById(task.id);
                                }
                              },
                              child: _buildTaskCard(task, index, filteredTasks.length),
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
