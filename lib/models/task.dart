import 'package:flutter/material.dart';

/// Priority enum สำหรับระดับความสำคัญของ Task
enum Priority { high, medium, low }

/// Extension สำหรับ Priority UI
extension PriorityExtension on Priority {
  String get label {
    switch (this) {
      case Priority.high:
        return 'สูง';
      case Priority.medium:
        return 'กลาง';
      case Priority.low:
        return 'ต่ำ';
    }
  }

  Color get color {
    switch (this) {
      case Priority.high:
        return Colors.red;
      case Priority.medium:
        return Colors.orange;
      case Priority.low:
        return Colors.green;
    }
  }

  IconData get icon {
    switch (this) {
      case Priority.high:
        return Icons.keyboard_arrow_up;
      case Priority.medium:
        return Icons.remove;
      case Priority.low:
        return Icons.keyboard_arrow_down;
    }
  }
}

/// Category class สำหรับจัดกลุ่ม Task
class Category {
  final String id;
  final String name;
  final Color color;
  final IconData icon;

  const Category({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
  });

  // Default categories
  static const Category work = Category(
    id: 'work',
    name: 'งาน',
    color: Colors.blue,
    icon: Icons.work,
  );

  static const Category personal = Category(
    id: 'personal',
    name: 'ส่วนตัว',
    color: Colors.purple,
    icon: Icons.person,
  );

  static const Category study = Category(
    id: 'study',
    name: 'การเรียน',
    color: Colors.teal,
    icon: Icons.school,
  );

  static const Category shopping = Category(
    id: 'shopping',
    name: 'ซื้อของ',
    color: Colors.pink,
    icon: Icons.shopping_cart,
  );

  static const Category other = Category(
    id: 'other',
    name: 'อื่นๆ',
    color: Colors.grey,
    icon: Icons.more_horiz,
  );

  static List<Category> get all => [work, personal, study, shopping, other];

  static Category fromId(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => other,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id};
  }
}

/// Task Model สำหรับเก็บข้อมูลแต่ละ Task
class Task {
  final String id;
  String title;
  String description;
  Priority priority;
  bool isCompleted;
  final DateTime createdAt;
  DateTime? dueDate;
  Category category;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.isCompleted = false,
    DateTime? createdAt,
    this.dueDate,
    Category? category,
  })  : createdAt = createdAt ?? DateTime.now(),
        category = category ?? Category.other;

  /// Factory constructor สำหรับสร้าง Task ใหม่พร้อม ID อัตโนมัติ
  factory Task.create({
    required String title,
    String description = '',
    Priority priority = Priority.medium,
    DateTime? dueDate,
    Category? category,
  }) {
    return Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate,
      category: category,
    );
  }

  /// สร้าง copy ของ Task พร้อมแก้ไขบางค่า
  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    bool? isCompleted,
    DateTime? dueDate,
    Category? category,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      category: category ?? this.category,
    );
  }

  /// Convert Task to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority.index,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'categoryId': category.id,
    };
  }

  /// Create Task from JSON
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      priority: Priority.values[json['priority'] ?? 1],
      isCompleted: json['isCompleted'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      category: Category.fromId(json['categoryId'] ?? 'other'),
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, isCompleted: $isCompleted)';
  }
}
