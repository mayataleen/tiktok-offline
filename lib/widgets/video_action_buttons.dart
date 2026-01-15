import 'package:flutter/material.dart';
import '../models/video_model.dart';

class VideoActionButtons extends StatelessWidget {
  final VideoModel video;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onComment;

  const VideoActionButtons({
    super.key,
    required this.video,
    required this.onLike,
    required this.onSave,
    required this.onShare,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 12,
      bottom: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Profile Avatar
          _buildActionButton(
            icon: Icons.account_circle,
            onTap: () {},
            size: 48,
          ),
          const SizedBox(height: 20),
          
          // Like Button
          _buildActionButton(
            icon: video.isLiked ? Icons.favorite : Icons.favorite_border,
            label: _formatNumber(video.likes),
            onTap: onLike,
            color: video.isLiked ? Colors.purple : Colors.white,
          ),
          const SizedBox(height: 20),
          
          // Comment Button
          _buildActionButton(
            icon: Icons.comment_outlined,
            label: _formatNumber(0),
            onTap: onComment,
          ),
          const SizedBox(height: 20),
          
          // Save Button
          _buildActionButton(
            icon: video.isSaved ? Icons.bookmark : Icons.bookmark_border,
            label: 'Save',
            onTap: onSave,
            color: video.isSaved ? Colors.yellow : Colors.white,
          ),
          const SizedBox(height: 20),
          
          // Share Button
          _buildActionButton(
            icon: Icons.share,
            label: 'Share',
            onTap: onShare,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    String? label,
    double size = 40,
    Color? color,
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
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color ?? Colors.white,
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
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

