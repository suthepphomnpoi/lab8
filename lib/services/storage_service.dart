import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song.dart';

/// Storage Service สำหรับบันทึกเพลง
class StorageService {
  static const String _songsKey = 'songs';
  static StorageService? _instance;
  static SharedPreferences? _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  Future<bool> saveSongs(List<Song> songs) async {
    try {
      final jsonList = songs.map((s) => s.toJson()).toList();
      final jsonString = jsonEncode(jsonList);
      return await _prefs!.setString(_songsKey, jsonString);
    } catch (e) {
      debugPrint('Error saving songs: $e');
      return false;
    }
  }

  Future<List<Song>> loadSongs() async {
    try {
      final jsonString = _prefs!.getString(_songsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Song.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error loading songs: $e');
      return [];
    }
  }
}
