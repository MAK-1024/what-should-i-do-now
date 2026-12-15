// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Task _$TaskFromJson(Map<String, dynamic> json) => _Task(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  categoryId: json['category_id'] as String?,
  title: json['title'] as String,
  description: json['description'] as String?,
  priority:
      $enumDecodeNullable(_$TaskPriorityEnumMap, json['priority']) ??
      TaskPriority.medium,
  estimatedDuration: (json['estimated_duration'] as num?)?.toInt(),
  link: json['link'] as String?,
  status:
      $enumDecodeNullable(_$TaskStatusEnumMap, json['status']) ??
      TaskStatus.pending,
  repeatInterval:
      $enumDecodeNullable(_$RepeatIntervalEnumMap, json['repeat_interval']) ??
      RepeatInterval.none,
  nextDueAt: json['next_due_at'] == null
      ? null
      : DateTime.parse(json['next_due_at'] as String),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  completedDurationSeconds: (json['completed_duration_seconds'] as num?)
      ?.toInt(),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'category_id': instance.categoryId,
  'title': instance.title,
  'description': instance.description,
  'priority': _$TaskPriorityEnumMap[instance.priority]!,
  'estimated_duration': instance.estimatedDuration,
  'link': instance.link,
  'status': _$TaskStatusEnumMap[instance.status]!,
  'repeat_interval': _$RepeatIntervalEnumMap[instance.repeatInterval]!,
  'next_due_at': instance.nextDueAt?.toIso8601String(),
  'completed_at': instance.completedAt?.toIso8601String(),
  'completed_duration_seconds': instance.completedDurationSeconds,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
};

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.inProgress: 'in_progress',
  TaskStatus.completed: 'completed',
  TaskStatus.archived: 'archived',
};

const _$RepeatIntervalEnumMap = {
  RepeatInterval.none: 'none',
  RepeatInterval.daily: 'daily',
  RepeatInterval.weekly: 'weekly',
  RepeatInterval.monthly: 'monthly',
};
