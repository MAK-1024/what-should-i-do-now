// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;
import 'package:wsidappp/core/di/register_module.dart' as _i151;
import 'package:wsidappp/core/network/network_cubit.dart' as _i178;
import 'package:wsidappp/core/network/network_info.dart' as _i739;
import 'package:wsidappp/core/network/network_info_impl.dart' as _i108;
import 'package:wsidappp/core/notifications/fcm_service.dart' as _i989;
import 'package:wsidappp/core/notifications/task_reminder_service.dart'
    as _i988;
import 'package:wsidappp/core/services/notification_service.dart' as _i1002;
import 'package:wsidappp/core/settings/app_settings_cubit.dart' as _i977;
import 'package:wsidappp/features/app_update/data/repositories/app_update_repository_impl.dart'
    as _i724;
import 'package:wsidappp/features/app_update/domain/repositories/app_update_repository.dart'
    as _i316;
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_cubit.dart'
    as _i1111;
import 'package:wsidappp/features/auth/data/repositories/auth_repository_impl.dart'
    as _i899;
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart'
    as _i847;
import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart'
    as _i877;
import 'package:wsidappp/features/auth/domain/usecases/resend_sign_up_otp_use_case.dart'
    as _i561;
import 'package:wsidappp/features/auth/domain/usecases/reset_password_with_otp_use_case.dart'
    as _i267;
import 'package:wsidappp/features/auth/domain/usecases/send_password_reset_otp_use_case.dart'
    as _i355;
import 'package:wsidappp/features/auth/domain/usecases/sign_in_use_case.dart'
    as _i689;
import 'package:wsidappp/features/auth/domain/usecases/sign_in_with_apple_use_case.dart'
    as _i1110;
import 'package:wsidappp/features/auth/domain/usecases/sign_in_with_google_use_case.dart'
    as _i1061;
import 'package:wsidappp/features/auth/domain/usecases/sign_out_use_case.dart'
    as _i432;
import 'package:wsidappp/features/auth/domain/usecases/sign_up_use_case.dart'
    as _i653;
import 'package:wsidappp/features/auth/domain/usecases/update_password_use_case.dart'
    as _i384;
import 'package:wsidappp/features/auth/domain/usecases/update_recovered_password_use_case.dart'
    as _i3;
import 'package:wsidappp/features/auth/domain/usecases/verify_recovery_otp_use_case.dart'
    as _i655;
import 'package:wsidappp/features/auth/domain/usecases/verify_sign_up_otp_use_case.dart'
    as _i77;
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart'
    as _i95;
import 'package:wsidappp/features/categories/data/repositories/category_repository_impl.dart'
    as _i837;
import 'package:wsidappp/features/challenges/data/repositories/challenges_repository_impl.dart'
    as _i1101;
import 'package:wsidappp/features/challenges/domain/repositories/challenges_repository.dart'
    as _i1102;
import 'package:wsidappp/features/challenges/presentation/cubit/challenges_cubit.dart'
    as _i1103;
import 'package:wsidappp/features/journal/data/repositories/journal_repository_impl.dart'
    as _i1104;
import 'package:wsidappp/features/journal/data/repositories/notebook_repository_impl.dart'
    as _i1107;
import 'package:wsidappp/features/journal/domain/repositories/journal_repository.dart'
    as _i1105;
import 'package:wsidappp/features/journal/domain/repositories/notebook_repository.dart'
    as _i1108;
import 'package:wsidappp/features/journal/presentation/cubit/journal_cubit.dart'
    as _i1106;
import 'package:wsidappp/features/journal/presentation/cubit/notebook_cubit.dart'
    as _i1109;
import 'package:wsidappp/features/planner/data/repositories/planner_repository_impl.dart'
    as _i1112;
import 'package:wsidappp/features/planner/domain/repositories/planner_repository.dart'
    as _i1113;
import 'package:wsidappp/features/planner/presentation/cubit/planner_cubit.dart'
    as _i1114;
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart'
    as _i890;
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart'
    as _i751;
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart'
    as _i187;
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart'
    as _i656;
import 'package:wsidappp/features/categories/domain/usecases/restore_default_categories_use_case.dart'
    as _i815;
import 'package:wsidappp/features/categories/domain/usecases/update_category_use_case.dart'
    as _i901;
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart'
    as _i1051;
import 'package:wsidappp/features/focus/data/focus_session_store.dart' as _i519;
import 'package:wsidappp/features/profile/data/repositories/profile_repository_impl.dart'
    as _i132;
import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart'
    as _i1016;
import 'package:wsidappp/features/profile/domain/usecases/delete_account_use_case.dart'
    as _i321;
import 'package:wsidappp/features/profile/domain/usecases/update_profile_use_case.dart'
    as _i90;
import 'package:wsidappp/features/profile/domain/usecases/upload_avatar_use_case.dart'
    as _i790;
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart'
    as _i676;
import 'package:wsidappp/features/stats/domain/usecases/calculate_streak_and_stats_use_case.dart'
    as _i994;
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart'
    as _i135;
import 'package:wsidappp/features/suggestion/data/repositories/suggestion_repository_impl.dart'
    as _i105;
import 'package:wsidappp/features/suggestion/domain/repositories/suggestion_repository.dart'
    as _i529;
import 'package:wsidappp/features/suggestion/domain/usecases/get_random_suggestion_use_case.dart'
    as _i237;
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_cubit.dart'
    as _i242;
import 'package:wsidappp/features/tasks/data/repositories/task_repository_impl.dart'
    as _i799;
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart'
    as _i468;
import 'package:wsidappp/features/tasks/domain/usecases/complete_task_use_case.dart'
    as _i956;
import 'package:wsidappp/features/tasks/domain/usecases/create_task_use_case.dart'
    as _i1068;
import 'package:wsidappp/features/tasks/domain/usecases/delete_task_use_case.dart'
    as _i717;
import 'package:wsidappp/features/tasks/domain/usecases/get_active_task_use_case.dart'
    as _i94;
import 'package:wsidappp/features/tasks/domain/usecases/get_tasks_use_case.dart'
    as _i133;
import 'package:wsidappp/features/tasks/domain/usecases/return_task_to_pool_use_case.dart'
    as _i990;
import 'package:wsidappp/features/tasks/domain/usecases/take_task_use_case.dart'
    as _i1026;
import 'package:wsidappp/features/tasks/domain/usecases/update_task_use_case.dart'
    as _i606;
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart'
    as _i992;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i994.CalculateStreakAndStatsUseCase>(
      () => const _i994.CalculateStreakAndStatsUseCase(),
    );
    gh.lazySingleton<_i454.SupabaseClient>(() => registerModule.supabaseClient);
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i988.TaskReminderService>(
      () => _i988.TaskReminderService(),
    );
    gh.lazySingleton<_i519.FocusSessionStore>(() => _i519.FocusSessionStore());
    gh.lazySingleton<_i316.AppUpdateRepository>(
      () => _i724.AppUpdateRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i1111.MaintenanceCubit>(
      () => _i1111.MaintenanceCubit(gh<_i316.AppUpdateRepository>()),
    );
    gh.lazySingleton<_i989.FcmService>(
      () => _i989.FcmService(
        gh<_i454.SupabaseClient>(),
        gh<_i316.AppUpdateRepository>(),
      ),
    );
    gh.lazySingleton<_i529.SuggestionRepository>(
      () => _i105.SuggestionRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i237.GetRandomSuggestionUseCase>(
      () => _i237.GetRandomSuggestionUseCase(gh<_i529.SuggestionRepository>()),
    );
    gh.lazySingleton<_i468.TaskRepository>(
      () => _i799.TaskRepositoryImpl(
        gh<_i454.SupabaseClient>(),
        gh<_i988.TaskReminderService>(),
      ),
    );
    gh.lazySingleton<_i1016.ProfileRepository>(
      () => _i132.ProfileRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i847.AuthRepository>(
      () => _i899.AuthRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i877.GetCurrentProfileUseCase>(
      () => _i877.GetCurrentProfileUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i561.ResendSignUpOtpUseCase>(
      () => _i561.ResendSignUpOtpUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i267.ResetPasswordWithOtpUseCase>(
      () => _i267.ResetPasswordWithOtpUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i355.SendPasswordResetOtpUseCase>(
      () => _i355.SendPasswordResetOtpUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i689.SignInUseCase>(
      () => _i689.SignInUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i1061.SignInWithGoogleUseCase>(
      () => _i1061.SignInWithGoogleUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i432.SignOutUseCase>(
      () => _i432.SignOutUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i653.SignUpUseCase>(
      () => _i653.SignUpUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i384.UpdatePasswordUseCase>(
      () => _i384.UpdatePasswordUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i3.UpdateRecoveredPasswordUseCase>(
      () => _i3.UpdateRecoveredPasswordUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i655.VerifyRecoveryOtpUseCase>(
      () => _i655.VerifyRecoveryOtpUseCase(gh<_i847.AuthRepository>()),
    );
    gh.factory<_i77.VerifySignUpOtpUseCase>(
      () => _i77.VerifySignUpOtpUseCase(gh<_i847.AuthRepository>()),
    );
    gh.lazySingleton<_i890.CategoryRepository>(
      () => _i837.CategoryRepositoryImpl(
        gh<_i454.SupabaseClient>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i815.RestoreDefaultCategoriesUseCase>(
      () =>
          _i815.RestoreDefaultCategoriesUseCase(gh<_i890.CategoryRepository>()),
    );
    gh.factory<_i751.CreateCategoryUseCase>(
      () => _i751.CreateCategoryUseCase(gh<_i890.CategoryRepository>()),
    );
    gh.factory<_i187.DeleteCategoryUseCase>(
      () => _i187.DeleteCategoryUseCase(gh<_i890.CategoryRepository>()),
    );
    gh.factory<_i656.GetCategoriesUseCase>(
      () => _i656.GetCategoriesUseCase(gh<_i890.CategoryRepository>()),
    );
    gh.factory<_i901.UpdateCategoryUseCase>(
      () => _i901.UpdateCategoryUseCase(gh<_i890.CategoryRepository>()),
    );
    gh.factory<_i1051.CategoryCubit>(
      () => _i1051.CategoryCubit(
        gh<_i656.GetCategoriesUseCase>(),
        gh<_i751.CreateCategoryUseCase>(),
        gh<_i187.DeleteCategoryUseCase>(),
        gh<_i901.UpdateCategoryUseCase>(),
        gh<_i847.AuthRepository>(),
        gh<_i815.RestoreDefaultCategoriesUseCase>(),
      ),
    );
    gh.lazySingleton<_i1002.NotificationService>(
      () => _i1002.NotificationService(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i956.CompleteTaskUseCase>(
      () => _i956.CompleteTaskUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i1068.CreateTaskUseCase>(
      () => _i1068.CreateTaskUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i717.DeleteTaskUseCase>(
      () => _i717.DeleteTaskUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i94.GetActiveTaskUseCase>(
      () => _i94.GetActiveTaskUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i133.GetTasksUseCase>(
      () => _i133.GetTasksUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i990.ReturnTaskToPoolUseCase>(
      () => _i990.ReturnTaskToPoolUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i1026.TakeTaskUseCase>(
      () => _i1026.TakeTaskUseCase(gh<_i468.TaskRepository>()),
    );
    gh.factory<_i606.UpdateTaskUseCase>(
      () => _i606.UpdateTaskUseCase(gh<_i468.TaskRepository>()),
    );
    gh.lazySingleton<_i739.NetworkInfo>(
      () => _i108.NetworkInfoImpl(gh<_i895.Connectivity>()),
    );
    gh.factory<_i992.TaskListCubit>(
      () => _i992.TaskListCubit(
        gh<_i133.GetTasksUseCase>(),
        gh<_i1068.CreateTaskUseCase>(),
        gh<_i606.UpdateTaskUseCase>(),
        gh<_i717.DeleteTaskUseCase>(),
        gh<_i1026.TakeTaskUseCase>(),
        gh<_i956.CompleteTaskUseCase>(),
        gh<_i990.ReturnTaskToPoolUseCase>(),
        gh<_i1002.NotificationService>(),
      ),
    );
    gh.factory<_i321.DeleteAccountUseCase>(
      () => _i321.DeleteAccountUseCase(gh<_i1016.ProfileRepository>()),
    );
    gh.factory<_i90.UpdateProfileUseCase>(
      () => _i90.UpdateProfileUseCase(gh<_i1016.ProfileRepository>()),
    );
    gh.factory<_i790.UploadAvatarUseCase>(
      () => _i790.UploadAvatarUseCase(gh<_i1016.ProfileRepository>()),
    );
    gh.lazySingleton<_i178.NetworkCubit>(
      () => _i178.NetworkCubit(gh<_i739.NetworkInfo>()),
    );
    gh.lazySingleton<_i977.AppSettingsCubit>(
      () => _i977.AppSettingsCubit(
        gh<_i460.SharedPreferences>(),
        gh<_i1002.NotificationService>(),
      ),
    );
    gh.lazySingleton<_i135.StreakStatsCubit>(
      () => _i135.StreakStatsCubit(
        gh<_i468.TaskRepository>(),
        gh<_i890.CategoryRepository>(),
        gh<_i519.FocusSessionStore>(),
        gh<_i994.CalculateStreakAndStatsUseCase>(),
      ),
    );
    gh.factory<_i242.SuggestionCubit>(
      () => _i242.SuggestionCubit(
        gh<_i237.GetRandomSuggestionUseCase>(),
        gh<_i94.GetActiveTaskUseCase>(),
        gh<_i1026.TakeTaskUseCase>(),
        gh<_i956.CompleteTaskUseCase>(),
        gh<_i990.ReturnTaskToPoolUseCase>(),
        gh<_i1002.NotificationService>(),
      ),
    );
    gh.lazySingleton<_i1102.ChallengesRepository>(
      () => _i1101.ChallengesRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i1103.ChallengesCubit>(
      () => _i1103.ChallengesCubit(gh<_i1102.ChallengesRepository>()),
    );
    gh.lazySingleton<_i1105.JournalRepository>(
      () => _i1104.JournalRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i1106.JournalCubit>(
      () => _i1106.JournalCubit(gh<_i1105.JournalRepository>()),
    );
    gh.lazySingleton<_i1108.NotebookRepository>(
      () => _i1107.NotebookRepositoryImpl(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i1109.NotebookCubit>(
      () => _i1109.NotebookCubit(gh<_i1108.NotebookRepository>()),
    );
    gh.lazySingleton<_i1113.PlannerRepository>(
      () => _i1112.PlannerRepositoryImpl(
        gh<_i454.SupabaseClient>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.factory<_i1114.PlannerCubit>(
      () => _i1114.PlannerCubit(gh<_i1113.PlannerRepository>()),
    );
    gh.lazySingleton<_i1110.SignInWithAppleUseCase>(
      () => _i1110.SignInWithAppleUseCase(gh<_i847.AuthRepository>()),
    );
    gh.lazySingleton<_i95.AuthCubit>(
      () => _i95.AuthCubit(
        gh<_i689.SignInUseCase>(),
        gh<_i653.SignUpUseCase>(),
        gh<_i432.SignOutUseCase>(),
        gh<_i877.GetCurrentProfileUseCase>(),
        gh<_i77.VerifySignUpOtpUseCase>(),
        gh<_i561.ResendSignUpOtpUseCase>(),
        gh<_i355.SendPasswordResetOtpUseCase>(),
        gh<_i267.ResetPasswordWithOtpUseCase>(),
        gh<_i384.UpdatePasswordUseCase>(),
        gh<_i847.AuthRepository>(),
        gh<_i655.VerifyRecoveryOtpUseCase>(),
        gh<_i3.UpdateRecoveredPasswordUseCase>(),
        gh<_i1061.SignInWithGoogleUseCase>(),
        gh<_i1110.SignInWithAppleUseCase>(),
      ),
    );
    gh.factory<_i676.ProfileCubit>(
      () => _i676.ProfileCubit(
        gh<_i877.GetCurrentProfileUseCase>(),
        gh<_i90.UpdateProfileUseCase>(),
        gh<_i321.DeleteAccountUseCase>(),
        gh<_i790.UploadAvatarUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i151.RegisterModule {}
