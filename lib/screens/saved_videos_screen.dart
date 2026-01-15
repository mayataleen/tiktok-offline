import 'package:flutter/material.dart';
import '../models/video_model.dart';
import '../services/storage_service.dart';
import '../services/video_cache_service.dart';
import '../widgets/video_player_widget.dart';

class SavedVideosScreen extends StatefulWidget {
  const SavedVideosScreen({super.key});

  @override
  State<SavedVideosScreen> createState() => SavedVideosScreenState();
}

class SavedVideosScreenState extends State<SavedVideosScreen> {
  final StorageService _storageService = StorageService();
  List<VideoModel> _savedVideos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedVideos();
  }

  // Method to refresh from outside
  void refresh() {
    _loadSavedVideos();
  }

  Future<void> _loadSavedVideos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Use cached videos for faster loading
      final savedPaths = await _storageService.getSavedVideos();
      final allVideos = await VideoCacheService.getVideos();
      
      // Filter only saved videos (much faster than rescanning)
      final savedVideos = allVideos.where((video) {
        return savedPaths.contains(video.filePath);
      }).toList();

      // Load status only for saved videos (smaller set)
      final likedVideos = await _storageService.getLikedVideos();
      final updatedVideos = await Future.wait(
        savedVideos.map((video) async {
          final isLiked = likedVideos.contains(video.filePath);
          final isSaved = true; // All are saved
          final storedLikes = await _storageService.getVideoLikes(video.filePath);
          final likes = storedLikes > 0 ? storedLikes : video.likes;
          
          return video.copyWith(
            isLiked: isLiked,
            isSaved: isSaved,
            likes: likes,
          );
        }),
      );

      setState(() {
        _savedVideos = updatedVideos;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading saved videos: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Saved Videos'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : _savedVideos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 64,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No saved videos',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                )
              : PageView.builder(
                  scrollDirection: Axis.vertical,
                  itemCount: _savedVideos.length,
                  itemBuilder: (context, index) {
                    return VideoPlayerWidget(
                      video: _savedVideos[index],
                      isPlaying: true,
                      onLike: () => _handleLike(index),
                      onSave: () => _handleSave(index),
                      onShare: () => _handleShare(index),
                      onComment: () {},
                    );
                  },
                ),
    );
  }

  Future<void> _handleLike(int index) async {
    final video = _savedVideos[index];
    final newLikedState = await _storageService.toggleLike(video.filePath);
    
    int newLikes = video.likes;
    if (newLikedState && !video.isLiked) {
      newLikes = await _storageService.incrementLikes(video.filePath);
    } else if (!newLikedState && video.isLiked) {
      newLikes = await _storageService.decrementLikes(video.filePath);
    }
    
    setState(() {
      _savedVideos[index] = video.copyWith(
        isLiked: newLikedState,
        likes: newLikes,
      );
    });
  }

  Future<void> _handleSave(int index) async {
    final video = _savedVideos[index];
    final newSavedState = await _storageService.toggleSave(video.filePath);
    
    if (!newSavedState) {
      // Remove from list if unsaved
      setState(() {
        _savedVideos.removeAt(index);
      });
    } else {
      setState(() {
        _savedVideos[index] = video.copyWith(isSaved: newSavedState);
      });
    }
  }

  void _handleShare(int index) {
    final video = _savedVideos[index];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing: ${video.title}')),
    );
  }
}

