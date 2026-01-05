import 'package:flutter/material.dart';

/// หน้าทดสอบแสดงความแตกต่างระหว่างใช้และไม่ใช้ Key (Part 2)
class KeyDemoScreen extends StatefulWidget {
  const KeyDemoScreen({super.key});

  @override
  State<KeyDemoScreen> createState() => _KeyDemoScreenState();
}

class _KeyDemoScreenState extends State<KeyDemoScreen> {
  List<String> _items = ['🍎 Apple', '🍌 Banana', '🍊 Orange', '🍇 Grape', '🍓 Strawberry'];
  bool _useKey = false;

  void _shuffle() {
    setState(() {
      _items = List.from(_items)..shuffle();
    });
  }

  void _removeFirst() {
    if (_items.isNotEmpty) {
      setState(() {
        _items = List.from(_items)..removeAt(0);
      });
    }
  }

  void _reset() {
    setState(() {
      _items = ['🍎 Apple', '🍌 Banana', '🍊 Orange', '🍇 Grape', '🍓 Strawberry'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔑 Part 2: Key Demo'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          // Toggle Switch
          Container(
            padding: const EdgeInsets.all(16),
            color: _useKey ? Colors.green.shade50 : Colors.red.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _useKey ? Icons.key : Icons.key_off,
                  color: _useKey ? Colors.green : Colors.red,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  _useKey ? '✅ ใช้ Key' : '❌ ไม่ใช้ Key',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _useKey ? Colors.green.shade700 : Colors.red.shade700,
                  ),
                ),
                const Spacer(),
                Switch.adaptive(
                  value: _useKey,
                  onChanged: (value) => setState(() => _useKey = value),
                  activeColor: Colors.green,
                ),
              ],
            ),
          ),

          // Instruction Card
          Card(
            margin: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🧪 วิธีทดสอบ:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('1. สังเกตว่าแต่ละ item มีสีพื้นหลังที่ random'),
                  const Text('2. กดปุ่ม "สลับ" แล้วสังเกตว่าสีตรงกับ item หรือไม่'),
                  const Text('3. เปิด Switch "ใช้ Key" แล้วลองอีกครั้ง'),
                  const SizedBox(height: 8),
                  Text(
                    _useKey
                        ? '✅ สี จะติดตามไปกับ item อย่างถูกต้อง'
                        : '❌ สี จะไม่ตรงกับ item เมื่อสลับตำแหน่ง',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _useKey ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return ColorfulTile(
                  // ⭐ Toggle ระหว่างใช้และไม่ใช้ Key
                  key: _useKey ? ValueKey(item) : null,
                  title: item,
                  index: index,
                );
              },
            ),
          ),

          // Control Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _shuffle,
                  icon: const Icon(Icons.shuffle),
                  label: const Text('สลับ'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _removeFirst,
                  icon: const Icon(Icons.remove_circle),
                  label: const Text('ลบแรก'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tile ที่มี StatefulWidget เก็บสีแบบสุ่ม
class ColorfulTile extends StatefulWidget {
  final String title;
  final int index;

  const ColorfulTile({
    super.key,
    required this.title,
    required this.index,
  });

  @override
  State<ColorfulTile> createState() => _ColorfulTileState();
}

class _ColorfulTileState extends State<ColorfulTile> {
  // 🎨 สีที่สุ่มตอน initState - เก็บใน State
  late Color _color;

  @override
  void initState() {
    super.initState();
    // สุ่มสีเมื่อสร้าง State ใหม่
    _color = Colors.primaries[DateTime.now().microsecond % Colors.primaries.length];
    debugPrint('initState: ${widget.title} -> $_color');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _color, width: 2),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              _color.withOpacity(0.1),
              _color.withOpacity(0.3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: _color,
            child: Text(
              '${widget.index + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            widget.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            'State Color: ${_color.value.toRadixString(16).toUpperCase()}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
          trailing: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }
}
