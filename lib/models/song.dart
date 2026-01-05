import 'package:flutter/material.dart';

/// Song Model สำหรับเก็บข้อมูลเพลง
class Song {
  final String id;
  String title;
  String artist;
  String? album;
  String? imageUrl; // URL รูปปก
  bool isFavorite;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.imageUrl,
    this.isFavorite = false,
  });

  factory Song.create({
    required String title,
    required String artist,
    String? album,
    String? imageUrl,
  }) {
    return Song(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      artist: artist,
      album: album,
      imageUrl: imageUrl,
    );
  }

  Song copyWith({
    String? title,
    String? artist,
    String? album,
    String? imageUrl,
    bool? isFavorite,
  }) {
    return Song(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite,
    };
  }

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'],
      title: json['title'],
      artist: json['artist'],
      album: json['album'],
      imageUrl: json['imageUrl'],
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}

/// สีธีม Spotify
class SpotifyColors {
  static const Color black = Color(0xFF121212);
  static const Color darkGrey = Color(0xFF181818);
  static const Color grey = Color(0xFF282828);
  static const Color lightGrey = Color(0xFFB3B3B3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color green = Color(0xFF1DB954);
}
