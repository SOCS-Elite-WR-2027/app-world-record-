/// Status of a collaborative shared reminder.
enum SharedReminderStatus { pending, accepted, completed, declined }

/// Domain model for a shared reminder with explicit ownership and invite code.
class SharedReminder {
  const SharedReminder({
    required this.id,
    required this.title,
    this.placeName = '',
    required this.ownerName,
    required this.ownerEmail,
    required this.inviteCode,
    this.collaborators = const [],
    this.status = SharedReminderStatus.pending,
    this.isOwnedByCurrentUser = true,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String placeName;
  final String ownerName;
  final String ownerEmail;
  final String inviteCode;
  final List<String> collaborators;
  final SharedReminderStatus status;
  final bool isOwnedByCurrentUser;
  final DateTime createdAt;

  String get shareableInviteText {
    final locationPart = placeName.isNotEmpty ? ' at $placeName' : '';
    return 'Join my RemindMeThere reminder: "$title"$locationPart. '
        'Owner: $ownerName. Invite code: $inviteCode';
  }

  SharedReminder copyWith({
    String? title,
    String? placeName,
    List<String>? collaborators,
    SharedReminderStatus? status,
  }) {
    return SharedReminder(
      id: id,
      title: title ?? this.title,
      placeName: placeName ?? this.placeName,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
      inviteCode: inviteCode,
      collaborators: collaborators ?? this.collaborators,
      status: status ?? this.status,
      isOwnedByCurrentUser: isOwnedByCurrentUser,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'placeName': placeName,
        'ownerName': ownerName,
        'ownerEmail': ownerEmail,
        'inviteCode': inviteCode,
        'collaborators': collaborators,
        'status': status.name,
        'isOwnedByCurrentUser': isOwnedByCurrentUser,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SharedReminder.fromJson(Map<String, dynamic> json) {
    final rawCollabs = (json['collaborators'] as List<dynamic>?) ?? const [];
    return SharedReminder(
      id: json['id'] as String,
      title: json['title'] as String,
      placeName: (json['placeName'] as String?) ?? '',
      ownerName: (json['ownerName'] as String?) ?? 'You',
      ownerEmail: (json['ownerEmail'] as String?) ?? '',
      inviteCode: (json['inviteCode'] as String?) ?? 'RMT-0000',
      collaborators: rawCollabs.map((e) => e.toString()).toList(),
      status: SharedReminderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SharedReminderStatus.pending,
      ),
      isOwnedByCurrentUser: (json['isOwnedByCurrentUser'] as bool?) ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
