class UserProfile {
  const UserProfile({
    this.id = '',
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String createdAt;

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

typedef UserProfileCallback = Future<void> Function(UserProfile profile);

