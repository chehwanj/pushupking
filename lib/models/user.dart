class User {
  final String id;
  final String username;
  final String profileImageUrl;
  final bool isCurrentUser;

  User({
    required this.id,
    required this.username,
    required this.profileImageUrl,
    this.isCurrentUser = false,
  });
}
