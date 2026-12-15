import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';

@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._supabase, [this._prefs]);

  final SupabaseClient _supabase;
  final SharedPreferences? _prefs;

  static const String _seededKeyPrefix = 'categories_seeded_';

  static const List<({String suffix, String name, String color, String icon})>
      defaultCategories =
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
    (
      suffix: '000000000005',
      name: 'YouTube',
      color: '#FF8A80',
      icon: 'youtube',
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

  Future<void> _seedDefaultCategories(String userId) async {
    final List<Map<String, dynamic>> rows = defaultCategories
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

  Future<bool> _hasSeededCategories(String userId) async {
    if (_prefs != null) {
      return _prefs.getBool('$_seededKeyPrefix$userId') ?? false;
    }
    return false;
  }

  Future<void> _markSeededCategories(String userId) async {
    await _prefs?.setBool('$_seededKeyPrefix$userId', true);
  }

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      List<Category> categories = await _fetchCategories();
      final User? currentUser = _supabase.auth.currentUser;
      if (currentUser != null) {
        if (categories.isEmpty && !await _hasSeededCategories(currentUser.id)) {
          await _seedDefaultCategories(currentUser.id);
          await _markSeededCategories(currentUser.id);
          categories = await _fetchCategories();
        } else if (categories.isNotEmpty) {
          await _markSeededCategories(currentUser.id);
        }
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
      final User? currentUser = _supabase.auth.currentUser;
      var unlinkQuery = _supabase
          .from(SupabaseTables.tasks)
          .update(<String, dynamic>{'category_id': null})
          .eq('category_id', categoryId);
      if (currentUser != null) {
        unlinkQuery = unlinkQuery.eq('user_id', currentUser.id);
      }
      await unlinkQuery;

      await _supabase
          .from(SupabaseTables.categories)
          .delete()
          .eq('id', categoryId);
      return right(null);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> restoreDefaultCategories() async {
    try {
      final User? currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        return left(const AuthFailure(message: 'User not authenticated'));
      }
      await _seedDefaultCategories(currentUser.id);
      await _markSeededCategories(currentUser.id);
      final List<Category> categories = await _fetchCategories();
      return right(categories);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }
}
