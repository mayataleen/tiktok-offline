class VideoModel {
  final String filePath;
  final String title;
  final int views;
  final int likes;
  final bool isLiked;
  final bool isSaved;

  VideoModel({
    required this.filePath,
    required this.title,
    required this.views,
    this.likes = 0,
    this.isLiked = false,
    this.isSaved = false,
  });

  VideoModel copyWith({
    String? filePath,
    String? title,
    int? views,
    int? likes,
    bool? isLiked,
    bool? isSaved,
  }) {
    return VideoModel(
      filePath: filePath ?? this.filePath,
      title: title ?? this.title,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  /// Extract title from file path by removing extension and path 
  //ex : /storage/emulated/0/DCIM/Camera/1736202600000.mp4 -> 1736202600000
  static String extractTitleFromPath(String filePath) { 
    final fileName = filePath.split('/').last.split('\\').last;
    final nameWithoutExtension = fileName.split('.').first;
    return nameWithoutExtension.replaceAll('_', ' ').replaceAll('-', ' ');
  }
}

