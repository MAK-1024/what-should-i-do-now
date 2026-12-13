import 'package:wsidappp/core/error/supabase_error_mapper.dart';
import 'package:wsidappp/core/errors/failure.dart';

/// Centralized mapper that converts Supabase, HTTP, and connectivity errors
/// into clean, user-friendly [Failure] domain objects. Free of `dart:io` so
/// it runs on every platform, including the web.
Failure handleSupabaseError(Object error) => SupabaseErrorMapper.map(error);
