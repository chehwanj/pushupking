import 'comment.dart';

class Post {
  final String id;
  final String authorId;
  final String caption;
  final String imagePath;
  final DateTime timestamp;
  final List<String> likes; // List of User IDs
  final List<Comment> comments;

  Post({
    required this.id,
    required this.authorId,
    required this.caption,
    required this.imagePath,
    required this.timestamp,
    List<String>? likes,
    List<Comment>? comments,
  })  : likes = likes ?? [],
        comments = comments ?? [];
}
