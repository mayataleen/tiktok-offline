import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import '../models/video_model.dart';

class VideoService {
  static const List<String> videoExtensions = [
    '.mp4',
    '.mov',
    '.avi',
    '.mkv',
    '.webm',
    '.flv',
    '.wmv',
    '.m4v',
    '.3gp',
  ];

  final Random _random = Random();

  /// Scan device storage for video files (optimized for speed)
  Future<List<VideoModel>> scanForVideos() async {
    final List<VideoModel> videos = [];
    const int maxVideos = 200; // Limit to first 200 videos for faster loading

    try {
      // Get external storage directory (Downloads, DCIM, Movies, etc.)
      final List<Directory> directoriesToScan = [];

      // Try to get common video directories
      if (Platform.isAndroid) {
        // Android: Try multiple common paths (prioritize most common first)
        final List<String> androidPaths = [
          '/storage/emulated/0/DCIM/Camera',
          '/storage/emulated/0/Download',
          '/storage/emulated/0/Downloads',
          '/storage/emulated/0/DCIM',
          '/storage/emulated/0/Movies',
          '/storage/emulated/0/Videos',
          '/storage/emulated/0/Pictures',
          '/sdcard/DCIM/Camera',
          '/sdcard/Download',
          '/sdcard/Downloads',
          '/sdcard/DCIM',
          '/sdcard/Movies',
          '/sdcard/Videos',
        ];

        // Also try paths from getExternalStorageDirectory
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final parentDir = externalDir.parent;
          androidPaths.addAll([
            '${parentDir.path}/DCIM/Camera',
            '${parentDir.path}/Download',
            '${parentDir.path}/Downloads',
            '${parentDir.path}/DCIM',
            '${parentDir.path}/Movies',
            '${parentDir.path}/Videos',
          ]);
        }

        // Add all valid Android paths
        for (final path in androidPaths) {
          final dir = Directory(path);
          if (await dir.exists()) {
            directoriesToScan.add(dir);
          }
        }
      } else if (Platform.isIOS) {
        // iOS: Access app documents directory
        final appDocDir = await getApplicationDocumentsDirectory();
        directoriesToScan.add(appDocDir);
      } else {
        // Desktop: Use Downloads folder
        final downloadsDir = await getDownloadsDirectory();
        if (downloadsDir != null) {
          directoriesToScan.add(downloadsDir);
        }
      }

      // Scan each directory (shallow scan first for speed)
      for (final dir in directoriesToScan) {
        if (videos.length >= maxVideos) break; // Stop if we have enough videos
        
        try {
          if (await dir.exists()) {
            await _scanDirectory(dir, videos, maxDepth: 2); // Reduced depth for speed
            if (videos.length >= maxVideos) break;
          }
        } catch (e) {
          print('Error accessing directory ${dir.path}: $e');
        }
      }

      // If still no videos found on Android, try broader scan (only if needed)
      if (videos.isEmpty && Platform.isAndroid) {
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          try {
            final parentDir = externalDir.parent;
            if (await parentDir.exists()) {
              await _scanDirectory(parentDir, videos, maxDepth: 1); // Very shallow
            }
          } catch (e) {
            print('Error in broader scan: $e');
          }
        }
      }
    } catch (e) {
      print('Error scanning for videos: $e');
    }

    print('Found ${videos.length} videos');
    return videos;
  }

  /// Recursively scan a directory for video files (optimized)
  Future<void> _scanDirectory(
    Directory dir,
    List<VideoModel> videos, {
    int maxDepth = 5,
    int currentDepth = 0,
    int maxVideos = 200,
  }) async {
    if (currentDepth >= maxDepth || videos.length >= maxVideos) return;

    try {
      await for (final entity in dir.list()) {
        if (videos.length >= maxVideos) break; // Early exit if we have enough
        
        if (entity is File) {
          final extension = _getFileExtension(entity.path).toLowerCase();
          if (videoExtensions.contains(extension)) {
            final title = VideoModel.extractTitleFromPath(entity.path);
            final views = _generateRandomViews();
            final likes = _generateRandomLikes();
            videos.add(VideoModel(
              filePath: entity.path,
              title: title,
              views: views,
              likes: likes,
            ));
          }
        } else if (entity is Directory && currentDepth < maxDepth - 1) {
          await _scanDirectory(entity, videos,
              maxDepth: maxDepth, currentDepth: currentDepth + 1, maxVideos: maxVideos);
          if (videos.length >= maxVideos) break;
        }
      }
    } catch (e) {
      // Skip directories we can't access
      print('Error scanning directory ${dir.path}: $e');
    }
  }

  String _getFileExtension(String path) {
    final parts = path.split('.');
    if (parts.length > 1) {
      return '.${parts.last}';
    }
    return '';
  }

  /// Generate random view count between 1K and 1M
  int _generateRandomViews() {
    // Generate between 1K (1000) and 1M (1000000)
    return 1000 + _random.nextInt(999000);
  }

  /// Generate random like count (typically 5-20% of views)
  int _generateRandomLikes() {
    // Generate between 100 and 500K likes
    return 100 + _random.nextInt(499900);
  }
}

