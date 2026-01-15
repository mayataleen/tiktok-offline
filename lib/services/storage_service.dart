import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _likedVideosKey = 'liked_videos';
  static const String _savedVideosKey = 'saved_videos';
  static const String _videoLikesKey = 'video_likes';

  /// Get all liked video file paths
  Future<Set<String>> getLikedVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final likedList = prefs.getStringList(_likedVideosKey) ?? [];
    return likedList.toSet();
  }

  /// Check if a video is liked
  Future<bool> isVideoLiked(String filePath) async {
    final likedVideos = await getLikedVideos();
    return likedVideos.contains(filePath);
  }

  /// Toggle like status for a video
  Future<bool> toggleLike(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final likedVideos = await getLikedVideos();
    
    if (likedVideos.contains(filePath)) {
      likedVideos.remove(filePath);
    } else {
      likedVideos.add(filePath);
    }
    
    await prefs.setStringList(_likedVideosKey, likedVideos.toList());
    return likedVideos.contains(filePath);
  }

  /// Get like count for a video
  Future<int> getVideoLikes(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final likesMap = prefs.getString(_videoLikesKey);
    if (likesMap == null) return 0;
    
    final Map<String, dynamic> decoded = json.decode(likesMap);
    return decoded[filePath] as int? ?? 0;
  }

  /// Increment like count for a video
  Future<int> incrementLikes(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final likesMap = prefs.getString(_videoLikesKey);
    Map<String, dynamic> decoded = {};
    
    if (likesMap != null) {
      decoded = json.decode(likesMap);
    }
    
    final currentLikes = decoded[filePath] as int? ?? 0;
    decoded[filePath] = currentLikes + 1;
    
    await prefs.setString(_videoLikesKey, json.encode(decoded));
    return decoded[filePath] as int;
  }

  /// Decrement like count for a video
  Future<int> decrementLikes(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final likesMap = prefs.getString(_videoLikesKey);
    if (likesMap == null) return 0;
    
    final Map<String, dynamic> decoded = json.decode(likesMap);
    final currentLikes = decoded[filePath] as int? ?? 0;
    if (currentLikes > 0) {
      decoded[filePath] = currentLikes - 1;
      await prefs.setString(_videoLikesKey, json.encode(decoded));
      return decoded[filePath] as int;
    }
    return 0;
  }

  /// Get all saved video file paths
  Future<Set<String>> getSavedVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList(_savedVideosKey) ?? [];
    return savedList.toSet();
  }

  /// Check if a video is saved
  Future<bool> isVideoSaved(String filePath) async {
    final savedVideos = await getSavedVideos();
    return savedVideos.contains(filePath);
  }

  /// Toggle save status for a video
  Future<bool> toggleSave(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final savedVideos = await getSavedVideos();
    
    if (savedVideos.contains(filePath)) {
      savedVideos.remove(filePath);
    } else {
      savedVideos.add(filePath);
    }
    
    await prefs.setStringList(_savedVideosKey, savedVideos.toList());
    return savedVideos.contains(filePath);
  }
}

