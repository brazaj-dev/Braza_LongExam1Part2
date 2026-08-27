class Post {
  final int id;
  final int postId;
  final int userId;
  final String body;
  final int likes;
  final int dislikes;
  final String createdAt;
  final String updatedAt;
  final String userName;
  final String profileImageAsset;
  final String postContent;
  final String date;
  final int numOfLikes;
  final bool hasImage;
  final String imageUrl;
  final String title;

  const Post({
    this.id = 0,
    this.postId = 0,
    this.userId = 0,
    this.body = '',
    this.likes = 0,
    this.dislikes = 0,
    this.createdAt = '',
    this.updatedAt = '',
    this.userName = '',
    this.profileImageAsset = '',
    this.postContent = '',
    this.date = '',
    this.numOfLikes = 0,
    this.hasImage = false,
    this.imageUrl = '',
    this.title = '',
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final userId = (json['userId'] ?? json['user_id'] ?? 0) as int;
    final body = (json['body'] ?? json['postContent'] ?? '') as String;
    final title = (json['title'] ?? '') as String;
    final createdAt =
        (json['createdAt'] ?? json['created_at'] ?? json['date'] ?? '')
            as String;
    final reactions = json['reactions'] as Map<String, dynamic>?;
    final likes = (reactions?['likes'] ?? json['likes'] ?? 0) as num;
    final dislikes = (reactions?['dislikes'] ?? json['dislikes'] ?? 0) as num;

    return Post(
      id: (json['id'] ?? 0) as int,
      postId: (json['postId'] ?? json['post_id'] ?? 0) as int,
      userId: userId,
      body: body,
      likes: likes.toInt(),
      dislikes: dislikes.toInt(),
      createdAt: createdAt,
      updatedAt: (json['updatedAt'] ?? json['updated_at'] ?? '') as String,
      userName:
          (json['userName'] ?? json['username'] ?? 'User $userId') as String,
      profileImageAsset: (json['profileImageAsset'] ?? '') as String,
      postContent: body,
      title: title,
      date: createdAt,
      numOfLikes: likes.toInt(),
      hasImage: (json['hasImage'] ?? false) as bool,
      imageUrl: (json['imageUrl'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'body': body,
      'reactions': {'likes': likes, 'dislikes': dislikes},
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
