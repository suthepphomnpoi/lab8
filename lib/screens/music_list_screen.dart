import 'dart:ui';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/song.dart';
import '../services/storage_service.dart';

/// หน้าจอหลัก Spotify-Style Music Favorite List
class MusicListScreen extends StatefulWidget {
  const MusicListScreen({super.key});

  @override
  State<MusicListScreen> createState() => _MusicListScreenState();
}

class _MusicListScreenState extends State<MusicListScreen> {
  List<Song> _songs = [];
  bool _isLoading = true;
  StorageService? _storage;

  // เก็บ image base64 แยกจาก song เพื่อไม่ให้เกิน storage quota
  final Map<String, Uint8List> _imageCache = {};

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    _storage = await StorageService.getInstance();
    final songs = await _storage!.loadSongs();

    if (songs.isEmpty) {
      songs.addAll([
        Song(
          id: '1',
          title: 'Blinding Lights',
          artist: 'The Weeknd',
          album: 'After Hours',
          imageUrl: 'assets/images/song1.png',
          isFavorite: true,
        ),
        Song(
          id: '2',
          title: 'Shape of You',
          artist: 'Ed Sheeran',
          album: '÷ (Divide)',
          imageUrl: 'assets/images/song2.png',
        ),
      ]);
    }

    setState(() {
      _songs = songs;
      _isLoading = false;
    });
  }

  Future<void> _saveSongs() async {
    // บันทึกเฉพาะข้อมูลที่ไม่ใช่ base64
    final songsToSave = _songs.map((s) {
      if (s.imageUrl?.startsWith('data:image') == true) {
        return s.copyWith(imageUrl: null); // ไม่เก็บ base64 ใน storage
      }
      return s;
    }).toList();
    await _storage?.saveSongs(songsToSave);
  }

  void _toggleFavorite(int index) {
    setState(() {
      _songs[index] = _songs[index].copyWith(isFavorite: !_songs[index].isFavorite);
    });
    _saveSongs();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _songs[index].isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Text(_songs[index].isFavorite ? 'เพิ่มในรายการโปรด' : 'ลบออกจากรายการโปรด'),
          ],
        ),
        backgroundColor: const Color(0xFF1DB954),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _deleteSong(int index) {
    final song = _songs[index];
    _imageCache.remove(song.id);
    setState(() {
      _songs.removeAt(index);
    });
    _saveSongs();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบ "${song.title}" แล้ว'),
        backgroundColor: Colors.red.shade700,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _songs.insert(index, song);
            });
            _saveSongs();
          },
        ),
      ),
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final song = _songs.removeAt(oldIndex);
      _songs.insert(newIndex, song);
    });
    _saveSongs();
  }

  // อัพโหลดรูปภาพ (Web)
  Future<Uint8List?> _pickImage() async {
    final completer = html.FileUploadInputElement()..accept = 'image/*';
    completer.click();

    await completer.onChange.first;
    if (completer.files?.isEmpty ?? true) return null;

    final file = completer.files!.first;
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);
    await reader.onLoad.first;

    return Uint8List.fromList(reader.result as List<int>);
  }

  void _showAddSongDialog() {
    final titleController = TextEditingController();
    final artistController = TextEditingController();
    Uint8List? uploadedImage;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF282828),
          title: const Text('เพิ่มเพลงใหม่', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // รูปปก
                GestureDetector(
                  onTap: () async {
                    final img = await _pickImage();
                    if (img != null) {
                      setDialogState(() => uploadedImage = img);
                    }
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1DB954),
                      borderRadius: BorderRadius.circular(12),
                      image: uploadedImage != null
                          ? DecorationImage(
                              image: MemoryImage(uploadedImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: uploadedImage == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, color: Colors.white, size: 40),
                              SizedBox(height: 4),
                              Text('เพิ่มรูปปก', style: TextStyle(color: Colors.white, fontSize: 12)),
                            ],
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('ชื่อเพลง'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: artistController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDecoration('ศิลปิน'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('ยกเลิก', style: TextStyle(color: Colors.grey.shade400)),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty && artistController.text.isNotEmpty) {
                  final newSong = Song.create(
                    title: titleController.text,
                    artist: artistController.text,
                  );
                  
                  // เก็บ image ใน cache
                  if (uploadedImage != null) {
                    _imageCache[newSong.id] = uploadedImage!;
                  }

                  setState(() {
                    _songs.insert(0, newSong);
                  });
                  _saveSongs();
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954)),
              child: const Text('เพิ่ม', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade400),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade600),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF1DB954)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.music_note, color: Color(0xFF1DB954), size: 28),
            SizedBox(width: 8),
            Text('My Playlist', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFF1DB954), borderRadius: BorderRadius.circular(20)),
            child: Text('${_songs.length} เพลง', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1DB954)))
          : _songs.isEmpty
              ? _buildEmptyState()
              : _buildSongList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSongDialog,
        backgroundColor: const Color(0xFF1DB954),
        icon: const Icon(Icons.add, color: Colors.black),
        label: const Text('เพิ่มเพลง', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.music_off, size: 80, color: Colors.grey.shade700),
          const SizedBox(height: 16),
          Text('ยังไม่มีเพลง', style: TextStyle(color: Colors.grey.shade500, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildSongList() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      buildDefaultDragHandles: false,
      itemCount: _songs.length,
      onReorder: _onReorder,
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final scale = lerpDouble(1.0, 1.03, animation.value)!;
            return Transform.scale(
              scale: scale,
              child: Material(
                color: Colors.transparent,
                elevation: lerpDouble(0, 12, animation.value)!,
                shadowColor: const Color(0xFF1DB954).withOpacity(0.4),
                borderRadius: BorderRadius.circular(16),
                child: child,
              ),
            );
          },
          child: child,
        );
      },
      itemBuilder: (context, index) => _buildSongTile(index),
    );
  }

  Widget _buildSongTile(int index) {
    final song = _songs[index];

    return Dismissible(
      key: ValueKey('dismiss_${song.id}'),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFF1DB954), borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, color: Colors.white, size: 32),
            SizedBox(width: 8),
            Text('Favorite', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(width: 8),
            Icon(Icons.delete, color: Colors.white, size: 32),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _toggleFavorite(index);
          return false;
        }
        return true;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          _deleteSong(index);
        }
      },
      child: Card(
        key: ValueKey(song.id),
        margin: const EdgeInsets.symmetric(vertical: 6),
        color: song.isFavorite ? const Color(0xFF1DB954).withOpacity(0.15) : const Color(0xFF282828),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: song.isFavorite ? const BorderSide(color: Color(0xFF1DB954), width: 1) : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // รูปปก
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _buildCoverImage(song),
              ),
              const SizedBox(width: 14),

              // ข้อมูลเพลง
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: TextStyle(
                        color: song.isFavorite ? const Color(0xFF1DB954) : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(song.artist, style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                  ],
                ),
              ),

              // Favorite Icon
              if (song.isFavorite)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.favorite, color: Color(0xFF1DB954), size: 22),
                ),

              // Drag Handle
              ReorderableDragStartListener(
                index: index,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.drag_handle, color: Colors.grey.shade500, size: 24),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoverImage(Song song) {
    // ถ้ามีรูปใน cache
    if (_imageCache.containsKey(song.id)) {
      return Image.memory(
        _imageCache[song.id]!,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
      );
    }

    // Asset image
    if (song.imageUrl?.startsWith('assets/') == true) {
      return Image.asset(
        song.imageUrl!,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildDefaultCover(),
      );
    }

    return _buildDefaultCover();
  }

  Widget _buildDefaultCover() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1DB954), Color(0xFF191414)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.music_note, color: Colors.white, size: 28),
    );
  }
}
