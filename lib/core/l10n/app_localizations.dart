import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Dictionary-backed localization for English (`en`), Arabic (`ar`, RTL) and
/// Italian (`it`). Consume via the `context.l10n` extension.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('it'),
  ];

  static const String fallbackLanguageCode = 'en';

  static bool isSupported(String languageCode) => supportedLocales.any(
    (Locale locale) => locale.languageCode == languageCode,
  );

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(Localizations.localeOf(context));

  String _t(String key) {
    final String languageCode = isSupported(locale.languageCode)
        ? locale.languageCode
        : fallbackLanguageCode;
    final String? value =
        _dictionary[languageCode]?[key] ??
        _dictionary[fallbackLanguageCode]?[key];
    assert(value != null, 'Missing localization key: $key');
    return value ?? key;
  }

  // ── Brand ─────────────────────────────────────────────────────────────────
  String get appTitle => _t('appTitle');
  String get brandHeader => _t('brandHeader');

  // ── Home / Decider ────────────────────────────────────────────────────────
  String get stuckInTasks => _t('stuckInTasks');
  String get weWillPickTask => _t('weWillPickTask');
  String get cantDecideTitle => _t('cantDecideTitle');
  String get cantDecideSubtitle => _t('cantDecideSubtitle');
  String get pickForMe => _t('pickForMe');
  String get pickingForYou => _t('pickingForYou');
  String get pickingForYouSubtitle => _t('pickingForYouSubtitle');
  String get taskDescription => _t('taskDescription');
  String get heresYourPick => _t('heresYourPick');
  String get readyToStart => _t('readyToStart');
  String get startNow => _t('startNow');
  String get pickAnother => _t('pickAnother');
  String get suggestTask => _t('suggestTask');
  String get doIt => _t('doIt');
  String get rollAgain => _t('rollAgain');
  String get pendingTasks => _t('pendingTasks');
  String get viewAll => _t('viewAll');
  String get keepMomentum => _t('keepMomentum');
  String get noPendingTasks => _t('noPendingTasks');
  String get noTasksYet => _t('noTasksYet');
  String get noTasksYetSubtitle => _t('noTasksYetSubtitle');
  String get allCategoriesFilter => _t('allCategoriesFilter');
  String get filterByCategoryHint => _t('filterByCategoryHint');
  String get noTasksInCategoryTitle => _t('noTasksInCategoryTitle');
  String get noTasksInCategorySubtitle => _t('noTasksInCategorySubtitle');
  String get showAllCategories => _t('showAllCategories');
  String get addTasks => _t('addTasks');
  String get tryAgain => _t('tryAgain');
  String get openLink => _t('openLink');
  String taskCount(int count) => count == 1
      ? _t('taskCountOne')
      : _t('taskCountMany').replaceAll('{n}', '$count');
  String get priorityHigh => _t('priorityHigh');
  String get priorityMedium => _t('priorityMedium');
  String get priorityLow => _t('priorityLow');
  String get priority => _t('priority');
  String get statusHelperPending => _t('statusHelperPending');
  String get statusHelperInProgress => _t('statusHelperInProgress');
  String get statusHelperCompleted => _t('statusHelperCompleted');
  String get deleteTask => _t('deleteTask');
  String deleteTaskConfirm(String title) =>
      _t('deleteTaskConfirm').replaceAll('{title}', title);
  String get activeTaskExists => _t('activeTaskExists');
  String get noTasksMatch => _t('noTasksMatch');
  String get clearSearch => _t('clearSearch');
  String get close => _t('close');
  String get taskTitle => _t('taskTitle');
  String get taskTitleRequired => _t('taskTitleRequired');
  String get category => _t('category');
  String get estimatedMinutes => _t('estimatedMinutes');
  String get positiveNumber => _t('positiveNumber');
  String get link => _t('link');
  String get notesLabel => _t('notesLabel');
  String get saveChanges => _t('saveChanges');
  String get saveFailed => _t('saveFailed');
  String get edit => _t('edit');
  String joinedOn(String date) => _t('joinedOn').replaceAll('{date}', date);
  String get accountAndInfo => _t('accountAndInfo');
  String get profileUpdated => _t('profileUpdated');
  String get notificationsSubtitle => _t('notificationsSubtitle');
  String get newTask => _t('newTask');
  String get couldNotOpenLink => _t('couldNotOpenLink');
  String get noPendingTasksShort => _t('noPendingTasksShort');
  String get uncategorized => _t('uncategorized');
  String minutesLong(int minutes) =>
      _t('minutesLong').replaceAll('{n}', '$minutes');
  String minutesShort(int minutes) =>
      _t('minutesShort').replaceAll('{n}', '$minutes');

  // ── Tasks ─────────────────────────────────────────────────────────────────
  String get yourList => _t('yourList');
  String get myTasks => _t('myTasks');
  String get addTask => _t('addTask');
  String get addTaskTitle => _t('addTaskTitle');
  String get addTaskSubtitle => _t('addTaskSubtitle');
  String get taskTitleLabel => _t('taskTitleLabel');
  String get taskNotesLabel => _t('taskNotesLabel');
  String get taskNotesHint => _t('taskNotesHint');
  String get selectCategoryLabel => _t('selectCategoryLabel');
  String get durationLabel => _t('durationLabel');
  String get addTaskButton => _t('addTaskButton');
  String get taskTitleRequiredError => _t('taskTitleRequiredError');
  String get pendingTaskLimitReached => _t('pendingTaskLimitReached');
  String get taskAddedSuccess => _t('taskAddedSuccess');
  String get addATask => _t('addATask');
  String get searchTasks => _t('searchTasks');
  String get pending => _t('pending');
  String get inProgress => _t('inProgress');
  String get completed => _t('completed');
  String get all => _t('all');
  String get status => _t('status');
  String get startTask => _t('startTask');
  String get returnToPending => _t('returnToPending');
  String get markCompleted => _t('markCompleted');
  String get reopenTask => _t('reopenTask');
  String get editTask => _t('editTask');
  String get screenAddTask => _t('screenAddTask');
  String get screenEditTask => _t('screenEditTask');
  String get toDo => _t('toDo');
  String get done => _t('done');
  String get filterYourTasks => _t('filterYourTasks');
  String get filterYourTasksSubtitle => _t('filterYourTasksSubtitle');
  String get resetFilter => _t('resetFilter');
  String get apply => _t('apply');
  String get noCompletedTasks => _t('noCompletedTasks');
  String get noCompletedTasksSubtitle => _t('noCompletedTasksSubtitle');
  String get noTaskInProgress => _t('noTaskInProgress');
  String get noTaskInProgressSubtitle => _t('noTaskInProgressSubtitle');
  String get suggestTaskAction => _t('suggestTaskAction');
  String get activeTaskLimitWarningTitle => _t('activeTaskLimitWarningTitle');
  String get activeTaskLimitWarningMessage =>
      _t('activeTaskLimitWarningMessage');
  String get screenTaskDetails => _t('screenTaskDetails');
  String get taskNameLabel => _t('taskNameLabel');
  String get taskNamePlaceholder => _t('taskNamePlaceholder');
  String get keepItShort => _t('keepItShort');
  String get notesPlaceholder => _t('notesPlaceholder');
  String get pasteLinkPlaceholder => _t('pasteLinkPlaceholder');
  String get saveTask => _t('saveTask');
  String get timeNeeded => _t('timeNeeded');
  String get taskDetailsSection => _t('taskDetailsSection');
  String get createdAtLabel => _t('createdAtLabel');
  String get startTimer => _t('startTimer');
  String get markDone => _t('markDone');
  String get setTimer => _t('setTimer');
  String get timer => _t('timer');
  String get taskDone => _t('taskDone');
  String get exitTask => _t('exitTask');
  String get pause => _t('pause');
  String get resume => _t('resume');
  String get stop => _t('stop');
  String get stopTimerConfirmTitle => _t('stopTimerConfirmTitle');
  String get stopTimerConfirmMessage => _t('stopTimerConfirmMessage');
  String get stopTimerConfirmAction => _t('stopTimerConfirmAction');
  String get keepTimerAction => _t('keepTimerAction');
  String get start => _t('start');
  String get needTimedFocusSession => _t('needTimedFocusSession');
  String get setYourPreference => _t('setYourPreference');
  String get hours => _t('hours');
  String get minutes => _t('minutes');
  String get seconds => _t('seconds');
  String get completedIn => _t('completedIn');
  String get completedOn => _t('completedOn');
  String get focusSessionComplete => _t('focusSessionComplete');
  String get focusSessionCompleteSubtitle => _t('focusSessionCompleteSubtitle');
  String get reset => _t('reset');
  String get enterDuration => _t('enterDuration');
  String get tapToEditTime => _t('tapToEditTime');
  String get setLabel => _t('set');
  String get streak => _t('streak');
  String daysStreak(int count) => count == 1
      ? _t('dayStreakOne')
      : _t('daysStreakMany').replaceAll('{n}', '$count');
  String get streakAndStats => _t('streakAndStats');
  String get thisWeek => _t('thisWeek');
  String get lastWeek => _t('lastWeek');
  String get tasksCompleted => _t('tasksCompleted');
  String get totalFocusTime => _t('totalFocusTime');
  String get mostProductiveCategory => _t('mostProductiveCategory');
  String get estimatedVsActual => _t('estimatedVsActual');
  String get longestStreak => _t('longestStreak');
  String get noActivityOnDay => _t('noActivityOnDay');
  String completedOnDate(String date) =>
      _t('completedOnDate').replaceAll('{date}', date);
  String get focusSessionLabel => _t('focusSessionLabel');
  String get noTimedTasksYet => _t('noTimedTasksYet');
  String get noCategoryDataYet => _t('noCategoryDataYet');
  String get estimatedAvgLabel => _t('estimatedAvgLabel');
  String get actualAvgLabel => _t('actualAvgLabel');
  String get repeat => _t('repeat');
  String get repeatNone => _t('repeatNone');
  String get repeatDaily => _t('repeatDaily');
  String get repeatWeekly => _t('repeatWeekly');
  String get repeatMonthly => _t('repeatMonthly');
  String returnsOn(String date) => _t('returnsOn').replaceAll('{date}', date);
  String get recurringTaskReadyTitle => _t('recurringTaskReadyTitle');
  String recurringTaskReadyBody(String title) =>
      _t('recurringTaskReadyBody').replaceAll('{title}', title);
  String get continueWithGoogle => _t('continueWithGoogle');
  String get continueWithApple => _t('continueWithApple');
  String get appleSignInCancelled => _t('appleSignInCancelled');
  String get appleSignInFailed => _t('appleSignInFailed');
  String get orDivider => _t('orDivider');
  String get googleSignInCancelled => _t('googleSignInCancelled');
  String get googleSignInFailed => _t('googleSignInFailed');
  List<String> get shortWeekdays => <String>[
        _t('wkMo'),
        _t('wkTu'),
        _t('wkWe'),
        _t('wkTh'),
        _t('wkFr'),
        _t('wkSa'),
        _t('wkSu'),
      ];
  String formatCompletedDuration(int totalSeconds) {
    final int safeSeconds = totalSeconds < 1 ? 1 : totalSeconds;
    if (safeSeconds < 60) {
      return _t('durationSecondsFull').replaceAll('{s}', '$safeSeconds');
    }
    final int totalMinutes = (safeSeconds / 60).round().clamp(1, 999999);
    if (totalMinutes < 60) {
      if (totalMinutes == 1) return _t('durationOneMinuteFull');
      return _t('durationMinutesFull').replaceAll('{m}', '$totalMinutes');
    }
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    if (m == 0) {
      return _t('durationHoursOnly').replaceAll('{h}', '$h');
    }
    return _t('durationHoursMinutes')
        .replaceAll('{h}', '$h')
        .replaceAll('{m}', '$m');
  }
  String get chipPriorityHigh => _t('chipPriorityHigh');
  String get chipPriorityMedium => _t('chipPriorityMedium');
  String get chipPriorityLow => _t('chipPriorityLow');
  String durationPreset(int minutes) =>
      _t('durationPreset').replaceAll('{n}', '$minutes');
  String get durationOneHour => _t('durationOneHour');
  String get customDurationTitle => _t('customDurationTitle');
  String get customDurationHint => _t('customDurationHint');
  String get deleteTaskAction => _t('deleteTaskAction');
  String get notesSection => _t('notesSection');
  String get linkSection => _t('linkSection');
  String get savedLink => _t('savedLink');
  String get notes => _t('notes');
  String get tasks => _t('tasks');
  String get decide => _t('decide');

  // ── Categories ────────────────────────────────────────────────────────────
  String get categories => _t('categories');
  String get addCategory => _t('addCategory');
  String get editCategory => _t('editCategory');
  String get newCategory => _t('newCategory');
  String get createCategory => _t('createCategory');
  String get deleteCategory => _t('deleteCategory');
  String get categoryName => _t('categoryName');
  String get categoryNameRequired => _t('categoryNameRequired');
  String get colorTag => _t('colorTag');
  String get noCategoriesTitle => _t('noCategoriesTitle');
  String get noCategoriesBody => _t('noCategoriesBody');
  String deleteCategoryConfirm(String name, {int? taskCount}) {
    if (taskCount != null && taskCount > 0) {
      return _t('deleteCategoryConfirmWithCount')
          .replaceAll('{name}', name)
          .replaceAll('{count}', '$taskCount');
    }
    return _t('deleteCategoryConfirm').replaceAll('{name}', name);
  }
  String get restoreDefaultCategories => _t('restoreDefaultCategories');
  String get restoreDefaultCategoriesMessage =>
      _t('restoreDefaultCategoriesMessage');
  String get defaultCategoriesRestored => _t('defaultCategoriesRestored');
  String get chooseAColor => _t('chooseAColor');
  String get chooseAnIcon => _t('chooseAnIcon');
  String get preview => _t('preview');
  String get saveCategory => _t('saveCategory');
  String get categoryNameLabel => _t('categoryNameLabel');
  String get categoryNamePlaceholder => _t('categoryNamePlaceholder');
  String categoryCount(int count) => count == 1
      ? _t('categoryCountOne')
      : _t('categoryCountMany').replaceAll('{n}', '$count');
  String categoriesSummary(int categoryCount, int taskCount) =>
      '${this.categoryCount(categoryCount)} · ${this.taskCount(taskCount)}';

  // ── Profile & Settings ────────────────────────────────────────────────────
  String get profile => _t('profile');
  String get settings => _t('settings');
  String get menuWelcome => _t('menuWelcome');
  String get focus => _t('focus');
  String get focusComingSoon => _t('focusComingSoon');
  String get preferences => _t('preferences');
  String get about => _t('about');
  String get aboutNameMeaningTitle => _t('aboutNameMeaningTitle');
  String get aboutNameMeaningBody => _t('aboutNameMeaningBody');
  String get account => _t('account');
  String get editDisplayName => _t('editDisplayName');
  String get editProfile => _t('editProfile');
  String get chooseYourAvatar => _t('chooseYourAvatar');
  String get chooseFromGallery => _t('chooseFromGallery');
  String get customizeYourJourney => _t('customizeYourJourney');
  String get displayName => _t('displayName');
  String get enterYourName => _t('enterYourName');
  String get nameCannotBeEmpty => _t('nameCannotBeEmpty');
  String get nameTooShort => _t('nameTooShort');
  String get pushNotifications => _t('pushNotifications');
  String get notificationPermissionTitle => _t('notificationPermissionTitle');
  String get notificationPermissionBody => _t('notificationPermissionBody');
  String get allowNotifications => _t('allowNotifications');
  String get notNow => _t('notNow');
  String get reminderTime => _t('reminderTime');
  String get enabled => _t('enabled');
  String get disabled => _t('disabled');
  String get theme => _t('theme');
  String get themeSystem => _t('themeSystem');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get language => _t('language');
  String get aboutApp => _t('aboutApp');
  String get aboutAppDescription => _t('aboutAppDescription');
  String get aboutAppTitle => _t('aboutAppTitle');
  String get aboutAppTagline => _t('aboutAppTagline');
  String versionBuildBadge(String version, String buildNumber) =>
      _t('versionBuildBadge')
          .replaceAll('{version}', version)
          .replaceAll('{build}', buildNumber);
  String get aboutMissionTitle => _t('aboutMissionTitle');
  String get aboutMissionBody => _t('aboutMissionBody');
  String get aboutLinksTitle => _t('aboutLinksTitle');
  String get rateShareApp => _t('rateShareApp');
  String get rateShareAppSubtitle => _t('rateShareAppSubtitle');
  String get sendFeedback => _t('sendFeedback');
  String get sendFeedbackSubtitle => _t('sendFeedbackSubtitle');
  String get openSourceLicenses => _t('openSourceLicenses');
  String get aboutCopyright => _t('aboutCopyright');
  String get logOut => _t('logOut');
  String get logOutConfirm => _t('logOutConfirm');
  String get logOutTitle => _t('logOutTitle');
  String get logOutSubtitle => _t('logOutSubtitle');
  String get logoutButton => _t('logoutButton');
  String get deleteAccount => _t('deleteAccount');
  String get deleteAccountSubtitle => _t('deleteAccountSubtitle');
  String get deleteAccountConfirm => _t('deleteAccountConfirm');

  // ── Auth ──────────────────────────────────────────────────────────────────
  String get signIn => _t('signIn');
  String get signUp => _t('signUp');
  String get email => _t('email');
  String get password => _t('password');
  String get createAccount => _t('createAccount');
  String get alreadyHaveAccount => _t('alreadyHaveAccount');
  String get dontHaveAccount => _t('dontHaveAccount');
  String get enterDisplayNamePrompt => _t('enterDisplayNamePrompt');
  String get enterEmailPrompt => _t('enterEmailPrompt');
  String get passwordTooShort => _t('passwordTooShort');

  // ── Legal ─────────────────────────────────────────────────────────────────
  String get privacyPolicy => _t('privacyPolicy');
  String get termsOfService => _t('termsOfService');

  /// Must contain [termsOfService] and [privacyPolicy] verbatim so they can
  /// be rendered as tappable links.
  String get authLegalDisclaimer => _t('authLegalDisclaimer');

  // ── Forms & Dialogs ───────────────────────────────────────────────────────
  String get noCategoriesAvailable => _t('noCategoriesAvailable');
  String get createCategoryFirst => _t('createCategoryFirst');
  String get gotIt => _t('gotIt');
  String get addNewTask => _t('addNewTask');
  String get taskTitleHint => _t('taskTitleHint');
  String get categoryHint => _t('categoryHint');
  String get minutesHint => _t('minutesHint');
  String get urlHint => _t('urlHint');
  String get descriptionOptional => _t('descriptionOptional');
  String get descriptionHint => _t('descriptionHint');
  String get deleteCategoryTooltip => _t('deleteCategoryTooltip');

  // ── Onboarding ──────────────────────────────────────────────────────────
  String get onboardingTitle1 => _t('onboardingTitle1');
  String get onboardingSubtitle1 => _t('onboardingSubtitle1');
  String get onboardingTitle2 => _t('onboardingTitle2');
  String get onboardingSubtitle2 => _t('onboardingSubtitle2');
  String get onboardingTitle3 => _t('onboardingTitle3');
  String get onboardingSubtitle3 => _t('onboardingSubtitle3');
  String get skip => _t('skip');
  String get next => _t('next');
  String get getStarted => _t('getStarted');

  // ── Auth — Login ──────────────────────────────────────────────────────────
  String get welcomeBack => _t('welcomeBack');
  String get logInSubtitle => _t('logInSubtitle');
  String get emailLabel => _t('emailLabel');
  String get passwordLabel => _t('passwordLabel');
  String get forgotPassword => _t('forgotPassword');
  String get logInButton => _t('logInButton');
  String get newHere => _t('newHere');
  String get createAccountLink => _t('createAccountLink');

  // ── Auth — Register ───────────────────────────────────────────────────────
  String get createAccountTitle => _t('createAccountTitle');
  String get createAccountSubtitle => _t('createAccountSubtitle');
  String get nameLabel => _t('nameLabel');
  String get createPasswordLabel => _t('createPasswordLabel');
  String get createAccountButton => _t('createAccountButton');
  String get nameFieldPlaceholder => _t('nameFieldPlaceholder');
  String get emailFieldPlaceholder => _t('emailFieldPlaceholder');
  String get alreadyHaveAccountLink => _t('alreadyHaveAccountLink');
  String get logInLink => _t('logInLink');
  String get verifyEmailTitle => _t('verifyEmailTitle');
  String verifyEmailSubtitle(String email) =>
      _t('verifyEmailSubtitle').replaceAll('{email}', email);
  String get otpCodeLabel => _t('otpCodeLabel');
  String get otpCodeInvalid => _t('otpCodeInvalid');
  String get verifyCodeButton => _t('verifyCodeButton');
  String get resendCodeButton => _t('resendCodeButton');
  String get systemDefault => _t('systemDefault');
  String get repeatStartDateTime => _t('repeatStartDateTime');
  String get pickDate => _t('pickDate');
  String get pickTime => _t('pickTime');
  String resendCodeCooldown(int seconds) =>
      _t('resendCodeCooldown').replaceAll('{s}', '$seconds');
  String get codeSentToast => _t('codeSentToast');
  String get forgotPasswordTitle => _t('forgotPasswordTitle');
  String get forgotPasswordSubtitle => _t('forgotPasswordSubtitle');
  String get sendCodeButton => _t('sendCodeButton');
  String get resetPasswordTitle => _t('resetPasswordTitle');
  String resetPasswordSubtitle(String email) =>
      _t('resetPasswordSubtitle').replaceAll('{email}', email);
  String get newPasswordLabel => _t('newPasswordLabel');
  String get confirmPasswordLabel => _t('confirmPasswordLabel');
  String get passwordsDoNotMatch => _t('passwordsDoNotMatch');
  String get resetPasswordButton => _t('resetPasswordButton');
  String get passwordResetSuccessToast => _t('passwordResetSuccessToast');
  String get changePassword => _t('changePassword');
  String get changePasswordSubtitle => _t('changePasswordSubtitle');
  String get currentPasswordLabel => _t('currentPasswordLabel');
  String get currentPasswordRequired => _t('currentPasswordRequired');
  String get updatePasswordButton => _t('updatePasswordButton');
  String get passwordUpdatedSuccess => _t('passwordUpdatedSuccess');
  String get updatePasswordTitle => _t('updatePasswordTitle');
  String get confirmNewPasswordLabel => _t('confirmNewPasswordLabel');
  String get wrongCurrentPasswordError => _t('wrongCurrentPasswordError');
  String get samePasswordError => _t('samePasswordError');
  String get passwordMin8Chars => _t('passwordMin8Chars');
  String get invalidEmailError => _t('invalidEmailError');
  String get enterPasswordPrompt => _t('enterPasswordPrompt');
  String get resetNewPasswordSubtitle => _t('resetNewPasswordSubtitle');
  String recoveryOtpSentSubtitle(String email) =>
      _t('recoveryOtpSentSubtitle').replaceAll('{email}', email);

  // ── Friendly Errors ───────────────────────────────────────────────────────
  String get errorInvalidOrExpiredOtp => _t('errorInvalidOrExpiredOtp');
  String get errorInvalidCredentials => _t('errorInvalidCredentials');
  String get errorEmailAlreadyInUse => _t('errorEmailAlreadyInUse');
  String get errorWeakPassword => _t('errorWeakPassword');
  String get errorSamePassword => _t('errorSamePassword');
  String get errorRateLimitExceeded => _t('errorRateLimitExceeded');
  String get errorUserNotFound => _t('errorUserNotFound');
  String get errorNetworkOffline => _t('errorNetworkOffline');
  String get errorServer => _t('errorServer');
  String get errorUnexpected => _t('errorUnexpected');

  // ── Splash ────────────────────────────────────────────────────────────────
  String get whatShouldIDo => _t('whatShouldIDo');

  // ── Force Update ──────────────────────────────────────────────────────────
  String get forceUpdateTitle => _t('forceUpdateTitle');
  String get forceUpdateSubtitle => _t('forceUpdateSubtitle');
  String get maintenanceDefaultTitle => _t('maintenanceDefaultTitle');
  String get maintenanceDefaultMessage => _t('maintenanceDefaultMessage');
  String get notificationsSectionTitle => _t('notificationsSectionTitle');
  String get dailyReminderTitle => _t('dailyReminderTitle');
  String get dailyReminderDefaultMsg => _t('dailyReminderDefaultMsg');
  String get journalReminderTitle => _t('journalReminderTitle');
  String get journalReminderDefaultMsg => _t('journalReminderDefaultMsg');
  String get customMessageLabel => _t('customMessageLabel');
  String get reminderSavedSuccess => _t('reminderSavedSuccess');
  String get dailyPlanner => _t('dailyPlanner');
  String get plannerToday => _t('plannerToday');
  String get plannerUnscheduled => _t('plannerUnscheduled');
  String get plannerWindDown => _t('plannerWindDown');
  String get plannerNewBlock => _t('plannerNewBlock');
  String get plannerBlockTitleHint => _t('plannerBlockTitleHint');
  String get plannerTypeTask => _t('plannerTypeTask');
  String get plannerTypeHabit => _t('plannerTypeHabit');
  String get plannerTypeFocus => _t('plannerTypeFocus');
  String get plannerDurationMins => _t('plannerDurationMins');
  String get plannerStartFocus => _t('plannerStartFocus');
  String get plannerReturnUnscheduled => _t('plannerReturnUnscheduled');
  String get plannerDragHint => _t('plannerDragHint');
  String get updateNowButton => _t('updateNowButton');
  String versionTransitionLabel(String current, String latest) =>
      _t('versionTransitionLabel')
          .replaceAll('{current}', current)
          .replaceAll('{latest}', latest);

  // ── Common ────────────────────────────────────────────────────────────────
  String get retry => _t('retry');
  String get offlineTitle => _t('offlineTitle');
  String get offlineSubtitle => _t('offlineSubtitle');
  String get somethingWentWrong => _t('somethingWentWrong');
  String get cancel => _t('cancel');
  String get cancelButton => _t('cancelButton');
  String get save => _t('save');
  String get confirm => _t('confirm');
  String get delete => _t('delete');

  // ── Challenges ────────────────────────────────────────────────────────────
  String get challenges => _t('challenges');
  String get createChallenge => _t('createChallenge');
  String get joinWithCode => _t('joinWithCode');
  String get challengeTitleLabel => _t('challengeTitleLabel');
  String get challengeTitleHint => _t('challengeTitleHint');
  String get challengeTitleRequired => _t('challengeTitleRequired');
  String get targetMinutesOptional => _t('targetMinutesOptional');
  String get startDate => _t('startDate');
  String get endDate => _t('endDate');
  String get inviteCode => _t('inviteCode');
  String get inviteCodeHint => _t('inviteCodeHint');
  String get inviteCodeInvalid => _t('inviteCodeInvalid');
  String get inviteCodeCopied => _t('inviteCodeCopied');
  String get checkInToday => _t('checkInToday');
  String get checkedInToday => _t('checkedInToday');
  String get blindRevealTodayTitle => _t('blindRevealTodayTitle');
  String get blindRevealHint => _t('blindRevealHint');
  String get youLabel => _t('youLabel');
  String get pastDaysReveal => _t('pastDaysReveal');
  String get noChallengesTitle => _t('noChallengesTitle');
  String get noChallengesSubtitle => _t('noChallengesSubtitle');
  String get signInRequiredChallenges => _t('signInRequiredChallenges');
  String get signInRequiredChallengesSubtitle =>
      _t('signInRequiredChallengesSubtitle');
  String get challengeCreatedSuccess => _t('challengeCreatedSuccess');
  String get challengeJoinedSuccess => _t('challengeJoinedSuccess');
  String get checkedInSuccess => _t('checkedInSuccess');
  String membersCountLabel(int count) =>
      _t('membersCountLabel').replaceAll('{count}', '$count');
  String get blindModeToggleTitle => _t('blindModeToggleTitle');
  String get blindModeToggleSubtitle => _t('blindModeToggleSubtitle');
  String get mysteryModeBadge => _t('mysteryModeBadge');
  String get liveProgressTodayTitle => _t('liveProgressTodayTitle');
  String get deleteChallenge => _t('deleteChallenge');
  String get leaveChallenge => _t('leaveChallenge');
  String get deleteChallengeConfirmMessage =>
      _t('deleteChallengeConfirmMessage');
  String get leaveChallengeConfirmMessage =>
      _t('leaveChallengeConfirmMessage');
  String get challengeDeletedSuccess => _t('challengeDeletedSuccess');
  String get challengeLeftSuccess => _t('challengeLeftSuccess');

  // ── Daily Journal ─────────────────────────────────────────────────────────
  String get dailyJournal => _t('dailyJournal');
  String get journalDidWellPrompt => _t('journalDidWellPrompt');
  String get journalFailedBecausePrompt => _t('journalFailedBecausePrompt');
  String get journalFixTomorrowPrompt => _t('journalFixTomorrowPrompt');
  String get journalDidWellHint => _t('journalDidWellHint');
  String get journalFailedBecauseHint => _t('journalFailedBecauseHint');
  String get journalFixTomorrowHint => _t('journalFixTomorrowHint');
  String get writeTodaysEntry => _t('writeTodaysEntry');
  String get editEntry => _t('editEntry');
  String get saveEntry => _t('saveEntry');
  String get entrySavedSuccess => _t('entrySavedSuccess');
  String get entryDeletedSuccess => _t('entryDeletedSuccess');
  String get deleteEntryConfirm => _t('deleteEntryConfirm');
  String get pastEntries => _t('pastEntries');
  String get noJournalEntryYet => _t('noJournalEntryYet');
  String get noJournalEntrySubtitle => _t('noJournalEntrySubtitle');
  String get shareAsImage => _t('shareAsImage');
  String get shareAsText => _t('shareAsText');
  String get journalEmptyFieldError => _t('journalEmptyFieldError');
  String get journalFooterTagline => _t('journalFooterTagline');
  String get journalSharedFrom => _t('journalSharedFrom');
  String get signInRequiredJournal => _t('signInRequiredJournal');
  String get signInRequiredJournalSubtitle =>
      _t('signInRequiredJournalSubtitle');
  String get journalModeQuickDaily => _t('journalModeQuickDaily');
  String get journalModeNotebook => _t('journalModeNotebook');
  String get notebookNewPage => _t('notebookNewPage');
  String get notebookTitleHint => _t('notebookTitleHint');
  String get notebookContentHint => _t('notebookContentHint');
  String get notebookEmptyTitle => _t('notebookEmptyTitle');
  String get notebookEmptySubtitle => _t('notebookEmptySubtitle');
  String get notebookCreateFirstPage => _t('notebookCreateFirstPage');
  String get notebookPageWord => _t('notebookPageWord');
  String get notebookDeletePageConfirm => _t('notebookDeletePageConfirm');
  String get notebookPageDeleted => _t('notebookPageDeleted');
  String get notebookSaving => _t('notebookSaving');
  String get notebookSaved => _t('notebookSaved');

  static const Map<String, Map<String, String>>
  _dictionary = <String, Map<String, String>>{
    'en': <String, String>{
      'appTitle': "Da'oob - دَؤوب",
      'brandHeader': 'What should\nI do now?',
      'stuckInTasks': 'stuck in your tasks?',
      'weWillPickTask': 'we will pick a task for you',
      'cantDecideTitle': "Can't decide? We've got you!",
      'cantDecideSubtitle':
          "We'll pick one of your tasks at random, you can skip the endless.",
      'pickForMe': 'pick for me',
      'pickingForYou': 'picking for you…',
      'pickingForYouSubtitle': 'hang tight while we find your task',
      'taskDescription': 'task description',
      'heresYourPick': "here's your pick",
      'readyToStart': 'ready to start?',
      'startNow': 'start now',
      'pickAnother': 'pick another',
      'suggestTask': 'suggest a task 🔀',
      'doIt': 'Do it 😊',
      'rollAgain': 'roll again 🔄',
      'pendingTasks': 'Pending Tasks',
      'viewAll': 'View all',
      'keepMomentum': 'Keep the momentum going',
      'noPendingTasks': 'No pending tasks found. Add tasks to get started!',
      'noTasksYet': 'no tasks ... yet!',
      'noTasksYetSubtitle': "Add some tasks and let's get things rolling!",
      'allCategoriesFilter': 'all',
      'filterByCategoryHint': 'pick from',
      'noTasksInCategoryTitle': 'no tasks in this category yet',
      'noTasksInCategorySubtitle':
          'Add a task to this category or switch back to all categories to roll.',
      'showAllCategories': 'show all categories',
      'addTasks': 'Add Tasks',
      'tryAgain': 'Try Again',
      'openLink': 'Open link',
      'taskCountOne': '1 task',
      'taskCountMany': '{n} tasks',
      'priorityHigh': 'High priority',
      'priorityMedium': 'Medium priority',
      'priorityLow': 'Low priority',
      'priority': 'Priority',
      'statusHelperPending': 'This task is ready for a future selection.',
      'statusHelperInProgress':
          'Keep going when it feels right. Your progress is saved.',
      'statusHelperCompleted':
          'Need another pass? Reopen it whenever you\'re ready.',
      'deleteTask': 'Delete Task',
      'deleteTaskConfirm': 'Are you sure you want to delete "{title}"?',
      'activeTaskExists':
          'You already have a task in progress. Finish or return it first.',
      'noTasksMatch': 'No tasks match your filters.',
      'clearSearch': 'Clear search',
      'close': 'Close',
      'taskTitle': 'Task title',
      'taskTitleRequired': 'Please enter a task title',
      'category': 'Category',
      'estimatedMinutes': 'Est. minutes',
      'positiveNumber': 'Enter a positive number',
      'link': 'Link',
      'notesLabel': 'Notes',
      'saveChanges': 'Save changes',
      'saveFailed': 'Couldn\'t save changes. Please try again.',
      'edit': 'Edit',
      'joinedOn': 'Joined {date}',
      'accountAndInfo': 'Account & Info',
      'profileUpdated': 'Profile updated',
      'notificationsSubtitle': 'Reminders for your active task',
      'newTask': 'New task',
      'couldNotOpenLink': 'Could not open link',
      'noPendingTasksShort': 'Nothing pending. Add a task to get started.',
      'uncategorized': 'Uncategorized',
      'minutesLong': '{n} mins',
      'minutesShort': '{n} min',
      'yourList': 'YOUR LIST',
      'myTasks': 'My Tasks',
      'addTask': '+ Add Task',
      'addTaskTitle': 'add a task',
      'addTaskSubtitle': "what's been sitting on your mind?",
      'taskTitleLabel': 'task title',
      'taskNotesLabel': 'notes (optional)',
      'taskNotesHint': 'add quick context or a tiny reminder...',
      'selectCategoryLabel': 'category',
      'durationLabel': 'estimated time',
      'addTaskButton': 'add task',
      'taskTitleRequiredError': 'Please enter a task title',
      'pendingTaskLimitReached':
          'You already have 2 pending tasks. Complete or start one before adding another so you stay focused!',
      'taskAddedSuccess': 'Task added!',
      'addATask': 'add a task',
      'searchTasks': 'Search tasks',
      'pending': 'Pending',
      'inProgress': 'In Progress',
      'completed': 'Completed',
      'all': 'All',
      'status': 'Status',
      'startTask': 'Start task',
      'returnToPending': 'Return to Pending',
      'markCompleted': 'Mark completed',
      'reopenTask': 'Reopen task',
      'editTask': 'edit task',
      'screenAddTask': 'add task',
      'screenEditTask': 'edit task',
      'toDo': 'to do',
      'done': 'done',
      'filterYourTasks': 'filter your tasks',
      'filterYourTasksSubtitle': 'find your tasks easily',
      'resetFilter': 'reset filter',
      'apply': 'apply',
      'noCompletedTasks': 'no completed tasks',
      'noCompletedTasksSubtitle':
          'finished tasks show up here. let\'s get to it!',
      'noTaskInProgress': 'you don\'t have a task in progress',
      'noTaskInProgressSubtitle': 'choose a task or roll for a suggestion',
      'suggestTaskAction': 'suggest task',
      'activeTaskLimitWarningTitle': 'one task at a time!',
      'activeTaskLimitWarningMessage': 'You already have a task in progress. Complete it first before picking another one.',
      'screenTaskDetails': 'task details',
      'taskNameLabel': 'task name',
      'taskNamePlaceholder': 'read 10 pages',
      'keepItShort': 'keep it short',
      'notesPlaceholder': 'no distractions while reading ...',
      'pasteLinkPlaceholder': 'paste a link',
      'saveTask': 'save task',
      'timeNeeded': 'time needed',
      'taskDetailsSection': 'details',
      'createdAtLabel': 'created',
      'startTimer': 'start timer',
      'markDone': 'mark done',
      'setTimer': 'set timer',
      'timer': 'timer',
      'taskDone': 'task done',
      'exitTask': 'exit task',
      'pause': 'pause',
      'resume': 'resume',
      'stop': 'stop',
      'start': 'start',
      'needTimedFocusSession': 'need a timed focus session?',
      'setYourPreference': 'set your preference',
      'hours': 'hours',
      'minutes': 'minutes',
      'seconds': 'seconds',
      'completedIn': 'completed in',
      'completedOn': 'completed on',
      'focusSessionComplete': 'focus session complete!',
      'focusSessionCompleteSubtitle': 'great job staying focused.',
      'reset': 'reset',
      'enterDuration': 'enter duration',
      'tapToEditTime': 'tap to type time',
      'set': 'set',
      'streak': 'Streak',
      'dayStreakOne': '1 day',
      'daysStreakMany': '{n} days',
      'streakAndStats': 'Streak & Statistics',
      'thisWeek': 'this week',
      'lastWeek': 'last week',
      'tasksCompleted': 'tasks completed',
      'totalFocusTime': 'total focus time',
      'mostProductiveCategory': 'most productive category',
      'estimatedVsActual': 'estimated vs. actual pace',
      'longestStreak': 'longest streak',
      'noActivityOnDay': 'No tasks or focus sessions completed on this day.',
      'completedOnDate': 'Completed on {date}',
      'focusSessionLabel': 'Focus session',
      'noTimedTasksYet': 'Complete timed tasks to see your estimated vs. actual pace.',
      'noCategoryDataYet': 'Complete tasks this week to see your top category.',
      'estimatedAvgLabel': 'estimated',
      'actualAvgLabel': 'actual',
      'repeat': 'repeat',
      'repeatNone': 'none',
      'repeatDaily': 'daily',
      'repeatWeekly': 'weekly',
      'repeatMonthly': 'monthly',
      'returnsOn': 'Returns {date}',
      'recurringTaskReadyTitle': 'Task Ready Again',
      'recurringTaskReadyBody': '"{title}" is back in your pending tasks!',
      'continueWithGoogle': 'Continue with Google',
      'continueWithApple': 'Sign in with Apple',
      'orDivider': 'or',
      'googleSignInCancelled': 'Google sign-in was cancelled.',
      'googleSignInFailed': 'Could not complete Google sign-in. Please try again.',
      'appleSignInCancelled': 'Apple sign-in was cancelled.',
      'appleSignInFailed': 'Could not complete Apple sign-in. Please try again.',
      'wkMo': 'Mo',
      'wkTu': 'Tu',
      'wkWe': 'We',
      'wkTh': 'Th',
      'wkFr': 'Fr',
      'wkSa': 'Sa',
      'wkSu': 'Su',
      'durationHoursMinutes': '{h} hr {m} mins',
      'durationHoursOnly': '{h} hr',
      'durationMinutesFull': '{m} minutes',
      'durationOneMinuteFull': '1 minute',
      'durationSecondsFull': '{s} seconds',
      'chipPriorityHigh': 'high',
      'chipPriorityMedium': 'medium',
      'chipPriorityLow': 'low',
      'durationPreset': '{n} min',
      'durationOneHour': '1 hr',
      'customDurationTitle': 'custom time',
      'customDurationHint': 'Minutes',
      'deleteTaskAction': 'delete task',
      'notesSection': 'notes',
      'linkSection': 'link',
      'savedLink': 'SAVED LINK',
      'notes': 'NOTES',
      'tasks': 'Tasks',
      'decide': 'Decide',
      'categories': 'categories',
      'addCategory': 'add category',
      'editCategory': 'edit category',
      'newCategory': 'add category',
      'createCategory': 'create category',
      'deleteCategory': 'Delete Category',
      'categoryName': 'Category Name',
      'categoryNameLabel': 'category name',
      'categoryNamePlaceholder': 'category name',
      'chooseAColor': 'choose a color',
      'chooseAnIcon': 'choose an icon',
      'preview': 'preview',
      'saveCategory': 'save category',
      'categoryCountOne': '1 category',
      'categoryCountMany': '{n} categories',
      'categoriesSummary': '{c} categories · {t} tasks',
      'categoryNameRequired': 'Please enter a category name',
      'colorTag': 'Color Tag',
      'noCategoriesTitle': 'No categories yet',
      'noCategoriesBody': 'Create categories to organize your tasks and streamline suggestions.',
      'deleteCategoryConfirm': 'Are you sure you want to delete "{name}"? All tasks inside this category will be permanently deleted.',
      'deleteCategoryConfirmWithCount': 'Are you sure you want to delete "{name}"? All {count} task(s) inside this category will be permanently deleted.',
      'restoreDefaultCategories': 'Restore Default Categories',
      'restoreDefaultCategoriesMessage':
          'This will re-add any missing starter categories without changing or duplicating your existing ones.',
      'defaultCategoriesRestored': 'Default categories restored',
      'profile': 'Profile',
      'settings': 'Settings',
      'menuWelcome': 'welcome,',
      'focus': 'Focus',
      'focusComingSoon': 'Focus mode is coming soon.',
      'preferences': 'Preferences',
      'about': 'About',
      'account': 'Account',
      'editDisplayName': 'Edit Display Name',
      'editProfile': 'edit profile',
      'chooseYourAvatar': 'choose your avatar,',
      'chooseFromGallery': 'Choose from gallery',
      'customizeYourJourney': 'customize your journey',
      'displayName': 'Display Name',
      'enterYourName': 'Enter your name',
      'nameCannotBeEmpty': 'Name cannot be empty.',
      'nameTooShort': 'Name must be at least 2 characters.',
      'pushNotifications': 'Push Notifications',
      'notificationPermissionTitle': 'Stay on track with reminders',
      'notificationPermissionBody': "Da'oob can send local reminders when a task timer ends and celebrate when you finish. You can change this anytime in Profile.",
      'allowNotifications': 'Allow notifications',
      'notNow': 'Not now',
      'reminderTime': 'Daily Reminder Time',
      'enabled': 'Enabled',
      'disabled': 'Disabled',
      'theme': 'Theme',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'language': 'Language',
      'aboutApp': 'About App',
      'aboutAppDescription':
          'A focused task decider that helps you pick what to work on next.',
      'aboutAppTitle': "Da'oob - دَؤوب",
      'aboutAppTagline': 'Calm, focused help for your next small step',
      'versionBuildBadge': 'Version {version} ({build})',
      'aboutMissionTitle': 'Our Mission',
      'aboutNameMeaningTitle': 'Why "Da\'oob" (دَؤوب)?',
      'aboutNameMeaningBody':
          'Da\'oob (دَؤوب) is an intensive classical Arabic adjective derived from the trilateral root d-ʾ-b (د أ ب), conveying tireless persistence, steady habit, and unwavering dedication.\n\nIn Al-Mu\'jam Al-Wasit (المعجم الوسيط), it is defined as "staying committed to a task and practicing it consistently without fading or losing momentum," while Ibn Manzur\'s Lisan Al-Arab (لسان العرب) ties the root to "consistent habit, devotion, and diligent effort."\n\nThat spirit is the heart of Da\'oob: turning daily indecision into calm, consistent progress—one focused session at a time.',
      'aboutMissionBody':
          "When everything feels urgent, choosing where to start can feel impossible. Da'oob gently clears away the noise—turning overwhelming to-do lists into calm, achievable next steps so you can move forward without decision fatigue.",
      'aboutLinksTitle': 'App & Links',
      'rateShareApp': 'Rate / Share App',
      'rateShareAppSubtitle': 'Visit or share wsidapp.vercel.app',
      'sendFeedback': 'Send Feedback / Contact Support',
      'sendFeedbackSubtitle': 'Tell us how we can make it calmer',
      'openSourceLicenses': 'Open-Source Licenses',
      'aboutCopyright': "© 2026 Da'oob - دَؤوب",
      'logOut': 'Log Out',
      'logOutConfirm': 'Are you sure you want to log out?',
      'logOutTitle': 'are you sure to log out?',
      'logOutSubtitle': 'Taking a little break? Your tasks will be right here when you come back.',
      'logoutButton': 'logout',
      'deleteAccount': 'Delete Account',
      'deleteAccountSubtitle': 'This action is permanent and cannot be undone.',
      'deleteAccountConfirm':
          'All your tasks, streaks, challenges, and journal/notebook entries will be permanently deleted. This action cannot be undone.',
      'signIn': 'Sign In',
      'signUp': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'createAccount': 'Create Account',
      'alreadyHaveAccount': 'Already have an account? Sign In',
      'dontHaveAccount': "Don't have an account? Sign Up",
      'enterDisplayNamePrompt': 'Please enter a display name',
      'enterEmailPrompt': 'Please enter your email',
      'passwordTooShort': 'Password must be at least 6 characters',
      'privacyPolicy': 'Privacy Policy',
      'termsOfService': 'Terms of Service',
      'authLegalDisclaimer': 'By continuing, you agree to our Terms of Service and Privacy Policy.',
      'noCategoriesAvailable': 'No categories available',
      'createCategoryFirst':
          'Please create at least one category before adding tasks.',
      'gotIt': 'Got it',
      'addNewTask': 'Add New Task',
      'taskTitleHint': 'e.g. Finish quarterly report',
      'categoryHint': 'e.g. Work, Health, Personal',
      'minutesHint': 'e.g. 25',
      'urlHint': 'https://...',
      'descriptionOptional': 'Description (optional)',
      'descriptionHint': 'Add context, subtasks, or reference notes...',
      'deleteCategoryTooltip': 'Delete Category',
      'retry': 'Retry',
      'forceUpdateTitle': 'time for a quick refresh!',
      'forceUpdateSubtitle':
          "A newer version of Da'oob is ready with important improvements. Please update to continue.",
      'updateNowButton': 'update now',
      'versionTransitionLabel': 'v{current} → v{latest}',
      'offlineTitle': "Looks like you're offline!",
      'offlineSubtitle': 'Looks like your internet connection took a little break. Check your connection and try again!',
      'somethingWentWrong': 'Something went wrong',
      'cancel': 'Cancel',
      'stopTimerConfirmTitle': 'Cancel timer?',
      'stopTimerConfirmMessage':
          'Are you sure you want to cancel the timer and continue the task without it?',
      'stopTimerConfirmAction': 'cancel timer',
      'keepTimerAction': 'keep timer',
      'cancelButton': 'cancel',
      'save': 'Save',
      'confirm': 'Confirm',
      'delete': 'Delete',
      'maintenanceDefaultTitle': 'Scheduled Maintenance',
      'maintenanceDefaultMessage':
          "We're making Da'oob even better. Please check back in a few minutes.",
      'notificationsSectionTitle': 'Notifications',
      'dailyReminderTitle': 'Daily Habit Reminder',
      'dailyReminderDefaultMsg': 'Time to check off your daily habits!',
      'journalReminderTitle': 'Journal Reminder',
      'journalReminderDefaultMsg': 'Take 2 minutes to reflect in your journal.',
      'customMessageLabel': 'Custom message (optional)',
      'reminderSavedSuccess': 'Reminder updated',
      'dailyPlanner': 'Daily Planner',
      'plannerToday': 'Today',
      'plannerUnscheduled': 'Unscheduled',
      'plannerWindDown': 'Wind-down',
      'plannerNewBlock': 'Schedule Time Block',
      'plannerBlockTitleHint': 'What will you focus on?',
      'plannerTypeTask': 'Task',
      'plannerTypeHabit': 'Habit',
      'plannerTypeFocus': 'Focus',
      'plannerDurationMins': 'Duration',
      'plannerStartFocus': 'Start Focus Timer',
      'plannerReturnUnscheduled': 'Unschedule',
      'plannerDragHint': 'Long-press & drag onto timeline, or tap slot',
      // Challenges
      'challenges': 'Challenges',
      'createChallenge': 'Create Challenge',
      'joinWithCode': 'Join with Code',
      'challengeTitleLabel': 'Challenge Title',
      'challengeTitleHint': 'e.g. Read 20 mins daily',
      'challengeTitleRequired': 'Please enter a challenge title',
      'targetMinutesOptional': 'Target Minutes (optional)',
      'startDate': 'Start Date',
      'endDate': 'End Date',
      'inviteCode': 'Invite Code',
      'inviteCodeHint': '6-character code',
      'inviteCodeInvalid': 'Please enter a valid 6-character code',
      'inviteCodeCopied': 'Invite code copied!',
      'checkInToday': 'Check in Today',
      'checkedInToday': 'Checked in today',
      'blindRevealTodayTitle': "Today's Blind Check-in",
      'blindRevealHint': 'Others reveal tomorrow',
      'youLabel': 'You',
      'pastDaysReveal': 'Past Days Reveal',
      'noChallengesTitle': 'No challenges yet',
      'noChallengesSubtitle':
          'Create an accountability challenge or join a friend with their 6-character invite code.',
      'signInRequiredChallenges': 'Sign in to join challenges',
      'signInRequiredChallengesSubtitle':
          'Accountability challenges sync with friends and reveal daily check-ins automatically.',
      'challengeCreatedSuccess': 'Challenge created!',
      'challengeJoinedSuccess': 'Joined challenge!',
      'checkedInSuccess': 'Checked in for today!',
      'membersCountLabel': '{count} members',
      'blindModeToggleTitle': 'Blind Reveal Mode',
      'blindModeToggleSubtitle': 'Hide check-ins until tomorrow',
      'mysteryModeBadge': 'Mystery Mode',
      'liveProgressTodayTitle': "Today's Progress",
      'deleteChallenge': 'Delete Challenge',
      'leaveChallenge': 'Leave Challenge',
      'deleteChallengeConfirmMessage':
          'Are you sure? Deleting this challenge will permanently remove it for all members.',
      'leaveChallengeConfirmMessage':
          'Are you sure you want to leave this challenge?',
      'challengeDeletedSuccess': 'Challenge deleted',
      'challengeLeftSuccess': 'Left challenge',
      // Daily Journal
      'dailyJournal': 'Daily Journal',
      'journalDidWellPrompt': 'Today I did well...',
      'journalFailedBecausePrompt': 'Today I failed because...',
      'journalFixTomorrowPrompt': 'One thing I will fix tomorrow...',
      'journalDidWellHint': 'Completed deep work, stayed consistent...',
      'journalFailedBecauseHint': 'Got distracted after lunch...',
      'journalFixTomorrowHint': 'Keep phone in another room...',
      'writeTodaysEntry': "Write Today's Entry",
      'editEntry': 'Edit Entry',
      'saveEntry': 'Save Entry',
      'entrySavedSuccess': 'Journal entry saved!',
      'entryDeletedSuccess': 'Journal entry deleted',
      'deleteEntryConfirm': 'Delete this journal entry permanently?',
      'pastEntries': 'Past Entries',
      'noJournalEntryYet': 'No entry for this day',
      'noJournalEntrySubtitle':
          'Capture what went well, what slipped, and one small fix for tomorrow.',
      'shareAsImage': 'Share as Image',
      'shareAsText': 'Share as Text',
      'journalEmptyFieldError': 'Please write at least one reflection before saving.',
      'journalFooterTagline': 'Every day is progress • كل يوم خطوة للأمام',
      'journalSharedFrom': "Shared from Da'oob | دَؤوب",
      'signInRequiredJournal': 'Sign in to open your journal',
      'signInRequiredJournalSubtitle':
          'Your daily reflections sync securely across devices.',
      'journalModeQuickDaily': 'Quick Daily',
      'journalModeNotebook': 'Notebook',
      'notebookNewPage': 'New Page',
      'notebookTitleHint': 'Page title (optional)...',
      'notebookContentHint': 'Write freely — thoughts, ideas, sketches...',
      'notebookEmptyTitle': 'Your notebook is empty',
      'notebookEmptySubtitle':
          'Open your first ruled page and write whatever is on your mind.',
      'notebookCreateFirstPage': 'Add First Page',
      'notebookPageWord': 'Page',
      'notebookDeletePageConfirm': 'Delete this notebook page permanently?',
      'notebookPageDeleted': 'Page deleted',
      'notebookSaving': 'Saving...',
      'notebookSaved': 'Saved',
      // Onboarding
      'onboardingTitle1': 'stuck on what to do?',
      'onboardingSubtitle1': 'Give it a spin and let us pick one task for you, no overthinking required.',
      'onboardingTitle2': 'clear your head',
      'onboardingSubtitle2': 'add everything on your mind, big or small, and organize tasks into simple categories.',
      'onboardingTitle3': 'one task at a time',
      'onboardingSubtitle3': 'Start your timer, focus on what\'s in front of you, and celebrate every small win.',
      'skip': 'skip',
      'next': 'next',
      'getStarted': 'get started',
      // Auth — Login
      'welcomeBack': 'welcome back',
      'logInSubtitle': 'log in to pick up where you left off',
      'emailLabel': 'email',
      'passwordLabel': 'password',
      'forgotPassword': 'forgot password?',
      'logInButton': 'log in',
      'newHere': 'new here? ',
      'createAccountLink': 'create account',
      // Auth — Register
      'createAccountTitle': 'create your account',
      'createAccountSubtitle': 'save the things you keep putting off',
      'nameLabel': 'name',
      'createPasswordLabel': 'create a password',
      'createAccountButton': 'create account',
      'nameFieldPlaceholder': 'your name',
      'emailFieldPlaceholder': 'name@example.com',
      'alreadyHaveAccountLink': 'already have an account? ',
      'logInLink': 'log in',
      'verifyEmailTitle': 'verify your email',
      'verifyEmailSubtitle':
          'We sent a 6-digit code to {email}. Enter it below to activate your account.',
      'otpCodeLabel': '6-digit code',
      'otpCodeInvalid': 'Please enter the 6-digit code',
      'verifyCodeButton': 'verify & continue',
      'resendCodeButton': 'resend code',
      'systemDefault': 'System',
      'repeatStartDateTime': 'Start date & time',
      'pickDate': 'Pick date',
      'pickTime': 'Pick time',
      'resendCodeCooldown': 'resend code in {s}s',
      'codeSentToast': 'A new 6-digit code has been sent!',
      'forgotPasswordTitle': 'forgot password?',
      'forgotPasswordSubtitle':
          "Enter your email and we'll send you a 6-digit reset code.",
      'sendCodeButton': 'send code',
      'resetPasswordTitle': 'reset your password',
      'resetPasswordSubtitle':
          'Enter the 6-digit code sent to {email} and choose a new password.',
      'newPasswordLabel': 'new password',
      'confirmPasswordLabel': 'confirm new password',
      'passwordsDoNotMatch': 'Passwords do not match',
      'resetPasswordButton': 'reset password',
      'passwordResetSuccessToast': 'Password reset successfully!',
      'changePassword': 'change password',
      'changePasswordSubtitle': 'Update your account password',
      'currentPasswordLabel': 'current password',
      'currentPasswordRequired': 'Please enter your current password',
      'updatePasswordButton': 'update password',
      'passwordUpdatedSuccess': 'Password updated successfully!',
      'updatePasswordTitle': 'update password',
      'confirmNewPasswordLabel': 'confirm new password',
      'wrongCurrentPasswordError': 'Current password is incorrect.',
      'samePasswordError':
          'New password should be different from your current password.',
      'passwordMin8Chars': 'Password must be at least 8 characters',
      'invalidEmailError': 'Please enter a valid email address',
      'enterPasswordPrompt': 'Please enter your password',
      'resetNewPasswordSubtitle':
          'Choose a strong new password for your account.',
      'recoveryOtpSentSubtitle': 'Enter the 6-digit code sent to {email}.',
      'errorInvalidOrExpiredOtp':
          'That verification code is incorrect or has expired. Please request a new code and try again.',
      'errorInvalidCredentials':
          'Incorrect email or password. Please check your details and try again.',
      'errorEmailAlreadyInUse':
          'An account with this email already exists. Try logging in instead.',
      'errorWeakPassword':
          'Please choose a stronger password with at least 8 characters.',
      'errorSamePassword':
          'New password should be different from your current password.',
      'errorRateLimitExceeded':
          'Too many requests. Please wait a moment before trying again.',
      'errorUserNotFound':
          'Your session is no longer valid. Please sign in again.',
      'errorNetworkOffline':
          'Unable to connect. Please check your internet connection and try again.',
      'errorServer':
          'Something went wrong while syncing your data. Please try again.',
      'errorUnexpected': 'Something went wrong. Please try again.',
      // Splash
      'whatShouldIDo': 'What should I do?',
    },
    'ar': <String, String>{
      'appTitle': "Da'oob - دَؤوب",
      'brandHeader': 'ماذا يجب\nأن أفعل الآن؟',
      'stuckInTasks': 'عالق في مهامك؟',
      'weWillPickTask': 'سنختار لك مهمة',
      'cantDecideTitle': 'لا تستطيع أن تقرر؟ نحن هنا لمساعدتك!',
      'cantDecideSubtitle': 'سنختار لك إحدى مهامك عشوائياً لتتجاوز التردد.',
      'pickForMe': 'اختر لي',
      'pickingForYou': 'نختار لك الآن…',
      'pickingForYouSubtitle': 'انتظر قليلاً بينما نجد مهمتك',
      'taskDescription': 'وصف المهمة',
      'heresYourPick': 'إليك ما اخترناه لك',
      'readyToStart': 'مستعد للبدء؟',
      'startNow': 'ابدأ الآن',
      'pickAnother': 'اختر مهمة أخرى',
      'suggestTask': 'اقترح مهمة 🔀',
      'doIt': 'افعلها 😊',
      'rollAgain': 'جرّب مجدداً 🔄',
      'pendingTasks': 'المهام المعلقة',
      'viewAll': 'عرض الكل',
      'keepMomentum': 'حافظ على الزخم',
      'noPendingTasks': 'لا توجد مهام معلقة. أضف مهام للبدء!',
      'noTasksYet': 'لا توجد مهام ... حتى الآن!',
      'noTasksYetSubtitle': 'أضف بعض المهام ولنبدأ بالعمل!',
      'allCategoriesFilter': 'الكل',
      'filterByCategoryHint': 'اختر من',
      'noTasksInCategoryTitle': 'لا توجد مهام في هذه الفئة بعد',
      'noTasksInCategorySubtitle':
          'أضف مهمة إلى هذه الفئة أو ارجع إلى جميع الفئات للاختيار.',
      'showAllCategories': 'عرض كل الفئات',
      'addTasks': 'إضافة مهام',
      'tryAgain': 'حاول مرة أخرى',
      'openLink': 'فتح الرابط',
      'taskCountOne': 'مهمة واحدة',
      'taskCountMany': '{n} مهام',
      'priorityHigh': 'أولوية عالية',
      'priorityMedium': 'أولوية متوسطة',
      'priorityLow': 'أولوية منخفضة',
      'priority': 'الأولوية',
      'statusHelperPending': 'هذه المهمة جاهزة لاختيار قادم.',
      'statusHelperInProgress':
          'تابع عندما تشعر بأن الوقت مناسب. تقدّمك محفوظ.',
      'statusHelperCompleted': 'تحتاج إلى جولة أخرى؟ أعد فتحها متى شئت.',
      'deleteTask': 'حذف المهمة',
      'deleteTaskConfirm': 'هل أنت متأكد من حذف "{title}"؟',
      'activeTaskExists':
          'لديك مهمة قيد التنفيذ بالفعل. أنهِها أو أرجعها أولاً.',
      'noTasksMatch': 'لا توجد مهام تطابق عوامل التصفية.',
      'clearSearch': 'مسح البحث',
      'close': 'إغلاق',
      'taskTitle': 'عنوان المهمة',
      'taskTitleRequired': 'يرجى إدخال عنوان المهمة',
      'category': 'الفئة',
      'estimatedMinutes': 'الدقائق المقدّرة',
      'positiveNumber': 'أدخل رقماً موجباً',
      'link': 'الرابط',
      'notesLabel': 'ملاحظات',
      'saveChanges': 'حفظ التغييرات',
      'saveFailed': 'تعذّر حفظ التغييرات. حاول مرة أخرى.',
      'edit': 'تعديل',
      'joinedOn': 'انضم في {date}',
      'accountAndInfo': 'الحساب والمعلومات',
      'profileUpdated': 'تم تحديث الملف الشخصي',
      'notificationsSubtitle': 'تذكيرات لمهمتك الحالية',
      'newTask': 'مهمة جديدة',
      'couldNotOpenLink': 'تعذّر فتح الرابط',
      'noPendingTasksShort': 'لا شيء معلق. أضف مهمة للبدء.',
      'uncategorized': 'بدون فئة',
      'minutesLong': '{n} دقيقة',
      'minutesShort': '{n} د',
      'yourList': 'قائمتك',
      'myTasks': 'مهامي',
      'addTask': '+ إضافة مهمة',
      'addTaskTitle': 'أضف مهمة',
      'addTaskSubtitle': 'ما الذي يشغل بالك الآن؟',
      'taskTitleLabel': 'عنوان المهمة',
      'taskNotesLabel': 'ملاحظات (اختياري)',
      'taskNotesHint': 'أضف سياقاً سريعاً أو تذكيراً بسيطاً...',
      'selectCategoryLabel': 'الفئة',
      'durationLabel': 'الوقت المقدر',
      'addTaskButton': 'إضافة مهمة',
      'taskTitleRequiredError': 'يرجى إدخال عنوان المهمة',
      'pendingTaskLimitReached':
          'لديك مهمتان معلقتان بالفعل. أنجز أو ابدأ إحداهما قبل إضافة المزيد للحفاظ على تركيزك!',
      'taskAddedSuccess': 'تمت إضافة المهمة!',
      'addATask': 'إضافة مهمة',
      'searchTasks': 'البحث في المهام',
      'pending': 'معلقة',
      'inProgress': 'قيد التنفيذ',
      'completed': 'مكتملة',
      'all': 'الكل',
      'status': 'الحالة',
      'startTask': 'ابدأ المهمة',
      'returnToPending': 'إرجاع إلى المعلقة',
      'markCompleted': 'وضع علامة مكتملة',
      'reopenTask': 'إعادة فتح المهمة',
      'editTask': 'تعديل المهمة',
      'screenAddTask': 'إضافة مهمة',
      'screenEditTask': 'تعديل المهمة',
      'toDo': 'قيد الانتظار',
      'done': 'مكتملة',
      'filterYourTasks': 'فلترة مهامك',
      'filterYourTasksSubtitle': 'اعثر على مهامك بسهولة',
      'resetFilter': 'إعادة تعيين الفلتر',
      'apply': 'تطبيق',
      'noCompletedTasks': 'لا توجد مهام مكتملة',
      'noCompletedTasksSubtitle': 'المهام المنجزة تظهر هنا. فلنبدأ الإنجاز!',
      'noTaskInProgress': 'لا توجد لديك مهمة قيد التنفيذ',
      'noTaskInProgressSubtitle': 'اختر مهمة أو اطلب اقتراحاً',
      'suggestTaskAction': 'اقترح مهمة',
      'activeTaskLimitWarningTitle': 'مهمة واحدة في كل مرة!',
      'activeTaskLimitWarningMessage':
          'لديك مهمة قيد التنفيذ حالياً. أكملها أولاً قبل اختيار مهمة أخرى.',
      'screenTaskDetails': 'تفاصيل المهمة',
      'taskNameLabel': 'اسم المهمة',
      'taskNamePlaceholder': 'اقرأ 10 صفحات',
      'keepItShort': 'اجعلها قصيرة',
      'notesPlaceholder': 'بدون مشتتات أثناء القراءة ...',
      'pasteLinkPlaceholder': 'الصق رابطاً',
      'saveTask': 'حفظ المهمة',
      'timeNeeded': 'الوقت المطلوب',
      'taskDetailsSection': 'التفاصيل',
      'createdAtLabel': 'تاريخ الإنشاء',
      'startTimer': 'بدء المؤقت',
      'markDone': 'وضع علامة منجزة',
      'setTimer': 'ضبط المؤقت',
      'timer': 'المؤقت',
      'taskDone': 'تمت المهمة',
      'exitTask': 'الخروج من المهمة',
      'pause': 'إيقاف مؤقت',
      'resume': 'استئناف',
      'stop': 'إيقاف',
      'start': 'ابدأ',
      'needTimedFocusSession': 'هل تحتاج إلى جلسة تركيز مؤقتة؟',
      'setYourPreference': 'حدد تفضيلاتك',
      'hours': 'ساعات',
      'minutes': 'دقائق',
      'seconds': 'ثوانٍ',
      'completedIn': 'أُنجزت في',
      'completedOn': 'أُنجزت بتاريخ',
      'focusSessionComplete': 'اكتملت جلسة التركيز!',
      'focusSessionCompleteSubtitle': 'عمل رائع في الحفاظ على تركيزك.',
      'reset': 'إعادة ضبط',
      'enterDuration': 'أدخل المدة',
      'tapToEditTime': 'اضغط لكتابة الوقت',
      'set': 'تعيين',
      'streak': 'سلسلة الإنجاز',
      'dayStreakOne': 'يوم واحد',
      'daysStreakMany': '{n} أيام',
      'streakAndStats': 'السلسلة والإحصائيات',
      'thisWeek': 'هذا الأسبوع',
      'lastWeek': 'الأسبوع الماضي',
      'tasksCompleted': 'المهام المنجزة',
      'totalFocusTime': 'إجمالي وقت التركيز',
      'mostProductiveCategory': 'الفئة الأكثر إنتاجية',
      'estimatedVsActual': 'الوقت المقدر مقابل الفعلي',
      'longestStreak': 'أطول سلسلة',
      'noActivityOnDay': 'لا توجد مهام أو جلسات تركيز مكتملة في هذا اليوم.',
      'completedOnDate': 'مكتمل في {date}',
      'focusSessionLabel': 'جلسة تركيز',
      'noTimedTasksYet': 'أكمل مهاماً بمؤقت لرؤية مقارنة الوقت المقدر بالفعلي.',
      'noCategoryDataYet': 'أكمل مهاماً هذا الأسبوع لرؤية الفئة الأعلى.',
      'estimatedAvgLabel': 'المقدر',
      'actualAvgLabel': 'الفعلي',
      'repeat': 'التكرار',
      'repeatNone': 'بدون',
      'repeatDaily': 'يومياً',
      'repeatWeekly': 'أسبوعياً',
      'repeatMonthly': 'شهرياً',
      'returnsOn': 'تعود في {date}',
      'recurringTaskReadyTitle': 'مهمة جاهزة مجدداً',
      'recurringTaskReadyBody': 'عادت "{title}" إلى مهامك المعلقة!',
      'continueWithGoogle': 'المتابعة باستخدام Google',
      'continueWithApple': 'تسجيل الدخول باستخدام Apple',
      'orDivider': 'أو',
      'googleSignInCancelled': 'تم إلغاء تسجيل الدخول عبر Google.',
      'googleSignInFailed': 'تعذّر إكمال تسجيل الدخول عبر Google. يرجى المحاولة مرة أخرى.',
      'appleSignInCancelled': 'تم إلغاء تسجيل الدخول عبر Apple.',
      'appleSignInFailed': 'تعذّر إكمال تسجيل الدخول عبر Apple. يرجى المحاولة مرة أخرى.',
      'wkMo': 'إث',
      'wkTu': 'ثل',
      'wkWe': 'أر',
      'wkTh': 'خم',
      'wkFr': 'جم',
      'wkSa': 'سب',
      'wkSu': 'أح',
      'durationHoursMinutes': '{h} س {m} د',
      'durationHoursOnly': '{h} س',
      'durationMinutesFull': '{m} دقيقة',
      'durationOneMinuteFull': 'دقيقة واحدة',
      'durationSecondsFull': '{s} ثانية',
      'chipPriorityHigh': 'عالية',
      'chipPriorityMedium': 'متوسطة',
      'chipPriorityLow': 'منخفضة',
      'durationPreset': '{n} د',
      'durationOneHour': '1 س',
      'customDurationTitle': 'وقت مخصص',
      'customDurationHint': 'بالدقائق',
      'deleteTaskAction': 'حذف المهمة',
      'notesSection': 'ملاحظات',
      'linkSection': 'رابط',
      'savedLink': 'الرابط المحفوظ',
      'notes': 'ملاحظات',
      'tasks': 'المهام',
      'decide': 'قرّر',
      'categories': 'الفئات',
      'addCategory': 'إضافة فئة',
      'editCategory': 'تعديل الفئة',
      'newCategory': 'فئة جديدة',
      'createCategory': 'إنشاء فئة',
      'deleteCategory': 'حذف الفئة',
      'categoryName': 'اسم الفئة',
      'categoryNameRequired': 'يرجى إدخال اسم الفئة',
      'colorTag': 'لون الوسم',
      'noCategoriesTitle': 'لا توجد فئات بعد',
      'noCategoriesBody': 'أنشئ فئات لتنظيم مهامك وتحسين الاقتراحات.',
      'deleteCategoryConfirm': 'هل أنت متأكد من حذف "{name}"؟ سيتم حذف جميع المهام الموجودة داخل هذه الفئة نهائياً.',
      'deleteCategoryConfirmWithCount': 'هل أنت متأكد من حذف "{name}"؟ سيتم حذف جميع المهام ({count}) الموجودة داخل هذه الفئة نهائياً.',
      'restoreDefaultCategories': 'استعادة الفئات الافتراضية',
      'restoreDefaultCategoriesMessage':
          'سيتم إعادة إضافة أي فئات افتراضية مفقودة دون تغيير أو تكرار فئاتك الحالية.',
      'defaultCategoriesRestored': 'تمت استعادة الفئات الافتراضية',
      'categoryNameLabel': 'اسم الفئة',
      'categoryNamePlaceholder': 'اسم الفئة',
      'chooseAColor': 'اختر لوناً',
      'chooseAnIcon': 'اختر أيقونة',
      'preview': 'معاينة',
      'saveCategory': 'حفظ الفئة',
      'categoryCountOne': 'فئة واحدة',
      'categoryCountMany': '{n} فئات',
      'categoriesSummary': '{c} فئات · {t} مهام',
      'profile': 'الملف الشخصي',
      'settings': 'الإعدادات',
      'menuWelcome': 'مرحباً،',
      'focus': 'تركيز',
      'focusComingSoon': 'وضع التركيز قريباً.',
      'preferences': 'التفضيلات',
      'about': 'حول',
      'account': 'الحساب',
      'editDisplayName': 'تعديل الاسم المعروض',
      'editProfile': 'تعديل الملف الشخصي',
      'chooseYourAvatar': 'اختر صورتك الرمزية،',
      'chooseFromGallery': 'اختر من المعرض',
      'customizeYourJourney': 'خصّص رحلتك',
      'displayName': 'الاسم المعروض',
      'enterYourName': 'أدخل اسمك',
      'nameCannotBeEmpty': 'لا يمكن أن يكون الاسم فارغاً.',
      'nameTooShort': 'يجب أن يتكون الاسم من حرفين على الأقل.',
      'pushNotifications': 'الإشعارات الفورية',
      'notificationPermissionTitle': 'ابقَ على المسار مع التذكيرات',
      'notificationPermissionBody': 'يمكن لتطبيق دَؤوب إرسال تذكيرات محلية عند انتهاء مؤقت المهمة والاحتفال عند الإنجاز. يمكنك تغيير ذلك في أي وقت من الملف الشخصي.',
      'allowNotifications': 'السماح بالإشعارات',
      'notNow': 'ليس الآن',
      'reminderTime': 'وقت التذكير اليومي',
      'enabled': 'مفعّلة',
      'disabled': 'معطّلة',
      'theme': 'المظهر',
      'themeSystem': 'النظام',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'language': 'اللغة',
      'aboutApp': 'عن التطبيق',
      'aboutAppDescription':
          'تطبيق تركيز يساعدك على اختيار ما تعمل عليه تالياً.',
      'aboutAppTitle': "Da'oob - دَؤوب",
      'aboutAppTagline': 'مساعد هادئ ومركّز لخطوتك الصغيرة القادمة',
      'versionBuildBadge': 'الإصدار {version} ({build})',
      'aboutMissionTitle': 'رسالتنا',
      'aboutNameMeaningTitle': 'معنى الاسم: دَؤوب (Da\'oob)',
      'aboutNameMeaningBody':
          '«دَؤوب» صيغة مبالغة على وزن (فَعُول) من الجذر العربي (د أ ب).\n\nجاء في المعجم الوسيط: «دَأَبَ الشيءَ: لازَمَهُ واعتادَهُ من غيرِ فُتُور، فهو دَؤوب»، وجاء في لسان العرب: «الدَّأْبُ: العادةُ والمُلازَمَة، ودَأَبَ في عملِه أي جَدَّ واجتهد».\n\nومن هنا اخترنا اسم «دَؤوب» ليعبّر عن روح التطبيق: تحويل المهام المتراكمة إلى خطوات هادئة وعادات يومية مستمرة دون انقطاع أو فتور.',
      'aboutMissionBody':
          'عندما يبدو كل شيء عاجلاً، يصبح اختيار نقطة البداية صعباً. تطبيق «دَؤوب» يزيل التشتت بلطف ويحوّل قوائم المهام المربكة إلى خطوات هادئة وقابلة للتحقيق لتتقدم دون إرهاق القرار.',
      'aboutLinksTitle': 'التطبيق والروابط',
      'rateShareApp': 'تقييم / مشاركة التطبيق',
      'rateShareAppSubtitle': 'زيارة أو مشاركة wsidapp.vercel.app',
      'sendFeedback': 'إرسال ملاحظات / التواصل مع الدعم',
      'sendFeedbackSubtitle': 'أخبرنا كيف نجعله أكثر هدوءاً',
      'openSourceLicenses': 'تراخيص المصادر المفتوحة',
      'aboutCopyright': "© 2026 Da'oob - دَؤوب",
      'logOut': 'تسجيل الخروج',
      'logOutConfirm': 'هل أنت متأكد من تسجيل الخروج؟',
      'logOutTitle': 'هل أنت متأكد من تسجيل الخروج؟',
      'logOutSubtitle': 'استراحة قصيرة؟ مهامك ستكون هنا بانتظارك عند عودتك.',
      'logoutButton': 'تسجيل الخروج',
      'deleteAccount': 'حذف الحساب',
      'deleteAccountSubtitle': 'هذا الإجراء نهائي ولا يمكن التراجع عنه.',
      'deleteAccountConfirm':
          'سيتم حذف جميع مهامك وسلاسل إنجازك وتحدياتك ويومياتك نهائياً. لا يمكن التراجع عن هذا الإجراء.',
      'signIn': 'تسجيل الدخول',
      'signUp': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'createAccount': 'إنشاء حساب',
      'alreadyHaveAccount': 'لديك حساب بالفعل؟ تسجيل الدخول',
      'dontHaveAccount': 'ليس لديك حساب؟ إنشاء حساب',
      'enterDisplayNamePrompt': 'يرجى إدخال اسم العرض',
      'enterEmailPrompt': 'يرجى إدخال بريدك الإلكتروني',
      'passwordTooShort': 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل',
      'privacyPolicy': 'سياسة الخصوصية',
      'termsOfService': 'شروط الخدمة',
      'authLegalDisclaimer':
          'بالمتابعة، فإنك توافق على شروط الخدمة وسياسة الخصوصية الخاصة بنا.',
      'noCategoriesAvailable': 'لا توجد فئات متاحة',
      'createCategoryFirst': 'يرجى إنشاء فئة واحدة على الأقل قبل إضافة المهام.',
      'gotIt': 'فهمت',
      'addNewTask': 'إضافة مهمة جديدة',
      'taskTitleHint': 'مثال: إنهاء التقرير الربع سنوي',
      'categoryHint': 'مثال: العمل، الصحة، شخصي',
      'minutesHint': 'مثال: 25',
      'urlHint': 'https://...',
      'descriptionOptional': 'الوصف (اختياري)',
      'descriptionHint': 'أضف سياقاً أو مهام فرعية أو ملاحظات...',
      'deleteCategoryTooltip': 'حذف الفئة',
      'retry': 'إعادة المحاولة',
      'forceUpdateTitle': 'حان وقت التحديث السريع!',
      'forceUpdateSubtitle':
          'يتوفر إصدار أحدث من التطبيق يتضمن تحسينات مهمة. يرجى التحديث للمتابعة.',
      'updateNowButton': 'حدّث الآن',
      'versionTransitionLabel': 'v{current} → v{latest}',
      'offlineTitle': 'يبدو أنك غير متصل بالإنترنت!',
      'offlineSubtitle':
          'يبدو أن اتصالك بالإنترنت قد انقطع. تحقق من اتصالك وحاول مرة أخرى!',
      'somethingWentWrong': 'حدث خطأ ما',
      'cancel': 'إلغاء',
      'stopTimerConfirmTitle': 'إلغاء المؤقت؟',
      'stopTimerConfirmMessage':
          'هل أنت متأكد أنك تريد إلغاء المؤقت وإكمال المهمة بدونه؟',
      'stopTimerConfirmAction': 'إلغاء المؤقت',
      'keepTimerAction': 'إبقاء المؤقت',
      'cancelButton': 'إلغاء',
      'save': 'حفظ',
      'confirm': 'تأكيد',
      'delete': 'حذف',
      'maintenanceDefaultTitle': 'صيانة مجدولة',
      'maintenanceDefaultMessage':
          'نعمل على تحسين دَؤوب الآن. يرجى المحاولة مرة أخرى بعد قليل.',
      'notificationsSectionTitle': 'الإشعارات',
      'dailyReminderTitle': 'التذكير اليومي',
      'dailyReminderDefaultMsg': 'حان وقت متابعة عاداتك اليومية!',
      'journalReminderTitle': 'تذكير اليوميات',
      'journalReminderDefaultMsg': 'خذ دقيقتين للكتابة في يومياتك.',
      'customMessageLabel': 'رسالة مخصصة (اختياري)',
      'reminderSavedSuccess': 'تم تحديث التذكير',
      'dailyPlanner': 'جدول اليوم',
      'plannerToday': 'اليوم',
      'plannerUnscheduled': 'غير مجدول',
      'plannerWindDown': 'وقت الراحة',
      'plannerNewBlock': 'جدولة فترة زمنية',
      'plannerBlockTitleHint': 'ما الذي ستركز عليه؟',
      'plannerTypeTask': 'مهمة',
      'plannerTypeHabit': 'عادة',
      'plannerTypeFocus': 'تركيز',
      'plannerDurationMins': 'المدة',
      'plannerStartFocus': 'بدء مؤقت التركيز',
      'plannerReturnUnscheduled': 'إزالة من الجدول',
      'plannerDragHint': 'اضغط مطولاً واسحب إلى الجدول، أو اضغط على أي وقت',
      // Challenges
      'challenges': 'التحديات',
      'createChallenge': 'إنشاء تحدٍ',
      'joinWithCode': 'انضمام بكود',
      'challengeTitleLabel': 'عنوان التحدي',
      'challengeTitleHint': 'مثال: القراءة 20 دقيقة يومياً',
      'challengeTitleRequired': 'يرجى إدخال عنوان التحدي',
      'targetMinutesOptional': 'الهدف بالدقائق (اختياري)',
      'startDate': 'تاريخ البدء',
      'endDate': 'تاريخ الانتهاء',
      'inviteCode': 'كود الدعوة',
      'inviteCodeHint': 'كود من 6 أحرف',
      'inviteCodeInvalid': 'يرجى إدخال كود صحيح من 6 أحرف',
      'inviteCodeCopied': 'تم نسخ كود الدعوة!',
      'checkInToday': 'تسجيل حضور اليوم',
      'checkedInToday': 'تم التسجيل اليوم',
      'blindRevealTodayTitle': 'تسجيل اليوم المخفي',
      'blindRevealHint': 'يُكشف الآخرون غداً',
      'youLabel': 'أنت',
      'pastDaysReveal': 'كشف الأيام السابقة',
      'noChallengesTitle': 'لا توجد تحديات بعد',
      'noChallengesSubtitle':
          'أنشئ تحدي التزام أو انضم لصديقك عبر كود الدعوة المكون من 6 أحرف.',
      'signInRequiredChallenges': 'سجّل الدخول للانضمام للتحديات',
      'signInRequiredChallengesSubtitle':
          'تتزامن تحديات الالتزام مع أصدقائك وتُظهر الإنجازات اليومية تلقائياً.',
      'challengeCreatedSuccess': 'تم إنشاء التحدي!',
      'challengeJoinedSuccess': 'تم الانضمام للتحدي!',
      'checkedInSuccess': 'تم تسجيل حضورك لليوم!',
      'membersCountLabel': '{count} أعضاء',
      'blindModeToggleTitle': 'وضع الكشف المخفي',
      'blindModeToggleSubtitle': 'إخفاء إنجازات الآخرين حتى الغد',
      'mysteryModeBadge': 'الوضع المخفي',
      'liveProgressTodayTitle': 'تقدّم اليوم',
      'deleteChallenge': 'حذف التحدي',
      'leaveChallenge': 'مغادرة التحدي',
      'deleteChallengeConfirmMessage':
          'هل أنت متأكد؟ سيؤدي حذف هذا التحدي إلى إزالته نهائياً لجميع الأعضاء.',
      'leaveChallengeConfirmMessage':
          'هل أنت متأكد من رغبتك في مغادرة هذا التحدي؟',
      'challengeDeletedSuccess': 'تم حذف التحدي',
      'challengeLeftSuccess': 'تمت مغادرة التحدي',
      // Daily Journal
      'dailyJournal': 'دفتر اليوميات',
      'journalDidWellPrompt': 'اليوم أحسنت في...',
      'journalFailedBecausePrompt': 'اليوم قصّرت بسبب...',
      'journalFixTomorrowPrompt': 'شيء سأصلحه غداً...',
      'journalDidWellHint': 'أنجزت جلسات تركيز، واظبت على عاداتي...',
      'journalFailedBecauseHint': 'تشتتّ في تصفح الهاتف...',
      'journalFixTomorrowHint': 'سأضع الهاتف في غرفة أخرى...',
      'writeTodaysEntry': 'اكتب تدوينة اليوم',
      'editEntry': 'تعديل التدوينة',
      'saveEntry': 'حفظ التدوينة',
      'entrySavedSuccess': 'تم حفظ التدوينة!',
      'entryDeletedSuccess': 'تم حذف التدوينة',
      'deleteEntryConfirm': 'هل تريد حذف هذه التدوينة نهائياً؟',
      'pastEntries': 'التدوينات السابقة',
      'noJournalEntryYet': 'لا توجد تدوينة لهذا اليوم',
      'noJournalEntrySubtitle':
          'دوّن ما أحسنت فيه، ما قصّرت فيه، وخطوة واحدة لتحسين الغد.',
      'shareAsImage': 'مشاركة كصورة',
      'shareAsText': 'مشاركة كنص',
      'journalEmptyFieldError': 'يرجى كتابة تأمل واحد على الأقل قبل الحفظ.',
      'journalFooterTagline': 'كل يوم خطوة للأمام • Every day is progress',
      'journalSharedFrom': "تمت المشاركة من دَؤوب | Da'oob",
      'signInRequiredJournal': 'سجّل الدخول لفتح دفتر اليوميات',
      'signInRequiredJournalSubtitle':
          'تتزامن يومياتك بأمان عبر جميع أجهزتك.',
      'journalModeQuickDaily': 'اليومي السريع',
      'journalModeNotebook': 'دفتر حر',
      'notebookNewPage': 'صفحة جديدة',
      'notebookTitleHint': 'عنوان الصفحة (اختياري)...',
      'notebookContentHint': 'اكتب بحرية — أفكارك، خواطرك، ملاحظاتك...',
      'notebookEmptyTitle': 'دفترك فارغ بعد',
      'notebookEmptySubtitle':
          'افتح أول صفحة مسطّرة ودوّن كل ما يدور في ذهنك.',
      'notebookCreateFirstPage': 'أضف أول صفحة',
      'notebookPageWord': 'صفحة',
      'notebookDeletePageConfirm': 'هل تريد حذف هذه الصفحة نهائياً؟',
      'notebookPageDeleted': 'تم حذف الصفحة',
      'notebookSaving': 'جارٍ الحفظ...',
      'notebookSaved': 'تم الحفظ',
      // Onboarding
      'onboardingTitle1': 'محتار ماذا تفعل؟',
      'onboardingSubtitle1':
          'أدِر العجلة ودعنا نختار لك مهمة واحدة، بلا تفكير زائد.',
      'onboardingTitle2': 'صفِّ ذهنك',
      'onboardingSubtitle2': 'أضف كل ما يشغل بالك، كبيراً كان أو صغيراً، ونظّم مهامك في فئات بسيطة.',
      'onboardingTitle3': 'مهمة واحدة في كل مرة',
      'onboardingSubtitle3':
          'شغّل المؤقت، وركّز على ما أمامك، واحتفل بكل إنجاز صغير.',
      'skip': 'تخطي',
      'next': 'التالي',
      'getStarted': 'ابدأ الآن',
      // Auth — Login
      'welcomeBack': 'أهلاً بعودتك',
      'logInSubtitle': 'سجّل دخولك لتكمل من حيث توقفت',
      'emailLabel': 'البريد الإلكتروني',
      'passwordLabel': 'كلمة المرور',
      'forgotPassword': 'نسيت كلمة المرور؟',
      'logInButton': 'تسجيل الدخول',
      'newHere': 'جديد هنا؟ ',
      'createAccountLink': 'إنشاء حساب',
      // Auth — Register
      'createAccountTitle': 'أنشئ حسابك',
      'createAccountSubtitle': 'احفظ الأشياء التي تؤجلها دائماً',
      'nameLabel': 'الاسم',
      'createPasswordLabel': 'أنشئ كلمة مرور',
      'createAccountButton': 'إنشاء حساب',
      'nameFieldPlaceholder': 'اسمك',
      'emailFieldPlaceholder': 'name@example.com',
      'alreadyHaveAccountLink': 'لديك حساب بالفعل؟ ',
      'logInLink': 'تسجيل الدخول',
      'verifyEmailTitle': 'تحقق من بريدك الإلكتروني',
      'verifyEmailSubtitle':
          'أرسلنا رمزاً مكوناً من 6 أرقام إلى {email}. أدخله أدناه لتفعيل حسابك.',
      'otpCodeLabel': 'رمز التحقق (6 أرقام)',
      'otpCodeInvalid': 'يرجى إدخال الرمز المكون من 6 أرقام',
      'verifyCodeButton': 'تحقق وتابع',
      'resendCodeButton': 'إعادة إرسال الرمز',
      'systemDefault': 'تلقائي',
      'repeatStartDateTime': 'تاريخ ووقت البدء',
      'pickDate': 'اختر التاريخ',
      'pickTime': 'اختر الوقت',
      'resendCodeCooldown': 'إعادة الإرسال خلال {s}ث',
      'codeSentToast': 'تم إرسال رمز جديد مكون من 6 أرقام!',
      'forgotPasswordTitle': 'نسيت كلمة المرور؟',
      'forgotPasswordSubtitle':
          'أدخل بريدك الإلكتروني وسنرسل لك رمز إعادة تعيين من 6 أرقام.',
      'sendCodeButton': 'إرسال الرمز',
      'resetPasswordTitle': 'إعادة تعيين كلمة المرور',
      'resetPasswordSubtitle':
          'أدخل الرمز المكون من 6 أرقام المرسل إلى {email} واختر كلمة مرور جديدة.',
      'newPasswordLabel': 'كلمة المرور الجديدة',
      'confirmPasswordLabel': 'تأكيد كلمة المرور الجديدة',
      'passwordsDoNotMatch': 'كلمتا المرور غير متطابقتين',
      'resetPasswordButton': 'إعادة تعيين كلمة المرور',
      'passwordResetSuccessToast': 'تمت إعادة تعيين كلمة المرور بنجاح!',
      'changePassword': 'تغيير كلمة المرور',
      'changePasswordSubtitle': 'تحديث كلمة مرور حسابك',
      'currentPasswordLabel': 'كلمة المرور الحالية',
      'currentPasswordRequired': 'يرجى إدخال كلمة المرور الحالية',
      'updatePasswordButton': 'تحديث كلمة المرور',
      'passwordUpdatedSuccess': 'تم تحديث كلمة المرور بنجاح!',
      'updatePasswordTitle': 'تحديث كلمة المرور',
      'confirmNewPasswordLabel': 'تأكيد كلمة المرور الجديدة',
      'wrongCurrentPasswordError': 'كلمة المرور الحالية غير صحيحة.',
      'samePasswordError':
          'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور الحالية.',
      'passwordMin8Chars': 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل',
      'invalidEmailError': 'يرجى إدخال بريد إلكتروني صحيح',
      'enterPasswordPrompt': 'يرجى إدخال كلمة المرور',
      'resetNewPasswordSubtitle': 'اختر كلمة مرور جديدة قوية لحسابك.',
      'recoveryOtpSentSubtitle': 'أدخل الرمز المكون من 6 أرقام المرسل إلى {email}.',
      'errorInvalidOrExpiredOtp':
          'رمز التحقق غير صحيح أو انتهت صلاحيته. يرجى طلب رمز جديد والمحاولة مرة أخرى.',
      'errorInvalidCredentials':
          'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى التحقق والمحاولة مرة أخرى.',
      'errorEmailAlreadyInUse':
          'يوجد حساب مسجل بهذا البريد الإلكتروني بالفعل. جرب تسجيل الدخول بدلاً من ذلك.',
      'errorWeakPassword':
          'يرجى اختيار كلمة مرور أقوى مكونة من 8 أحرف على الأقل.',
      'errorSamePassword':
          'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور الحالية.',
      'errorRateLimitExceeded':
          'تم إرسال طلبات كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.',
      'errorUserNotFound':
          'لم تعد جلستك صالحة. يرجى تسجيل الدخول مرة أخرى.',
      'errorNetworkOffline':
          'تعذر الاتصال. يرجى التحقق من اتصال الإنترنت والمحاولة مرة أخرى.',
      'errorServer':
          'حدث خطأ أثناء مزامنة بياناتك. يرجى المحاولة مرة أخرى.',
      'errorUnexpected': 'حدث خطأ ما. يرجى المحاولة مرة أخرى.',
      // Splash
      'whatShouldIDo': 'ماذا يجب أن أفعل؟',
    },
    'it': <String, String>{
      'appTitle': "Da'oob - دَؤوب",
      'brandHeader': 'Cosa dovrei\nfare adesso?',
      'stuckInTasks': 'bloccato nelle tue attività?',
      'weWillPickTask': 'sceglieremo un\'attività per te',
      'cantDecideTitle': 'Non riesci a decidere? Ci pensiamo noi!',
      'cantDecideSubtitle': 'Sceglieremo una delle tue attività a caso, così puoi evitare l\'indecisione.',
      'pickForMe': 'scegli per me',
      'pickingForYou': 'stiamo scegliendo per te…',
      'pickingForYouSubtitle':
          'aspetta un attimo mentre troviamo la tua attività',
      'taskDescription': 'descrizione attività',
      'heresYourPick': 'ecco la tua scelta',
      'readyToStart': 'pronto a iniziare?',
      'startNow': 'inizia ora',
      'pickAnother': 'scegli un\'altra',
      'suggestTask': 'suggerisci un\'attività 🔀',
      'doIt': 'Fallo 😊',
      'rollAgain': 'ritenta 🔄',
      'pendingTasks': 'Attività in sospeso',
      'viewAll': 'Vedi tutto',
      'keepMomentum': 'Mantieni lo slancio',
      'noPendingTasks':
          'Nessuna attività in sospeso. Aggiungi attività per iniziare!',
      'noTasksYet': 'nessuna attività ... ancora!',
      'noTasksYetSubtitle': 'Aggiungi alcune attività e iniziamo!',
      'allCategoriesFilter': 'tutte',
      'filterByCategoryHint': 'scegli da',
      'noTasksInCategoryTitle': 'nessuna attività in questa categoria',
      'noTasksInCategorySubtitle':
          'Aggiungi un\'attività a questa categoria o torna a tutte le categorie per scegliere.',
      'showAllCategories': 'mostra tutte le categorie',
      'addTasks': 'Aggiungi attività',
      'tryAgain': 'Riprova',
      'openLink': 'Apri link',
      'taskCountOne': '1 attività',
      'taskCountMany': '{n} attività',
      'priorityHigh': 'Priorità alta',
      'priorityMedium': 'Priorità media',
      'priorityLow': 'Priorità bassa',
      'priority': 'Priorità',
      'statusHelperPending':
          'Questa attività è pronta per una selezione futura.',
      'statusHelperInProgress':
          'Continua quando ti senti pronto. I tuoi progressi sono salvati.',
      'statusHelperCompleted':
          'Serve un altro passaggio? Riaprila quando vuoi.',
      'deleteTask': 'Elimina attività',
      'deleteTaskConfirm': 'Vuoi davvero eliminare "{title}"?',
      'activeTaskExists': 'Hai già un\'attività in corso. Completala o rimettila in sospeso prima.',
      'noTasksMatch': 'Nessuna attività corrisponde ai filtri.',
      'clearSearch': 'Cancella ricerca',
      'close': 'Chiudi',
      'taskTitle': 'Titolo attività',
      'taskTitleRequired': 'Inserisci un titolo per l\'attività',
      'category': 'Categoria',
      'estimatedMinutes': 'Minuti stimati',
      'positiveNumber': 'Inserisci un numero positivo',
      'link': 'Link',
      'notesLabel': 'Note',
      'saveChanges': 'Salva modifiche',
      'saveFailed': 'Impossibile salvare le modifiche. Riprova.',
      'edit': 'Modifica',
      'joinedOn': 'Iscritto dal {date}',
      'accountAndInfo': 'Account e informazioni',
      'profileUpdated': 'Profilo aggiornato',
      'notificationsSubtitle': 'Promemoria per la tua attività in corso',
      'newTask': 'Nuova attività',
      'couldNotOpenLink': 'Impossibile aprire il link',
      'noPendingTasksShort':
          'Niente in sospeso. Aggiungi un\'attività per iniziare.',
      'uncategorized': 'Senza categoria',
      'minutesLong': '{n} min',
      'minutesShort': '{n} min',
      'yourList': 'LA TUA LISTA',
      'myTasks': 'Le mie attività',
      'addTask': '+ Aggiungi attività',
      'addTaskTitle': 'aggiungi un\'attività',
      'addTaskSubtitle': 'cos\'hai per la testa?',
      'taskTitleLabel': 'titolo attività',
      'taskNotesLabel': 'note (opzionale)',
      'taskNotesHint': 'aggiungi un rapido contesto o promemoria...',
      'selectCategoryLabel': 'categoria',
      'durationLabel': 'tempo stimato',
      'addTaskButton': 'aggiungi attività',
      'taskTitleRequiredError': 'Inserisci un titolo per l\'attività',
      'pendingTaskLimitReached':
          'Hai già 2 attività in sospeso. Completane o iniziane una prima di aggiungerne un\'altra!',
      'taskAddedSuccess': 'Attività aggiunta!',
      'addATask': 'aggiungi un\'attività',
      'searchTasks': 'Cerca attività',
      'pending': 'In sospeso',
      'inProgress': 'In corso',
      'completed': 'Completate',
      'all': 'Tutte',
      'status': 'Stato',
      'startTask': 'Inizia attività',
      'returnToPending': 'Rimetti in sospeso',
      'markCompleted': 'Segna come completata',
      'reopenTask': 'Riapri attività',
      'editTask': 'modifica attività',
      'screenAddTask': 'aggiungi attività',
      'screenEditTask': 'modifica attività',
      'toDo': 'da fare',
      'done': 'completate',
      'filterYourTasks': 'filtra le tue attività',
      'filterYourTasksSubtitle': 'trova facilmente le tue attività',
      'resetFilter': 'reimposta filtro',
      'fromTime': 'da',
      'toTime': 'a',
      'apply': 'applica',
      'noCompletedTasks': 'nessuna attività completata',
      'noCompletedTasksSubtitle':
          'le attività completate appariranno qui. mettiamoci al lavoro!',
      'noTaskInProgress': 'non hai un\'attività in corso',
      'noTaskInProgressSubtitle':
          'scegli un\'attività o chiedi un suggerimento',
      'suggestTaskAction': 'suggerisci attività',
      'activeTaskLimitWarningTitle': 'un\'attività alla volta!',
      'activeTaskLimitWarningMessage': 'Hai già un\'attività in corso. Completala prima di sceglierne un\'altra.',
      'screenTaskDetails': 'dettagli attività',
      'taskNameLabel': 'nome attività',
      'taskNamePlaceholder': 'leggi 10 pagine',
      'keepItShort': 'mantienilo breve',
      'notesPlaceholder': 'niente distrazioni mentre leggi ...',
      'pasteLinkPlaceholder': 'incolla un link',
      'saveTask': 'salva attività',
      'timeNeeded': 'tempo necessario',
      'taskDetailsSection': 'dettagli',
      'createdAtLabel': 'creato',
      'startTimer': 'avvia timer',
      'markDone': 'segna come fatto',
      'setTimer': 'imposta timer',
      'timer': 'timer',
      'taskDone': 'attività completata',
      'exitTask': 'esci dall\'attività',
      'pause': 'pausa',
      'resume': 'riprendi',
      'stop': 'ferma',
      'start': 'avvia',
      'needTimedFocusSession': 'hai bisogno di una sessione focus?',
      'setYourPreference': 'imposta la tua preferenza',
      'hours': 'ore',
      'minutes': 'minuti',
      'seconds': 'secondi',
      'completedIn': 'completata in',
      'completedOn': 'completata il',
      'focusSessionComplete': 'sessione focus completata!',
      'focusSessionCompleteSubtitle': 'ottimo lavoro nel mantenere la concentrazione.',
      'reset': 'reimposta',
      'enterDuration': 'inserisci durata',
      'tapToEditTime': 'tocca per scrivere',
      'set': 'imposta',
      'streak': 'Serie',
      'dayStreakOne': '1 giorno',
      'daysStreakMany': '{n} giorni',
      'streakAndStats': 'Serie e statistiche',
      'thisWeek': 'questa settimana',
      'lastWeek': 'settimana scorsa',
      'tasksCompleted': 'attività completate',
      'totalFocusTime': 'tempo focus totale',
      'mostProductiveCategory': 'categoria più produttiva',
      'estimatedVsActual': 'stimato vs. effettivo',
      'longestStreak': 'serie più lunga',
      'noActivityOnDay': 'Nessuna attività o sessione focus completata in questo giorno.',
      'completedOnDate': 'Completato il {date}',
      'focusSessionLabel': 'Sessione focus',
      'noTimedTasksYet': 'Completa attività cronometrate per vedere il confronto.',
      'noCategoryDataYet': 'Completa attività questa settimana per vedere la tua categoria migliore.',
      'estimatedAvgLabel': 'stimato',
      'actualAvgLabel': 'effettivo',
      'repeat': 'ripeti',
      'repeatNone': 'mai',
      'repeatDaily': 'giornaliero',
      'repeatWeekly': 'settimanale',
      'repeatMonthly': 'mensile',
      'returnsOn': 'Torna il {date}',
      'recurringTaskReadyTitle': 'Attività di nuovo pronta',
      'recurringTaskReadyBody': '"{title}" è tornata nelle tue attività in sospeso!',
      'continueWithGoogle': 'Continua con Google',
      'continueWithApple': 'Accedi con Apple',
      'orDivider': 'o',
      'googleSignInCancelled': 'Accesso con Google annullato.',
      'googleSignInFailed': 'Impossibile completare l\'accesso con Google. Riprova.',
      'appleSignInCancelled': 'Accesso con Apple annullato.',
      'appleSignInFailed': 'Impossibile completare l\'accesso con Apple. Riprova.',
      'wkMo': 'Lu',
      'wkTu': 'Ma',
      'wkWe': 'Me',
      'wkTh': 'Gi',
      'wkFr': 'Ve',
      'wkSa': 'Sa',
      'wkSu': 'Do',
      'durationHoursMinutes': '{h} h {m} min',
      'durationHoursOnly': '{h} h',
      'durationMinutesFull': '{m} minuti',
      'durationOneMinuteFull': '1 minuto',
      'durationSecondsFull': '{s} secondi',
      'chipPriorityHigh': 'alta',
      'chipPriorityMedium': 'media',
      'chipPriorityLow': 'bassa',
      'durationPreset': '{n} min',
      'durationOneHour': '1 h',
      'customDurationTitle': 'tempo personalizzato',
      'customDurationHint': 'Minuti',
      'deleteTaskAction': 'elimina attività',
      'notesSection': 'note',
      'linkSection': 'link',
      'savedLink': 'LINK SALVATO',
      'notes': 'NOTE',
      'tasks': 'Attività',
      'decide': 'Decidi',
      'categories': 'Categorie',
      'addCategory': 'Aggiungi categoria',
      'editCategory': 'Modifica categoria',
      'newCategory': 'Nuova categoria',
      'createCategory': 'Crea categoria',
      'deleteCategory': 'Elimina categoria',
      'categoryName': 'Nome categoria',
      'categoryNameRequired': 'Inserisci un nome per la categoria',
      'colorTag': 'Colore etichetta',
      'noCategoriesTitle': 'Nessuna categoria',
      'noCategoriesBody': 'Crea categorie per organizzare le tue attività e migliorare i suggerimenti.',
      'deleteCategoryConfirm': 'Vuoi davvero eliminare "{name}"? Tutte le attività all\'interno di questa categoria verranno eliminate definitivamente.',
      'deleteCategoryConfirmWithCount': 'Vuoi davvero eliminare "{name}"? Tutte le {count} attività in questa categoria verranno eliminate definitivamente.',
      'restoreDefaultCategories': 'Ripristina categorie predefinite',
      'restoreDefaultCategoriesMessage':
          'Verranno aggiunte nuovamente le categorie iniziali mancanti senza modificare o duplicare quelle esistenti.',
      'defaultCategoriesRestored': 'Categorie predefinite ripristinate',
      'categoryNameLabel': 'nome categoria',
      'categoryNamePlaceholder': 'nome categoria',
      'chooseAColor': 'scegli un colore',
      'chooseAnIcon': 'scegli un\'icona',
      'preview': 'anteprima',
      'saveCategory': 'salva categoria',
      'categoryCountOne': '1 categoria',
      'categoryCountMany': '{n} categorie',
      'categoriesSummary': '{c} categorie · {t} attività',
      'profile': 'Profilo',
      'settings': 'Impostazioni',
      'menuWelcome': 'ciao,',
      'focus': 'Focus',
      'focusComingSoon': 'La modalità focus arriverà presto.',
      'preferences': 'Preferenze',
      'about': 'Informazioni',
      'account': 'Account',
      'editDisplayName': 'Modifica nome visualizzato',
      'editProfile': 'modifica profilo',
      'chooseYourAvatar': 'scegli il tuo avatar,',
      'chooseFromGallery': 'Scegli dalla galleria',
      'customizeYourJourney': 'personalizza il tuo percorso',
      'displayName': 'Nome visualizzato',
      'enterYourName': 'Inserisci il tuo nome',
      'nameCannotBeEmpty': 'Il nome non può essere vuoto.',
      'nameTooShort': 'Il nome deve contenere almeno 2 caratteri.',
      'pushNotifications': 'Notifiche push',
      'notificationPermissionTitle': 'Resta in carreggiata con i promemoria',
      'notificationPermissionBody': "Da'oob può inviare promemoria locali alla fine del timer di un'attività e festeggiare i completamenti. Puoi modificarlo in Profilo.",
      'allowNotifications': 'Consenti notifiche',
      'notNow': 'Non ora',
      'reminderTime': 'Orario del promemoria',
      'enabled': 'Attive',
      'disabled': 'Disattivate',
      'theme': 'Tema',
      'themeSystem': 'Sistema',
      'themeLight': 'Chiaro',
      'themeDark': 'Scuro',
      'language': 'Lingua',
      'aboutApp': 'Informazioni sull\'app',
      'aboutAppDescription':
          'Un assistente che ti aiuta a scegliere su cosa lavorare dopo.',
      'aboutAppTitle': "Da'oob - دَؤوب",
      'aboutAppTagline': 'Un aiuto calmo e mirato per il tuo prossimo piccolo passo',
      'versionBuildBadge': 'Versione {version} ({build})',
      'aboutMissionTitle': 'La nostra missione',
      'aboutNameMeaningTitle': 'Perché "Da\'oob" (دَؤوب)?',
      'aboutNameMeaningBody':
          'Da\'oob (دَؤوب) è un aggettivo intensivo dell\'arabo classico derivato dalla radice trilittera d-ʾ-b (د أ ب), che esprime perseveranza instancabile, costanza nelle abitudini e dedizione continua.\n\nNel dizionario Al-Mu\'jam Al-Wasit (المعجم الوسيط) significa "rimanere fedeli a un\'attività e praticarla con regolarità, senza cali di impegno", mentre nel celebre Lisan Al-Arab (لسان العرب) di Ibn Manzur indica "l\'abitudine costante e l\'impegno assiduo".\n\nÈ proprio questo lo spirito di Da\'oob: trasformare l\'indecisione quotidiana in un progresso calmo e costante, una sessione di concentrazione alla volta.',
      'aboutMissionBody':
          "Quando tutto sembra urgente, scegliere da dove iniziare può sembrare impossibile. Da'oob elimina il rumore con dolcezza, trasformando liste infinite in piccoli passi sereni e raggiungibili.",
      'aboutLinksTitle': 'App e link',
      'rateShareApp': 'Valuta / Condividi l\'app',
      'rateShareAppSubtitle': 'Visita o condividi wsidapp.vercel.app',
      'sendFeedback': 'Invia feedback / Supporto',
      'sendFeedbackSubtitle': 'Raccontaci come possiamo migliorarla',
      'openSourceLicenses': 'Licenze open-source',
      'aboutCopyright': "© 2026 Da'oob - دَؤوب",
      'logOut': 'Esci',
      'logOutConfirm': 'Sei sicuro di voler uscire?',
      'logOutTitle': 'sei sicuro di voler uscire?',
      'logOutSubtitle': 'Ti prendi una piccola pausa? Le tue attività saranno qui ad aspettarti al tuo ritorno.',
      'logoutButton': 'esci',
      'deleteAccount': 'Elimina account',
      'deleteAccountSubtitle':
          'Questa azione è permanente e non può essere annullata.',
      'deleteAccountConfirm':
          'Tutte le tue attività, serie, sfide e pagine del diario verranno eliminate definitivamente. Questa azione non può essere annullata.',
      'signIn': 'Accedi',
      'signUp': 'Registrati',
      'email': 'Email',
      'password': 'Password',
      'createAccount': 'Crea account',
      'alreadyHaveAccount': 'Hai già un account? Accedi',
      'dontHaveAccount': 'Non hai un account? Registrati',
      'enterDisplayNamePrompt': 'Inserisci un nome visualizzato',
      'enterEmailPrompt': 'Inserisci la tua email',
      'passwordTooShort': 'La password deve contenere almeno 6 caratteri',
      'privacyPolicy': 'Informativa sulla privacy',
      'termsOfService': 'Termini di servizio',
      'authLegalDisclaimer': 'Continuando, accetti i nostri Termini di servizio e l\'Informativa sulla privacy.',
      'noCategoriesAvailable': 'Nessuna categoria disponibile',
      'createCategoryFirst':
          'Crea almeno una categoria prima di aggiungere attività.',
      'gotIt': 'Ho capito',
      'addNewTask': 'Aggiungi nuova attività',
      'taskTitleHint': 'es. Concludere il report trimestrale',
      'categoryHint': 'es. Lavoro, Salute, Personale',
      'minutesHint': 'es. 25',
      'urlHint': 'https://...',
      'descriptionOptional': 'Descrizione (opzionale)',
      'descriptionHint': 'Aggiungi contesto, sotto-attività o note...',
      'deleteCategoryTooltip': 'Elimina categoria',
      'retry': 'Riprova',
      'forceUpdateTitle': "è ora di un rapido aggiornamento!",
      'forceUpdateSubtitle':
          "È disponibile una nuova versione di Da'oob con miglioramenti importanti. Aggiorna per continuare.",
      'updateNowButton': 'aggiorna ora',
      'versionTransitionLabel': 'v{current} → v{latest}',
      'offlineTitle': "Sembra che tu sia offline!",
      'offlineSubtitle': 'Sembra che la tua connessione internet si sia interrotta. Controlla la connessione e riprova!',
      'somethingWentWrong': 'Qualcosa è andato storto',
      'cancel': 'Annulla',
      'stopTimerConfirmTitle': 'Annullare il timer?',
      'stopTimerConfirmMessage':
          "Sei sicuro di voler annullare il timer e continuare l'attività senza di esso?",
      'stopTimerConfirmAction': 'annulla timer',
      'keepTimerAction': 'mantieni timer',
      'cancelButton': 'annulla',
      'save': 'Salva',
      'confirm': 'Conferma',
      'delete': 'Elimina',
      'maintenanceDefaultTitle': 'Manutenzione programmata',
      'maintenanceDefaultMessage':
          "Stiamo migliorando Da'oob. Riprova tra qualche minuto.",
      'notificationsSectionTitle': 'Notifiche',
      'dailyReminderTitle': 'Promemoria abitudini',
      'dailyReminderDefaultMsg': 'È ora di completare le tue abitudini!',
      'journalReminderTitle': 'Promemoria diario',
      'journalReminderDefaultMsg': 'Prenditi 2 minuti per scrivere nel diario.',
      'customMessageLabel': 'Messaggio personalizzato (opzionale)',
      'reminderSavedSuccess': 'Promemoria aggiornato',
      'dailyPlanner': 'Piano giornaliero',
      'plannerToday': 'Oggi',
      'plannerUnscheduled': 'Non pianificato',
      'plannerWindDown': 'Riposo',
      'plannerNewBlock': 'Pianifica blocco',
      'plannerBlockTitleHint': 'Su cosa ti concentrerai?',
      'plannerTypeTask': 'Attività',
      'plannerTypeHabit': 'Abitudine',
      'plannerTypeFocus': 'Focus',
      'plannerDurationMins': 'Durata',
      'plannerStartFocus': 'Avvia timer Focus',
      'plannerReturnUnscheduled': 'Rimuovi dal piano',
      'plannerDragHint': 'Tieni premuto e trascina sulla timeline',
      // Challenges
      'challenges': 'Sfide',
      'createChallenge': 'Crea sfida',
      'joinWithCode': 'Unisciti con codice',
      'challengeTitleLabel': 'Titolo della sfida',
      'challengeTitleHint': 'es. Leggi 20 min al giorno',
      'challengeTitleRequired': 'Inserisci il titolo della sfida',
      'targetMinutesOptional': 'Minuti obiettivo (opzionale)',
      'startDate': 'Data di inizio',
      'endDate': 'Data di fine',
      'inviteCode': 'Codice invito',
      'inviteCodeHint': 'Codice di 6 caratteri',
      'inviteCodeInvalid': 'Inserisci un codice valido di 6 caratteri',
      'inviteCodeCopied': 'Codice invito copiato!',
      'checkInToday': 'Check-in di oggi',
      'checkedInToday': 'Completato oggi',
      'blindRevealTodayTitle': 'Check-in cieco di oggi',
      'blindRevealHint': 'Gli altri si svelano domani',
      'youLabel': 'Tu',
      'pastDaysReveal': 'Rivelazione giorni passati',
      'noChallengesTitle': 'Nessuna sfida ancora',
      'noChallengesSubtitle':
          'Crea una sfida o unisciti a un amico con il codice invito di 6 caratteri.',
      'signInRequiredChallenges': 'Accedi per partecipare alle sfide',
      'signInRequiredChallengesSubtitle':
          'Le sfide si sincronizzano con gli amici e svelano i check-in automaticamente.',
      'challengeCreatedSuccess': 'Sfida creata!',
      'challengeJoinedSuccess': 'Unito alla sfida!',
      'checkedInSuccess': 'Check-in completato per oggi!',
      'membersCountLabel': '{count} membri',
      'blindModeToggleTitle': 'Modalità rivelazione cieca',
      'blindModeToggleSubtitle': 'Nascondi i check-in fino a domani',
      'mysteryModeBadge': 'Modalità mistero',
      'liveProgressTodayTitle': 'Progressi di oggi',
      'deleteChallenge': 'Elimina sfida',
      'leaveChallenge': 'Lascia sfida',
      'deleteChallengeConfirmMessage':
          'Sei sicuro? Eliminare questa sfida la rimuoverà definitivamente per tutti i membri.',
      'leaveChallengeConfirmMessage':
          'Sei sicuro di voler lasciare questa sfida?',
      'challengeDeletedSuccess': 'Sfida eliminata',
      'challengeLeftSuccess': 'Hai lasciato la sfida',
      // Daily Journal
      'dailyJournal': 'Diario quotidiano',
      'journalDidWellPrompt': 'Oggi ho fatto bene...',
      'journalFailedBecausePrompt': 'Oggi ho sbagliato perché...',
      'journalFixTomorrowPrompt': 'Una cosa che migliorerò domani...',
      'journalDidWellHint': 'Completate sessioni di focus, costante...',
      'journalFailedBecauseHint': 'Mi sono distratto dopo pranzo...',
      'journalFixTomorrowHint': 'Tenere il telefono in un altra stanza...',
      'writeTodaysEntry': 'Scrivi pagina di oggi',
      'editEntry': 'Modifica pagina',
      'saveEntry': 'Salva pagina',
      'entrySavedSuccess': 'Pagina salvata!',
      'entryDeletedSuccess': 'Pagina eliminata',
      'deleteEntryConfirm': 'Eliminare definitivamente questa pagina?',
      'pastEntries': 'Pagine precedenti',
      'noJournalEntryYet': 'Nessuna pagina per questo giorno',
      'noJournalEntrySubtitle':
          'Annota cosa è andato bene, cosa migliorare e un passo per domani.',
      'shareAsImage': 'Condividi come immagine',
      'shareAsText': 'Condividi come testo',
      'journalEmptyFieldError': 'Scrivi almeno una riflessione prima di salvare.',
      'journalFooterTagline': 'Ogni giorno è un passo avanti',
      'journalSharedFrom': "Condiviso da Da'oob | دَؤوب",
      'signInRequiredJournal': 'Accedi per aprire il tuo diario',
      'signInRequiredJournalSubtitle':
          'Le tue riflessioni si sincronizzano in sicurezza su tutti i dispositivi.',
      'journalModeQuickDaily': 'Quotidiano',
      'journalModeNotebook': 'Quaderno',
      'notebookNewPage': 'Nuova pagina',
      'notebookTitleHint': 'Titolo pagina (opzionale)...',
      'notebookContentHint': 'Scrivi liberamente — pensieri, idee, appunti...',
      'notebookEmptyTitle': 'Il tuo quaderno è vuoto',
      'notebookEmptySubtitle':
          'Apri la tua prima pagina a righe e scrivi tutto ciò che hai in mente.',
      'notebookCreateFirstPage': 'Aggiungi prima pagina',
      'notebookPageWord': 'Pagina',
      'notebookDeletePageConfirm': 'Eliminare definitivamente questa pagina?',
      'notebookPageDeleted': 'Pagina eliminata',
      'notebookSaving': 'Salvataggio...',
      'notebookSaved': 'Salvato',
      // Onboarding
      'onboardingTitle1': 'non sai cosa fare?',
      'onboardingSubtitle1': 'Fai girare la ruota e lascia che scegliamo un\'attività per te, senza pensarci troppo.',
      'onboardingTitle2': 'libera la mente',
      'onboardingSubtitle2': 'aggiungi tutto ciò che hai in mente, grande o piccolo, e organizza le attività in semplici categorie.',
      'onboardingTitle3': 'un\'attività alla volta',
      'onboardingSubtitle3': 'Avvia il timer, concentrati su ciò che hai davanti e festeggia ogni piccola vittoria.',
      'skip': 'salta',
      'next': 'avanti',
      'getStarted': 'inizia',
      // Auth — Login
      'welcomeBack': 'bentornato',
      'logInSubtitle': 'accedi per riprendere da dove avevi lasciato',
      'emailLabel': 'email',
      'passwordLabel': 'password',
      'forgotPassword': 'password dimenticata?',
      'logInButton': 'accedi',
      'newHere': 'sei nuovo? ',
      'createAccountLink': 'crea account',
      // Auth — Register
      'createAccountTitle': 'crea il tuo account',
      'createAccountSubtitle': 'salva le cose che continui a rimandare',
      'nameLabel': 'nome',
      'createPasswordLabel': 'crea una password',
      'createAccountButton': 'crea account',
      'nameFieldPlaceholder': 'il tuo nome',
      'emailFieldPlaceholder': 'name@example.com',
      'alreadyHaveAccountLink': 'hai già un account? ',
      'logInLink': 'accedi',
      'verifyEmailTitle': 'verifica la tua email',
      'verifyEmailSubtitle':
          'Abbiamo inviato un codice a 6 cifre a {email}. Inseriscilo qui sotto per attivare il tuo account.',
      'otpCodeLabel': 'codice a 6 cifre',
      'otpCodeInvalid': 'Inserisci il codice a 6 cifre',
      'verifyCodeButton': 'verifica e continua',
      'resendCodeButton': 'invia di nuovo il codice',
      'systemDefault': 'Sistema',
      'repeatStartDateTime': 'Data e ora di inizio',
      'pickDate': 'Scegli data',
      'pickTime': 'Scegli ora',
      'resendCodeCooldown': 'reinvia tra {s}s',
      'codeSentToast': 'Un nuovo codice a 6 cifre è stato inviato!',
      'forgotPasswordTitle': 'password dimenticata?',
      'forgotPasswordSubtitle':
          'Inserisci la tua email e ti invieremo un codice di ripristino a 6 cifre.',
      'sendCodeButton': 'invia codice',
      'resetPasswordTitle': 'reimposta la password',
      'resetPasswordSubtitle':
          'Inserisci il codice a 6 cifre inviato a {email} e scegli una nuova password.',
      'newPasswordLabel': 'nuova password',
      'confirmPasswordLabel': 'conferma nuova password',
      'passwordsDoNotMatch': 'Le password non corrispondono',
      'resetPasswordButton': 'reimposta password',
      'passwordResetSuccessToast': 'Password reimpostata con successo!',
      'changePassword': 'cambia password',
      'changePasswordSubtitle': 'Aggiorna la password del tuo account',
      'currentPasswordLabel': 'password attuale',
      'currentPasswordRequired': 'Inserisci la tua password attuale',
      'updatePasswordButton': 'aggiorna password',
      'passwordUpdatedSuccess': 'Password aggiornata con successo!',
      'updatePasswordTitle': 'aggiorna password',
      'confirmNewPasswordLabel': 'conferma nuova password',
      'wrongCurrentPasswordError': 'La password attuale non è corretta.',
      'samePasswordError':
          'La nuova password deve essere diversa da quella attuale.',
      'passwordMin8Chars': 'La password deve contenere almeno 8 caratteri',
      'invalidEmailError': 'Inserisci un indirizzo email valido',
      'enterPasswordPrompt': 'Inserisci la tua password',
      'resetNewPasswordSubtitle':
          'Scegli una nuova password sicura per il tuo account.',
      'recoveryOtpSentSubtitle': 'Inserisci il codice a 6 cifre inviato a {email}.',
      'errorInvalidOrExpiredOtp':
          'Il codice di verifica non è valido o è scaduto. Richiedi un nuovo codice e riprova.',
      'errorInvalidCredentials':
          'Email o password non corretti. Controlla i tuoi dati e riprova.',
      'errorEmailAlreadyInUse':
          'Esiste già un account con questa email. Prova ad accedere invece.',
      'errorWeakPassword':
          'Scegli una password più sicura con almeno 8 caratteri.',
      'errorSamePassword':
          'La nuova password deve essere diversa da quella attuale.',
      'errorRateLimitExceeded':
          'Troppi tentativi. Attendi un momento prima di riprovare.',
      'errorUserNotFound':
          'La tua sessione non è più valida. Accedi nuovamente.',
      'errorNetworkOffline':
          'Impossibile connettersi. Controlla la tua connessione internet e riprova.',
      'errorServer':
          'Si è verificato un errore durante la sincronizzazione. Riprova.',
      'errorUnexpected': 'Qualcosa è andato storto. Riprova.',
      // Splash
      'whatShouldIDo': 'Cosa dovrei fare?',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.isSupported(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture<AppLocalizations>(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
