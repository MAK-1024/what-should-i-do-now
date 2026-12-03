import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';

part 'suggestion_state.freezed.dart';

@freezed
abstract class SuggestionState with _$SuggestionState {
  const factory SuggestionState.initial({
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _Initial;

  const factory SuggestionState.loading({
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _Loading;

  const factory SuggestionState.suggesting({
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _Suggesting;

  const factory SuggestionState.hasActiveTask({
    required Task activeTask,
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _HasActiveTask;

  const factory SuggestionState.hasSuggestion({
    required Task suggestedTask,
    required List<String> excludedIds,
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _HasSuggestion;

  const factory SuggestionState.empty({
    required String message,
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _Empty;

  const factory SuggestionState.emptyForCategory({
    required String categoryId,
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _EmptyForCategory;

  const factory SuggestionState.error({
    required String message,
    String? selectedCategoryId,
    @Default(<Category>[]) List<Category> categories,
  }) = _Error;
}
