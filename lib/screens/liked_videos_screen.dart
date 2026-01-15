import 'package:flutter/material.dart';
import '../models/video_model.dart';
import '../services/storage_service.dart';
import '../services/video_cache_service.dart';
import '../widgets/video_player_widget.dart';

class LikedVideosScreen extends StatefulWidget {
  const LikedVideosScreen({super.key});

  @override
  State<LikedVideosScreen> createState() => LikedVideosScreenState();
}

class LikedVideosScreenState extends State<LikedVideosScreen> {
  final StorageService _storageService = StorageService();
  List<VideoModel> _likedVideos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLikedVideos();
  }

  // Method to refresh from outside
  void refresh() {
    _loadLikedVideos();
  }

  Future<void> _loadLikedVideos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Use cached videos for faster loading
      final likedPaths = await _storageService.getLikedVideos();
      final allVideos = await VideoCacheService.getVideos();
      
      // Filter only liked videos (much faster than rescanning)
      final likedVideos = allVideos.where((video) {
        return likedPaths.contains(video.filePath);
      }).toList();

      // Load status only for liked videos (smaller set)
      final savedVideos = await _storageService.getSavedVideos();
      final updatedVideos = await Future.wait(
        likedVideos.map((video) async {
          final isLiked = true; // All are liked
          final isSaved = savedVideos.contains(video.filePath);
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
        _likedVideos = updatedVideos;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading liked videos: $e');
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
        title: const Text('Liked Videos'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : _likedVideos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 64,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No liked videos',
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
                  itemCount: _likedVideos.length,
                  itemBuilder: (context, index) {
                    return VideoPlayerWidget(
                      video: _likedVideos[index],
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
    final video = _likedVideos[index];
    final newLikedState = await _storageService.toggleLike(video.filePath);
    
    if (!newLikedState) {
      // Remove from list if unliked
      setState(() {
        _likedVideos.removeAt(index);
      });
    } else {
      int newLikes = video.likes;
      if (newLikedState && !video.isLiked) {
        newLikes = await _storageService.incrementLikes(video.filePath);
      } else if (!newLikedState && video.isLiked) {
        newLikes = await _storageService.decrementLikes(video.filePath);
      }
      
      setState(() {
        _likedVideos[index] = video.copyWith(
          isLiked: newLikedState,
          likes: newLikes,
        );
      });
    }
  }

  Future<void> _handleSave(int index) async {
    final video = _likedVideos[index];
    final newSavedState = await _storageService.toggleSave(video.filePath);
    
    setState(() {
      _likedVideos[index] = video.copyWith(isSaved: newSavedState);
    });
  }

  void _handleShare(int index) {
    final video = _likedVideos[index];
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing: ${video.title}')),
    );
  }
}

