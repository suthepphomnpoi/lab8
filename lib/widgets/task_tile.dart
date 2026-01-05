import 'package:flutter/material.dart';
import '../models/task.dart';

/// Advanced TaskTile Widget สำหรับ Part 5
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggleComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final int index;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onEdit,
    required this.onDelete,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOverdue = task.dueDate != null &&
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
        onTap: onEdit,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            children: [
              // Drag Handle
              ReorderableDragStartListener(
                index: index,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.drag_indicator,
                    color: Colors.grey.shade400,
                  ),
                ),
              ),

              // Checkbox
              _buildCheckbox(context),

              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row
                    Row(
                      children: [
                        Expanded(child: _buildTitle()),
                        _buildPriorityBadge(),
                      ],
                    ),

                    // Description
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _buildDescription(),
                    ],

                    // Meta Row (Category + Due Date)
                    const SizedBox(height: 8),
                    _buildMetaRow(context, isOverdue),
                  ],
                ),
              ),

              // Delete Button
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.close, size: 20),
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckbox(BuildContext context) {
    return InkWell(
      onTap: onToggleComplete,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: task.isCompleted ? task.priority.color : Colors.transparent,
          border: Border.all(
            color: task.priority.color,
            width: 2,
          ),
        ),
        child: task.isCompleted
            ? const Icon(
                Icons.check,
                size: 18,
                color: Colors.white,
              )
            : null,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      task.title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        color: task.isCompleted ? Colors.grey : null,
      ),
    );
  }

  Widget _buildDescription() {
    return Text(
      task.description,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 13,
      ),
    );
  }

  Widget _buildPriorityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: task.priority.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            task.priority.icon,
            size: 12,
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
    );
  }

  Widget _buildMetaRow(BuildContext context, bool isOverdue) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        // Category Chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: task.category.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                task.category.icon,
                size: 12,
                color: task.category.color,
              ),
              const SizedBox(width: 4),
              Text(
                task.category.name,
                style: TextStyle(
                  fontSize: 11,
                  color: task.category.color,
                ),
              ),
            ],
          ),
        ),

        // Due Date
        if (task.dueDate != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isOverdue
                  ? Colors.red.withOpacity(0.1)
                  : Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOverdue ? Icons.warning : Icons.calendar_today,
                  size: 12,
                  color: isOverdue ? Colors.red : Colors.blue,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDate(task.dueDate!),
                  style: TextStyle(
                    fontSize: 11,
                    color: isOverdue ? Colors.red : Colors.blue,
                    fontWeight: isOverdue ? FontWeight.bold : null,
                  ),
                ),
              ],
            ),
          ),
      ],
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
    if (difference < -1) return 'เกินกำหนด ${-difference} วัน';
    if (difference <= 7) return 'อีก $difference วัน';

    return '${date.day}/${date.month}/${date.year}';
  }
}
