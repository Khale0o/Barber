class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.role,
    required this.createdAt,
  });

  final int id;
  final String username;
  final String role;
  final String createdAt;

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      id: map['id'] as int,
      username: map['username'] as String? ?? '',
      role: map['role'] as String? ?? '',
      createdAt: map['created_at'] as String? ?? '',
    );
  }
}
