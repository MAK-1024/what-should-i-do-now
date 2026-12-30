import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_cubit.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_state.dart';
import 'package:wsidappp/features/suggestion/presentation/widgets/home_suggestion_page_widgets/cards/active_task_card.dart';
import 'package:wsidappp/features/suggestion/presentation/widgets/home_suggestion_page_widgets/sections/decider_section.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';

/// The core decider screen allowing users to get randomized task suggestions.
class HomeSuggestionPage extends StatelessWidget {
  const HomeSuggestionPage({super.key, this.suggestionCubit});

  final SuggestionCubit? suggestionCubit;

  @override
  Widget build(BuildContext context) {
    if (suggestionCubit != null) {
      return BlocProvider<SuggestionCubit>.value(
        value: suggestionCubit!,
        child: const _HomeSuggestionView(),
      );
    }
    return BlocProvider<SuggestionCubit>(
      create: (_) => getIt<SuggestionCubit>()..checkActiveTask(),
      child: const _HomeSuggestionView(),
    );
  }
}

class _HomeSuggestionView extends StatefulWidget {
  const _HomeSuggestionView();

  @override
  State<_HomeSuggestionView> createState() => _HomeSuggestionViewState();
}

class _HomeSuggestionViewState extends State<_HomeSuggestionView> {
  @override
  void initState() {
    super.initState();
    _syncInitialCategories();
    _refreshBacklog();
  }

  void _syncInitialCategories() {
    final List<Category>? loadedCategories =
        context.read<CategoryCubit>().state.mapOrNull(
              loaded: (l) => l.categories,
            );
    if (loadedCategories != null) {
      context.read<SuggestionCubit>().setCategories(loadedCategories);
    }
  }

  Future<void> _refreshBacklog() {
    context.read<SuggestionCubit>().resetToDefault();
    return Future.wait(<Future<void>>[
      context.read<TaskListCubit>().loadTasks(),
      context.read<CategoryCubit>().loadCategories(),
    ]);
  }

  bool _isLoading(SuggestionState state) =>
      state.mapOrNull(loading: (_) => true) ?? false;

  bool _isSuggestion(SuggestionState state) =>
      state.mapOrNull(hasSuggestion: (_) => true) ?? false;

  /// Called on a fresh suggestion, or when a mutation (`loading`) settles.
  void _onSuggestionStateChanged(BuildContext context, SuggestionState current) {
    if (_isSuggestion(current)) {
      HapticFeedback.heavyImpact();
      return;
    }

    final String? mutationError = current.mapOrNull(error: (e) => e.message);
    if (mutationError != null) {
      WsidSnackBar.showError(context, mutationError);
      return;
    }
    context.read<TaskListCubit>().loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WsidAppBar.logo(
        onLeadingPressed: null,
        onNotificationsPressed: null,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<CategoryCubit, CategoryState>(
            listenWhen: (_, CategoryState current) =>
                current.mapOrNull(loaded: (_) => true) ?? false,
            listener: (BuildContext context, CategoryState state) {
              final List<Category>? categories =
                  state.mapOrNull(loaded: (l) => l.categories);
              if (categories != null) {
                context.read<SuggestionCubit>().setCategories(categories);
              }
            },
          ),
          BlocListener<SuggestionCubit, SuggestionState>(
            listenWhen: (SuggestionState previous, SuggestionState current) =>
                _isSuggestion(current) ||
                (_isLoading(previous) && !_isLoading(current)),
            listener: _onSuggestionStateChanged,
          ),
          BlocListener<TaskListCubit, TaskListState>(
            listenWhen: (TaskListState previous, TaskListState current) {
              final String? error =
                  current.mapOrNull(loaded: (l) => l.actionErrorMessage);
              if (error != null) return true;
              final List<Task>? prevTasks =
                  previous.mapOrNull(loaded: (l) => l.tasks);
              final List<Task>? currTasks =
                  current.mapOrNull(loaded: (l) => l.tasks);
              if (currTasks == null) return false;
              final int prevPending = prevTasks
                      ?.where((Task t) => t.status == TaskStatus.pending)
                      .length ??
                  0;
              final int currPending = currTasks
                  .where((Task t) => t.status == TaskStatus.pending)
                  .length;
              return currPending > prevPending;
            },
            listener: (BuildContext context, TaskListState state) {
              final String? message =
                  state.mapOrNull(loaded: (l) => l.actionErrorMessage);
              if (message != null) {
                WsidSnackBar.showError(context, message);
                context.read<TaskListCubit>().clearActionError();
                return;
              }

              final SuggestionCubit suggestionCubit =
                  context.read<SuggestionCubit>();
              final SuggestionState sugState = suggestionCubit.state;
              final bool isEmpty = sugState.mapOrNull(
                    empty: (_) => true,
                    emptyForCategory: (_) => true,
                  ) ??
                  false;
              if (!isEmpty) return;

              final List<Task> currTasks =
                  state.mapOrNull(loaded: (l) => l.tasks) ?? const <Task>[];
              final String? catId = sugState.selectedCategoryId;
              final bool hasMatchingPending = currTasks.any(
                (Task t) =>
                    t.status == TaskStatus.pending &&
                    (catId == null || t.categoryId == catId),
              );
              if (hasMatchingPending) {
                suggestionCubit.resetToDefault();
              }
            },
          ),
        ],
        child: RefreshIndicator(
          onRefresh: _refreshBacklog,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: ActionChip(
                        key: const ValueKey<String>('home-daily-planner-btn'),
                        avatar: Icon(
                          Icons.calendar_view_day_rounded,
                          size: 16,
                          color: context.colors.primary,
                        ),
                        label: Text(context.l10n.dailyPlanner),
                        onPressed: () => context.push(RouteList.planner),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const DeciderSection(),
                    BlocBuilder<TaskListCubit, TaskListState>(
                      builder: (BuildContext context, TaskListState state) {
                        final Task? activeTask = state.mapOrNull(
                          loaded: (l) {
                            for (final Task t in l.tasks) {
                              if (t.status == TaskStatus.inProgress) return t;
                            }
                            return null;
                          },
                        );
                        if (activeTask == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: ActiveTaskCard(task: activeTask),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
