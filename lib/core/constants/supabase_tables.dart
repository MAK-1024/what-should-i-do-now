/// Supabase table and RPC function name constants.
///
/// Use these instead of raw strings throughout the data layer to avoid
/// typos and make future renames a single-point change.
abstract final class SupabaseTables {
  // ── Tables ──────────────────────────────────────────────────────────────
  static const String profiles = 'profiles';
  static const String categories = 'categories';
  static const String tasks = 'tasks';
  static const String appConfig = 'app_config';
  static const String pushTokens = 'push_tokens';
  static const String challenges = 'challenges';
  static const String challengeMembers = 'challenge_members';
  static const String challengeCheckins = 'challenge_checkins';
  static const String journalEntries = 'journal_entries';
  static const String notebookPages = 'notebook_pages';
  static const String timeBlocks = 'time_blocks';

  // ── RPC Functions ────────────────────────────────────────────────────────
  static const String getRandomTaskSuggestion = 'get_random_task_suggestion';
  static const String deleteUserAccount = 'delete_user_account';
}
