/// Модель пользователя приложения AKTAUVEND.
class AppUser {
  const AppUser({
    required this.userId,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.totalPoints,
    required this.createdAt,
  });

  final int userId;
  final String username;
  final String email;
  final String passwordHash;
  final int totalPoints;
  final String createdAt;

  AppUser copyWith({
    int? userId,
    String? username,
    String? email,
    String? passwordHash,
    int? totalPoints,
    String? createdAt,
  }) {
    return AppUser(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      totalPoints: totalPoints ?? this.totalPoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AppUser.fromMap(Map<String, Object?> map) {
    return AppUser(
      userId: map['user_id'] as int,
      username: map['username'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      totalPoints: (map['total_points'] as int?) ?? 0,
      createdAt: (map['created_at'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'user_id': userId,
      'username': username,
      'email': email,
      'password_hash': passwordHash,
      'total_points': totalPoints,
      'created_at': createdAt,
    };
  }
}
