import 'package:equatable/equatable.dart';

/// Domain entity representing a single freeform page in `public.notebook_pages`.
class NotebookPage extends Equatable {
  const NotebookPage({
    required this.id,
    required this.userId,
    required this.pageNumber,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final int pageNumber;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory NotebookPage.fromJson(Map<String, dynamic> json) {
    return NotebookPage(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      pageNumber: (json['page_number'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String).toLocal()
          : DateTime.now(),
    );
  }

  NotebookPage copyWith({
    String? id,
    String? userId,
    int? pageNumber,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotebookPage(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      pageNumber: pageNumber ?? this.pageNumber,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        pageNumber,
        title,
        content,
        createdAt,
        updatedAt,
      ];
}
