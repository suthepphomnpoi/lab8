import 'package:flutter/material.dart';
import '../models/task.dart';

/// Search Bar Widget
class TaskSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const TaskSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'ค้นหา Task...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: onClear,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

/// Filter Chips Widget
class FilterChips extends StatelessWidget {
  final Priority? selectedPriority;
  final Category? selectedCategory;
  final bool showCompleted;
  final ValueChanged<Priority?> onPriorityChanged;
  final ValueChanged<Category?> onCategoryChanged;
  final ValueChanged<bool> onShowCompletedChanged;

  const FilterChips({
    super.key,
    required this.selectedPriority,
    required this.selectedCategory,
    required this.showCompleted,
    required this.onPriorityChanged,
    required this.onCategoryChanged,
    required this.onShowCompletedChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Show Completed Toggle
          FilterChip(
            label: const Text('เสร็จแล้ว'),
            selected: showCompleted,
            onSelected: onShowCompletedChanged,
            avatar: Icon(
              showCompleted ? Icons.check_box : Icons.check_box_outline_blank,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),

          // Priority Chips
          ...Priority.values.map((p) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(p.label),
                  selected: selectedPriority == p,
                  onSelected: (selected) =>
                      onPriorityChanged(selected ? p : null),
                  avatar: Icon(p.icon, size: 16, color: p.color),
                  selectedColor: p.color.withOpacity(0.2),
                ),
              )),

          const VerticalDivider(),

          // Category Chips
          ...Category.all.map((c) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(c.name),
                  selected: selectedCategory?.id == c.id,
                  onSelected: (selected) =>
                      onCategoryChanged(selected ? c : null),
                  avatar: Icon(c.icon, size: 16, color: c.color),
                  selectedColor: c.color.withOpacity(0.2),
                ),
              )),
        ],
      ),
    );
  }
}
