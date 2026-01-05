import 'package:flutter/material.dart';
import 'task_list_screen.dart';
import 'key_demo_screen.dart';
import 'dismissible_task_screen.dart';
import 'reorderable_task_screen.dart';
import 'advanced_task_screen.dart';

/// หน้าแรกแสดงเมนูเลือก Part ต่างๆ ของ Lab
class HomeScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📚 Flutter Lab: ListView & Key'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            onPressed: onToggleTheme,
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDarkMode ? 'Light Mode' : 'Dark Mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Task Manager Project',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            'ListView & Key Mastery',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Parts List
            Text(
              '📋 บทปฏิบัติการ',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // Part 1
            _buildPartCard(
              context,
              partNumber: 1,
              title: 'พื้นฐาน ListView',
              description: 'เริ่มต้นสร้างรายการ Task ด้วย ListView.builder',
              icon: Icons.list,
              color: Colors.blue,
              tags: ['ListView.builder', 'ListTile', 'StatefulWidget'],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TaskListScreen()),
              ),
            ),

            // Part 2
            _buildPartCard(
              context,
              partNumber: 2,
              title: 'เข้าใจ Key',
              description: 'เรียนรู้ว่า Key คืออะไร ทำไมถึงสำคัญ',
              icon: Icons.key,
              color: Colors.orange,
              tags: ['ValueKey', 'ObjectKey', 'UniqueKey'],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KeyDemoScreen()),
              ),
            ),

            // Part 3
            _buildPartCard(
              context,
              partNumber: 3,
              title: 'Dismissible Widget',
              description: 'Swipe เพื่อลบและแก้ไข Task พร้อม Animation',
              icon: Icons.swipe,
              color: Colors.red,
              tags: ['Dismissible', 'SnackBar', 'Undo'],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DismissibleTaskScreen()),
              ),
            ),

            // Part 4
            _buildPartCard(
              context,
              partNumber: 4,
              title: 'Drag & Drop',
              description: 'จัดลำดับ Task ด้วย ReorderableListView',
              icon: Icons.drag_indicator,
              color: Colors.purple,
              tags: ['ReorderableListView', 'Drag Handle'],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReorderableTaskScreen()),
              ),
            ),

            // Part 5
            _buildPartCard(
              context,
              partNumber: 5,
              title: 'Advanced Task Manager',
              description: 'รวมทุกอย่าง พร้อม Filter, Search และ Persistence',
              icon: Icons.rocket_launch,
              color: Colors.teal,
              tags: ['Categories', 'Priority', 'Persistence', 'Search', 'Filter'],
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdvancedTaskScreen()),
              ),
              isAdvanced: true,
            ),

            const SizedBox(height: 32),
            
            // Features Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Part 5 ฟีเจอร์ครบ:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureRow(Icons.search, 'ค้นหา Task'),
                    _buildFeatureRow(Icons.filter_list, 'Filter ตาม Priority/Category'),
                    _buildFeatureRow(Icons.calendar_today, 'กำหนด Due Date'),
                    _buildFeatureRow(Icons.category, 'จัดหมวดหมู่ Category'),
                    _buildFeatureRow(Icons.dark_mode, 'Dark Mode Toggle'),
                    _buildFeatureRow(Icons.save, 'บันทึกข้อมูลอัตโนมัติ'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildPartCard(
    BuildContext context, {
    required int partNumber,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required List<String> tags,
    required VoidCallback onTap,
    bool isAdvanced = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isAdvanced ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isAdvanced ? BorderSide(color: color, width: 2) : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Part Number Badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: color, size: 24),
                    Text(
                      '$partNumber',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Part $partNumber: ',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (isAdvanced)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'FINAL',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: tags
                          .map((tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 11,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
