import 'reminder_category.dart';

/// Priority levels for a RemindMeThere reminder.
enum ReminderPriority { low, medium, high }

/// Repeat schedule options for a reminder.
enum RepeatRule { none, daily, weekly, monthly }

/// Geofence transition trigger options for location-based reminders.
enum GeofenceTrigger { none, arrival, departure, both }

/// Core domain model representing a single reminder.
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    this.note = '',
    this.placeId,
    this.placeName,
    this.radiusMeters = 200,
    this.geofenceTrigger = GeofenceTrigger.none,
    this.category = ReminderCategory.personal,
    this.scheduledAt,
    this.priority = ReminderPriority.medium,
    this.repeatRule = RepeatRule.none,
    this.isCompleted = false,
    this.isSnoozed = false,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String note;
  final String? placeId;
  final String? placeName;
  final int radiusMeters;
  final GeofenceTrigger geofenceTrigger;
  final ReminderCategory category;
  final DateTime? scheduledAt;
  final ReminderPriority priority;
  final RepeatRule repeatRule;
  final bool isCompleted;
  final bool isSnoozed;
  final DateTime createdAt;
  final DateTime? completedAt;

  Reminder copyWith({
    String? id,
    String? title,
    String? note,
    String? placeId,
    String? placeName,
    int? radiusMeters,
    GeofenceTrigger? geofenceTrigger,
    ReminderCategory? category,
    DateTime? scheduledAt,
    ReminderPriority? priority,
    RepeatRule? repeatRule,
    bool? isCompleted,
    bool? isSnoozed,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      placeId: placeId ?? this.placeId,
      placeName: placeName ?? this.placeName,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      geofenceTrigger: geofenceTrigger ?? this.geofenceTrigger,
      category: category ?? this.category,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      priority: priority ?? this.priority,
      repeatRule: repeatRule ?? this.repeatRule,
      isCompleted: isCompleted ?? this.isCompleted,
      isSnoozed: isSnoozed ?? this.isSnoozed,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'placeId': placeId,
        'placeName': placeName,
        'radiusMeters': radiusMeters,
        'geofenceTrigger': geofenceTrigger.name,
        'category': category.name,
        'scheduledAt': scheduledAt?.toIso8601String(),
        'priority': priority.name,
        'repeatRule': repeatRule.name,
        'isCompleted': isCompleted,
        'isSnoozed': isSnoozed,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      title: json['title'] as String,
      note: (json['note'] as String?) ?? '',
      placeId: json['placeId'] as String?,
      placeName: json['placeName'] as String?,
      radiusMeters: (json['radiusMeters'] as int?) ?? 200,
      geofenceTrigger: GeofenceTrigger.values.firstWhere(
        (e) => e.name == json['geofenceTrigger'],
        orElse: () => GeofenceTrigger.none,
      ),
      category: ReminderCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ReminderCategory.personal,
      ),
      scheduledAt: json['scheduledAt'] != null
          ? DateTime.tryParse(json['scheduledAt'] as String)
          : null,
      priority: ReminderPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => ReminderPriority.medium,
      ),
      repeatRule: RepeatRule.values.firstWhere(
        (e) => e.name == json['repeatRule'],
        orElse: () => RepeatRule.none,
      ),
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      isSnoozed: (json['isSnoozed'] as bool?) ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
    );
  }
}
