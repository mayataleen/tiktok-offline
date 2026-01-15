import '../models/video_model.dart';
import 'video_service.dart';
import 'storage_service.dart';

class VideoCacheService {
  static List<VideoModel>? _cachedVideos;
  static DateTime? _cacheTime;
  static const Duration _cacheValidDuration = Duration(minutes: 5);

  /// Get cached videos or load fresh if cache is expired
  static Future<List<VideoModel>> getVideos({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && 
        _cachedVideos != null && 
        _cacheTime != null &&
        DateTime.now().difference(_cacheTime!) < _cacheValidDuration) {
      return _cachedVideos!;
    }

    final videoService = VideoService();
    final videos = await videoService.scanForVideos();
    
    _cachedVideos = videos;
    _cacheTime = DateTime.now();
    
    return videos;
  }

  /// Get videos with likes/saves status loaded
  static Future<List<VideoModel>> getVideosWithStatus() async {
    final videos = await getVideos();
    final storageService = StorageService();
    
    final likedVideos = await storageService.getLikedVideos();
    final savedVideos = await storageService.getSavedVideos();
    
    // Load status for all videos in parallel batches
    final batchSize = 20;
    final List<VideoModel> updatedVideos = [];
    
    for (int i = 0; i < videos.length; i += batchSize) {
      final batch = videos.sublist(
        i,
        i + batchSize > videos.length ? videos.length : i + batchSize,
      );
      
      final batchResults = await Future.wait(
        batch.map((video) async {
          final isLiked = likedVideos.contains(video.filePath);
          final isSaved = savedVideos.contains(video.filePath);
          final storedLikes = await storageService.getVideoLikes(video.filePath);
          final likes = storedLikes > 0 ? storedLikes : video.likes;
          
          return video.copyWith(
            isLiked: isLiked,
            isSaved: isSaved,
            likes: likes,
          );
        }),
      );
      
      updatedVideos.addAll(batchResults);
    }
    
    return updatedVideos;
  }

  /// Clear cache
  static void clearCache() {
    _cachedVideos = null;
    _cacheTime = null;
  }
}

