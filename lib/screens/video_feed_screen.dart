import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/video_model.dart';
import '../services/video_cache_service.dart';
import '../services/storage_service.dart';
import '../widgets/video_player_widget.dart';

class VideoFeedScreen extends StatefulWidget {
  const VideoFeedScreen({super.key});

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen> {
  final PageController _pageController = PageController();
  final StorageService _storageService = StorageService();
  List<VideoModel> _videos = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Check and request permissions if needed
      await _checkPermissions();
      
      var videos = await VideoCacheService.getVideos();
      
      // Shuffle videos for random order each time
      videos.shuffle();
      
      // Load likes and saves from storage
      final likedVideos = await _storageService.getLikedVideos();
      final savedVideos = await _storageService.getSavedVideos();
      
      // Update videos with like/save status and counts
      final updatedVideos = await Future.wait(
        videos.map((video) async {
          final isLiked = likedVideos.contains(video.filePath);
          final isSaved = savedVideos.contains(video.filePath);
          final storedLikes = await _storageService.getVideoLikes(video.filePath);
          
          // Use stored likes if available, otherwise use video's initial likes
          final likes = storedLikes > 0 ? storedLikes : video.likes;
          
          return video.copyWith(
            isLiked: isLiked,
            isSaved: isSaved,
            likes: likes,
          );
        }),
      );
      
      setState(() {
        _videos = updatedVideos;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading videos: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _checkPermissions() async {
    // Request storage permissions
    if (await Permission.storage.isDenied) {
      await Permission.storage.request();
    }
    
    // For Android 13+ (API 33+), request READ_MEDIA_VIDEO
    if (await Permission.videos.isDenied) {
      await Permission.videos.request();
    }
    
    // Also request photos permission as videos might be in DCIM
    if (await Permission.photos.isDenied) {
      await Permission.photos.request();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _handleLike(int index) async {
    final video = _videos[index];
    final newLikedState = await _storageService.toggleLike(video.filePath);
    
    int newLikes = video.likes;
    if (newLikedState && !video.isLiked) {
      newLikes = await _storageService.incrementLikes(video.filePath);
    } else if (!newLikedState && video.isLiked) {
      newLikes = await _storageService.decrementLikes(video.filePath);
    }
    
    setState(() {
      _videos[index] = video.copyWith(
        isLiked: newLikedState,
        likes: newLikes,
      );
    });
  }

  Future<void> _handleSave(int index) async {
    final video = _videos[index];
    final newSavedState = await _storageService.toggleSave(video.filePath);
    
    setState(() {
      _videos[index] = video.copyWith(isSaved: newSavedState);
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newSavedState ? 'Video saved!' : 'Video unsaved',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _handleShare(int index) {
    final video = _videos[index];
    // Show share dialog
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.link, color: Colors.white),
              title: const Text('Copy Link', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Link copied!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: Colors.white),
              title: const Text('Share Video', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Sharing: ${video.title}')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleComment(int index) {
    // Show comment dialog (offline, so just a placeholder)
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Comments',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.comment_outlined, size: 64, color: Colors.grey[600]),
                    const SizedBox(height: 16),
                    Text(
                      'Comments feature (offline mode)',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Colors.white,
              ),
              SizedBox(height: 16),
              Text(
                'Loading videos...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (_videos.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.video_library_outlined,
                color: Colors.white70,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'No videos found',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  'Make sure you have video files in your device storage:\n\n• Downloads folder\n• DCIM/Camera folder\n• Movies folder\n• Videos folder\n\nAlso ensure the app has storage permissions granted.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _loadVideos,
                    child: const Text('Retry'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await _checkPermissions();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              await Permission.videos.isGranted ||
                                      await Permission.storage.isGranted
                                  ? 'Permissions granted'
                                  : 'Please grant storage permissions in settings',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    child: const Text('Check Permissions'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: _videos.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          return VideoPlayerWidget(
            video: _videos[index],
            isPlaying: index == _currentIndex,
            onLike: () => _handleLike(index),
            onSave: () => _handleSave(index),
            onShare: () => _handleShare(index),
            onComment: () => _handleComment(index),
          );
        },
      ),
    );
  }
}

