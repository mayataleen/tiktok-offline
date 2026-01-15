import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_model.dart';
import 'video_info_overlay.dart';
import 'video_action_buttons.dart';
import 'video_player_controls.dart';

class VideoPlayerWidget extends StatefulWidget {
  final VideoModel video;
  final bool isPlaying;
  final VoidCallback? onLike;
  final VoidCallback? onSave;
  final VoidCallback? onShare;
  final VoidCallback? onComment;

  const VideoPlayerWidget({
    super.key,
    required this.video,
    this.isPlaying = false,
    this.onLike,
    this.onSave,
    this.onShare,
    this.onComment,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  void _videoListener() {
    if (_controller != null && 
        _controller!.value.isInitialized &&
        _controller!.value.duration > Duration.zero) {
      // Check if video has reached the end
      final position = _controller!.value.position;
      final duration = _controller!.value.duration;
      
      // If within 100ms of the end, consider it finished
      if (position >= duration - const Duration(milliseconds: 100)) {
        // Video finished, restart if autoplay is enabled
        if (widget.isPlaying && !_controller!.value.isLooping) {
          Future.microtask(() {
            if (mounted && _controller != null) {
              _controller!.seekTo(Duration.zero);
              _controller!.play();
            }
          });
        }
      }
    }
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.file(
        File(widget.video.filePath),
      );
      await _controller!.initialize();
      _controller!.setLooping(false); // Don't loop automatically
      
      // Listen for video completion to restart if autoplay is enabled
      _controller!.addListener(_videoListener);
      
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        if (widget.isPlaying) {
          _controller!.play();
        }
      }
    } catch (e) {
      print('Error initializing video: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      if (widget.isPlaying && _isInitialized && _controller != null) {
        _controller!.play();
      } else if (!widget.isPlaying && _controller != null) {
        _controller!.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.white,
                size: 48,
              ),
              const SizedBox(height: 16),
              const Text(
                'Error loading video',
                style: TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                widget.video.title,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: VideoPlayer(_controller!),
          ),
        ),
        VideoPlayerControls(
          controller: _controller!,
          isPlaying: widget.isPlaying,
        ),
        VideoInfoOverlay(video: widget.video),
        VideoActionButtons(
          video: widget.video,
          onLike: widget.onLike ?? () {},
          onSave: widget.onSave ?? () {},
          onShare: widget.onShare ?? () {},
          onComment: widget.onComment ?? () {},
        ),
      ],
    );
  }
}

