import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';
import 'package:wsidappp/features/tasks/domain/usecases/complete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/create_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/delete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/get_tasks_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/return_task_to_pool_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/take_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/update_task_use_case.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/cards/link_preview.dart';

class _MockNotificationService implements NotificationService {
  @override
  Future<void> cancelTaskTimer() async {}

  @override
  Future<void> scheduleTaskTimer(Task task) async {}

  @override
  Future<void> showTaskCompletedCelebration(Task task) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTaskRepo implements TaskRepository {
  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(<Task>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryRepo implements CategoryRepository {
  @override
  Future<Either<Failure, List<Category>>> getCategories() async =>
      right(<Category>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('LinkPreviewData', () {
    test('detects video-based links and ignores regular web links', () {
      expect(
        LinkPreviewData.isVideoUrl(
          'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        ),
        isTrue,
      );
      expect(LinkPreviewData.isVideoUrl('youtu.be/dQw4w9WgXcQ'), isTrue);
      expect(
        LinkPreviewData.isVideoUrl('https://vimeo.com/123456'),
        isTrue,
      );
      expect(
        LinkPreviewData.isVideoUrl('https://docs.flutter.dev/get-started'),
        isFalse,
      );
    });

    test('fromUrl sets YouTube thumbnail immediately', () {
      final data = LinkPreviewData.fromUrl('https://youtu.be/abc123xyz');
      expect(data.domain, 'youtu.be');
      expect(
        data.imageUrl,
        'https://img.youtube.com/vi/abc123xyz/mqdefault.jpg',
      );
    });
  });

  group('fetchLinkPreview', () {
    setUp(() {
      LinkPreviewCache.clearMemory();
    });

    test('fetches og:title and og:image for regular web links', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), 'https://example.com/post');
        return http.Response(
          '''
          <html>
            <head>
              <meta property="og:title" content="How to Build Calm Habits" />
              <meta property="og:image" content="/assets/cover.png" />
            </head>
          </html>
          ''',
          200,
        );
      });

      final seed = LinkPreviewData.fromUrl('https://example.com/post');
      final result = await fetchLinkPreview(
        seed,
        client: client,
        isWebOverride: false,
      );

      expect(result.title, 'How to Build Calm Habits');
      expect(result.imageUrl, 'https://example.com/assets/cover.png');
    });

    test('falls back to favicon URL when scraping fails or is blocked', () async {
      final client = MockClient((_) async => http.Response('Forbidden', 403));

      final seed = LinkPreviewData.fromUrl('https://docs.flutter.dev/get-started');
      final result = await fetchLinkPreview(
        seed,
        client: client,
        isWebOverride: false,
      );

      expect(result.title, isNull);
      expect(result.fallbackTitle, 'get-started');
      expect(
        result.imageUrl,
        'https://www.google.com/s2/favicons?domain=docs.flutter.dev&sz=128',
      );
    });

    test('fetches metadata via Microlink on Web and falls back gracefully', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.microlink.io');
        return http.Response(
          jsonEncode(<String, dynamic>{
            'status': 'success',
            'data': <String, dynamic>{
              'title': 'Flutter Documentation',
              'image': <String, dynamic>{'url': 'https://docs.flutter.dev/og.png'},
            },
          }),
          200,
        );
      });

      final seed = LinkPreviewData.fromUrl('https://docs.flutter.dev');
      final result = await fetchLinkPreview(
        seed,
        client: client,
        isWebOverride: true,
      );

      expect(result.title, 'Flutter Documentation');
      expect(result.imageUrl, 'https://docs.flutter.dev/og.png');
    });

    test('fetches YouTube title via oEmbed', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'www.youtube.com');
        expect(request.url.path, '/oembed');
        return http.Response(
          jsonEncode(<String, dynamic>{
            'title': 'Focus Music for Deep Work',
            'thumbnail_url': 'https://i.ytimg.com/vi/abc123/hqdefault.jpg',
          }),
          200,
        );
      });

      final seed = LinkPreviewData.fromUrl('https://youtu.be/abc123');
      final result = await fetchLinkPreview(seed, client: client);

      expect(result.title, 'Focus Music for Deep Work');
      expect(
        result.imageUrl,
        'https://img.youtube.com/vi/abc123/mqdefault.jpg',
      );
    });
  });

  group('LinkPreviewCard & TaskDetailsPage', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      LinkPreviewCache.clearMemory();
    });

    Widget wrap(Widget child) {
      return MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      );
    }

    testWidgets('regular web link loads metadata and falls back to domain/path when empty', (
      tester,
    ) async {
      var loaderCalled = false;

      await tester.pumpWidget(
        wrap(
          LinkPreviewCard(
            url: 'https://docs.flutter.dev/cookbook/networking',
            loader: (seed) async {
              loaderCalled = true;
              return seed.copyWith(title: 'Networking in Flutter');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(loaderCalled, isTrue);
      expect(find.text('Networking in Flutter'), findsOneWidget);
      expect(find.text('docs.flutter.dev'), findsOneWidget);
    });

    testWidgets(
      'video link shows fetched title and domain without play/type badges',
      (tester) async {
        var loaderCalled = false;

        await tester.pumpWidget(
          wrap(
            LinkPreviewCard(
              url: 'https://vimeo.com/123456',
              loader: (seed) async {
                loaderCalled = true;
                return seed.copyWith(title: 'Morning Stretch Routine');
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(loaderCalled, isTrue);
        expect(find.text('Morning Stretch Routine'), findsOneWidget);
        expect(find.text('vimeo.com'), findsOneWidget);
        expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
        expect(find.byIcon(Icons.play_circle_outline_rounded), findsNothing);
      },
    );

    testWidgets('uses cached metadata synchronously without re-fetching', (
      tester,
    ) async {
      await LinkPreviewCache.put(
        LinkPreviewData(
          url: Uri.parse('https://example.org/article'),
          title: 'Cached Article Title',
        ),
      );

      await tester.pumpWidget(
        wrap(
          const LinkPreviewCard(url: 'https://example.org/article'),
        ),
      );
      await tester.pump();

      expect(find.text('Cached Article Title'), findsOneWidget);
      expect(find.text('example.org'), findsOneWidget);
    });

    testWidgets('TaskDetailsPage renders LinkPreviewCard when task has link', (
      tester,
    ) async {
      await LinkPreviewCache.put(
        LinkPreviewData(url: Uri.parse('https://example.com/reading-list')),
      );
      final taskRepo = _FakeTaskRepo();
      final catRepo = _FakeCategoryRepo();
      final taskListCubit = TaskListCubit(
        GetTasksUseCase(taskRepo),
        CreateTaskUseCase(taskRepo),
        UpdateTaskUseCase(taskRepo),
        DeleteTaskUseCase(taskRepo),
        TakeTaskUseCase(taskRepo),
        CompleteTaskUseCase(taskRepo),
        ReturnTaskToPoolUseCase(taskRepo),
        _MockNotificationService(),
      );
      final categoryCubit = CategoryCubit(
        GetCategoriesUseCase(catRepo),
        CreateCategoryUseCase(catRepo),
        DeleteCategoryUseCase(catRepo),
      );

      final now = DateTime(2026);
      final task = Task(
        id: 't1',
        userId: 'u1',
        categoryId: 'c1',
        title: 'read 10 pages',
        link: 'https://example.com/reading-list',
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<TaskListCubit>.value(value: taskListCubit),
            BlocProvider<CategoryCubit>.value(value: categoryCubit),
          ],
          child: MaterialApp(
            theme: buildLightTheme(),
            locale: const Locale('en'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: TaskDetailsPage(task: task),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LinkPreviewCard), findsOneWidget);
      expect(find.text('reading-list'), findsOneWidget);
      expect(find.text('example.com'), findsOneWidget);

      await taskListCubit.close();
      await categoryCubit.close();
    });
  });
}
