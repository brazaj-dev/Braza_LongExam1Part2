class User {
  final String id;
  final String name;
  final String username;
  final String profileImage;
  final String email;
  final String accessToken;
  final String refreshToken;

  const User({
    this.id = '',
    this.name = '',
    this.username = '',
    this.profileImage = '',
    this.email = '',
    this.accessToken = '',
    this.refreshToken = '',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: '${json['id'] ?? ''}',
      name: 'Joshua',
      username: 'Joshua',
      profileImage: 'assets/icons/Joshua.jpg',
      email: 'brazaj24@gmail.com',
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'profileImage': profileImage,
    'email': email,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
  };
}
