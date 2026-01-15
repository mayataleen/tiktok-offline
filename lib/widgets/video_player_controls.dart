import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerControls extends StatefulWidget {
  final VideoPlayerController controller;
  final bool isPlaying;

  const VideoPlayerControls({
    super.key,
    required this.controller,
    required this.isPlaying,
  });

  @override
  State<VideoPlayerControls> createState() => _VideoPlayerControlsState();
}

class _VideoPlayerControlsState extends State<VideoPlayerControls> {
  bool _showControls = false;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateState);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateState);
    super.dispose();
  }

  void _updateState() {
    if (mounted) {
      setState(() {});
    }
  }

  void _toggleControls() {
    // Toggle play/pause on tap instead of showing/hiding controls
    _togglePlayPause();
  }

  void _togglePlayPause() {
    if (widget.controller.value.isPlaying) {
      widget.controller.pause();
    } else {
      widget.controller.play();
    }
  }

  void _seekForward() {
    final currentPosition = widget.controller.value.position;
    final newPosition = currentPosition + const Duration(seconds: 10);
    final duration = widget.controller.value.duration;
    widget.controller.seekTo(
      newPosition > duration ? duration : newPosition,
    );
  }

  void _seekBackward() {
    final currentPosition = widget.controller.value.position;
    final newPosition = currentPosition - const Duration(seconds: 10);
    widget.controller.seekTo(
      newPosition < Duration.zero ? Duration.zero : newPosition,
    );
  }

  void _replay() {
    widget.controller.seekTo(Duration.zero);
    widget.controller.play();
  }

  void _stop() {
    widget.controller.pause();
    widget.controller.seekTo(Duration.zero);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlayPause, // Tap to play/pause
      child: Stack(
        children: [
          // Always visible play/pause button in center (fades when playing, shows when paused)
          Center(
            child: GestureDetector(
              onTap: _togglePlayPause,
              child: AnimatedOpacity(
                opacity: widget.controller.value.isPlaying ? 0.3 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.controller.value.isPlaying
                        ? Icons.pause
                        : Icons.play_arrow,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
          // Progress bar at bottom (above action buttons)
          Positioned(
            bottom: 100,
            left: 0,
            right: 80, // Leave space for action buttons
            child: GestureDetector(
              onHorizontalDragStart: (_) {
                setState(() {
                  _isDragging = true;
                  _showControls = true;
                });
              },
              onLongPress: () {
                setState(() {
                  _showControls = true;
                });
                Future.delayed(const Duration(seconds: 3), () {
                  if (mounted && !_isDragging) {
                    setState(() {
                      _showControls = false;
                    });
                  }
                });
              },
              onHorizontalDragUpdate: (details) {
                if (widget.controller.value.isInitialized) {
                  final duration = widget.controller.value.duration;
                  final width = MediaQuery.of(context).size.width;
                  final delta = details.delta.dx / width;
                  final newPosition = widget.controller.value.position +
                      Duration(milliseconds: (delta * duration.inMilliseconds).round());
                  widget.controller.seekTo(
                    newPosition < Duration.zero
                        ? Duration.zero
                        : newPosition > duration
                            ? duration
                            : newPosition,
                  );
                }
              },
              onHorizontalDragEnd: (_) {
                setState(() {
                  _isDragging = false;
                });
                Future.delayed(const Duration(seconds: 3), () {
                  if (mounted) {
                    setState(() {
                      _showControls = false;
                    });
                  }
                });
              },
              child: Container(
                height: 4,
                color: Colors.white.withOpacity(0.3),
                child: widget.controller.value.isInitialized
                    ? Stack(
                        children: [
                          FractionallySizedBox(
                            widthFactor: widget.controller.value.position.inMilliseconds /
                                widget.controller.value.duration.inMilliseconds,
                            child: Container(
                              color: Colors.purple,
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
          ),
          
          // Additional controls overlay (show on long press or when dragging)
          if (_showControls || _isDragging)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Backward 10s
                        _buildControlButton(
                          icon: Icons.replay_10,
                          onTap: _seekBackward,
                          label: '10s',
                        ),
                        const SizedBox(width: 20),
                        
                        // Replay
                        _buildControlButton(
                          icon: Icons.replay,
                          onTap: _replay,
                          label: 'Replay',
                        ),
                        const SizedBox(width: 20),
                        
                        // Stop
                        _buildControlButton(
                          icon: Icons.stop_circle,
                          onTap: _stop,
                          label: 'Stop',
                        ),
                        const SizedBox(width: 20),
                        
                        // Forward 10s
                        _buildControlButton(
                          icon: Icons.forward_10,
                          onTap: _seekForward,
                          label: '10s',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Time display
                    if (widget.controller.value.isInitialized)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatDuration(widget.controller.value.position),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Text(
                            ' / ',
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            _formatDuration(widget.controller.value.duration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    String? label,
    double size = 48,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: size * 0.6,
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }
}

