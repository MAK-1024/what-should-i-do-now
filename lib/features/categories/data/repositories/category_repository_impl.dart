import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';

@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  static const List<({String suffix, String name, String color, String icon})>
      _defaultCategories =
      <({String suffix, String name, String color, String icon})>[
    (
      suffix: '000000000001',
      name: 'Work',
      color: '#52796F',
      icon: 'work',
    ),
    (
      suffix: '000000000002',
      name: 'Personal',
      color: '#D6B42C',
      icon: 'person',
    ),
    (
      suffix: '000000000003',
      name: 'Health',
      color: '#5B896F',
      icon: 'favorite',
    ),
    (
      suffix: '000000000004',
      name: 'Learning',
      color: '#41614F',
      icon: 'school',
    ),
  ];

  Future<List<Category>> _fetchCategories() async {
    final data = await _supabase
        .from(SupabaseTables.categories)
        .select()
        .order('created_at');
    return (data as List<dynamic>)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  String _deterministicCategoryId(String userId, String suffix) {
    final String normalized = userId.replaceAll('-', '');
    if (normalized.length >= 20) {
      final String prefix = normalized.substring(0, 20);
      return '${prefix.substring(0, 8)}-${prefix.substring(8, 12)}-'
          '${prefix.substring(12, 16)}-${prefix.substring(16, 20)}-$suffix';
    }
    return '00000000-0000-4000-8000-$suffix';
  }

  Future<void> _seedDefaultCategoriesIfNeeded(String userId) async {
    final List<Map<String, dynamic>> rows = _defaultCategories
        .map(
          (item) => <String, dynamic>{
            'id': _deterministicCategoryId(userId, item.suffix),
            'user_id': userId,
            'name': item.name,
            'color': item.color,
            'icon': item.icon,
          },
        )
        .toList();
    await _supabase
        .from(SupabaseTables.categories)
        .upsert(rows, onConflict: 'id', ignoreDuplicates: true);
  }

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      List<Category> categories = await _fetchCategories();
      final User? currentUser = _supabase.auth.currentUser;
      if (categories.isEmpty && currentUser != null) {
        await _seedDefaultCategoriesIfNeeded(currentUser.id);
        categories = await _fetchCategories();
      }
      return right(categories);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Category>> createCategory({
    required String name,
    String? color,
    String? icon,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        return left(const AuthFailure(message: 'User not authenticated'));
      }
      final data = await _supabase
          .from(SupabaseTables.categories)
          .insert({
            'name': name,
            'color': color,
            'icon': icon,
            'user_id': currentUser.id,
          })
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Failed to create category.'));
      }
      return right(Category.fromJson(data));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async {
    try {
      final data = await _supabase
          .from(SupabaseTables.categories)
          .update(<String, dynamic>{
            'name': category.name,
            'color': category.color,
            'icon': category.icon,
          })
          .eq('id', category.id)
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Failed to create category.'));
      }
      return right(Category.fromJson(data));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) async {
    try {
      await _supabase
          .from(SupabaseTables.categories)
          .delete()
          .eq('id', categoryId);
      return right(null);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }
}
