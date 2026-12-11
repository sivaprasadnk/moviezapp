import 'package:moviezapp/repo/movie/end.points.dart';

class ReviewModel {
  final String id;
  final String author;
  final String username;
  final String avatarUrl;
  final double? rating;
  final String content;
  final String createdAt;
  final String url;

  const ReviewModel({
    required this.id,
    required this.author,
    required this.username,
    required this.avatarUrl,
    this.rating,
    required this.content,
    required this.createdAt,
    required this.url,
  });

  bool get hasPotentialSpoilers {
    final lower = content.toLowerCase();
    return lower.contains('spoiler') || content.length > 650;
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final details = json['author_details'] is Map
        ? Map<String, dynamic>.from(json['author_details'] as Map)
        : <String, dynamic>{};
    String rawAvatar = (details['avatar_path'] ?? '').toString();
    String avatarUrl = '';
    if (rawAvatar.isNotEmpty) {
      if (rawAvatar.startsWith('/http')) {
        avatarUrl = rawAvatar.substring(1);
      } else if (rawAvatar.startsWith('http')) {
        avatarUrl = rawAvatar;
      } else {
        avatarUrl = '$kImageBaseUrl$rawAvatar';
      }
    }

    final rawRating = details['rating'];
    final double? rating = rawRating is num ? rawRating.toDouble() : null;

    return ReviewModel(
      id: (json['id'] ?? '').toString(),
      author: (json['author'] ?? details['username'] ?? 'Anonymous').toString(),
      username: (details['username'] ?? '').toString(),
      avatarUrl: avatarUrl,
      rating: rating,
      content: (json['content'] ?? '').toString().trim(),
      createdAt: (json['created_at'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }
}
