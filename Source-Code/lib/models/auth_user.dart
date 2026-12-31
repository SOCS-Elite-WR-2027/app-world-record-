/// Authenticated user model for RemindMeThere.
/// Intentionally contains no password or secret fields.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.isGuest = false,
    this.isDemoMode = true,
  });

  final String id;
  final String fullName;
  final String email;
  final bool isGuest;
  final bool isDemoMode;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'isGuest': isGuest,
        'isDemoMode': isDemoMode,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as String?) ?? 'demo-user',
      fullName: (json['fullName'] as String?) ?? 'RemindMeThere User',
      email: (json['email'] as String?) ?? '',
      isGuest: (json['isGuest'] as bool?) ?? false,
      isDemoMode: (json['isDemoMode'] as bool?) ?? true,
    );
  }
}
