import 'package:flutter/material.dart';
import '../models/task.dart';

/// Dialog สำหรับเพิ่ม/แก้ไข Task แบบครบวงจร (Part 5)
class TaskDialog extends StatefulWidget {
  final String? initialTitle;
  final String? initialDescription;
  final Priority? initialPriority;
  final DateTime? initialDueDate;
  final Category? initialCategory;
  final bool isEditing;
  final Function(String title, String description, Priority priority,
      DateTime? dueDate, Category category) onSave;

  const TaskDialog({
    super.key,
    this.initialTitle,
    this.initialDescription,
    this.initialPriority,
    this.initialDueDate,
    this.initialCategory,
    this.isEditing = false,
    required this.onSave,
  });

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late Priority _priority;
  DateTime? _dueDate;
  late Category _category;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _descController =
        TextEditingController(text: widget.initialDescription ?? '');
    _priority = widget.initialPriority ?? Priority.medium;
    _dueDate = widget.initialDueDate;
    _category = widget.initialCategory ?? Category.other;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );

    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _clearDueDate() {
    setState(() {
      _dueDate = null;
    });
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาใส่ชื่อ Task'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    widget.onSave(
      title,
      _descController.text.trim(),
      _priority,
      _dueDate,
      _category,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            widget.isEditing ? Icons.edit : Icons.add_task,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(widget.isEditing ? 'แก้ไข Task' : 'เพิ่ม Task ใหม่'),
        ],
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Field
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'ชื่อ Task *',
                hintText: 'เช่น เรียน Flutter',
                prefixIcon: Icon(Icons.task_alt),
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Description Field
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'รายละเอียด (ไม่บังคับ)',
                hintText: 'เพิ่มรายละเอียด...',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Priority Dropdown
            DropdownButtonFormField<Priority>(
              value: _priority,
              decoration: const InputDecoration(
                labelText: 'ความสำคัญ',
                prefixIcon: Icon(Icons.flag),
                border: OutlineInputBorder(),
              ),
              items: Priority.values.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Row(
                    children: [
                      Icon(p.icon, color: p.color, size: 20),
                      const SizedBox(width: 8),
                      Text(p.label),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _priority = value!),
            ),
            const SizedBox(height: 16),

            // Category Dropdown
            DropdownButtonFormField<Category>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'หมวดหมู่',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: Category.all.map((c) {
                return DropdownMenuItem(
                  value: c,
                  child: Row(
                    children: [
                      Icon(c.icon, color: c.color, size: 20),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),

            // Due Date Picker
            Text(
              'กำหนดส่ง',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectDueDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      _dueDate != null
                          ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                          : 'เลือกวันที่',
                    ),
                  ),
                ),
                if (_dueDate != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _clearDueDate,
                    icon: const Icon(Icons.clear),
                    tooltip: 'ล้างวันที่',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ยกเลิก'),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: Icon(widget.isEditing ? Icons.save : Icons.add),
          label: Text(widget.isEditing ? 'บันทึก' : 'เพิ่ม'),
        ),
      ],
    );
  }
}
