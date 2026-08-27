class CommentUser {
  final int id;
  final String username;
  final String fullName;

  const CommentUser({
    this.id = 0,
    this.username = '',
    this.fullName = '',
  });

  factory CommentUser.fromJson(Map<String, dynamic> json) {
    return CommentUser(
      id: (json['id'] ?? 0) as int,
      username: json['username'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
    );
  }
}

class Comment {
  final int id;
  final String body;
  final int postId;
  final int userId;
  final CommentUser user;
  final int likes;
  final String author; // local-only field for manually added comments
  final DateTime createdAt;

  const Comment({
    this.id = 0,
    this.body = '',
    this.postId = 0,
    this.userId = 0,
    this.user = const CommentUser(),
    this.likes = 0,
    this.author = '',
    required this.createdAt,
  });

  String get displayName =>
      user.fullName.isNotEmpty ? user.fullName : (author.isNotEmpty ? author : user.username);

  factory Comment.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    return Comment(
      id: (json['id'] ?? 0) as int,
      body: json['body'] as String? ?? '',
      postId: (json['postId'] ?? 0) as int,
      userId: (json['userId'] ?? 0) as int,
      user: userJson != null ? CommentUser.fromJson(userJson) : const CommentUser(),
      likes: (json['likes'] ?? 0) as int,
      createdAt: DateTime.now(),
    );
  }
}
