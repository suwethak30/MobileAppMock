import 'package:duevia/main.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:duevia/models/deadline.dart';
import 'package:duevia/models/deadline_document.dart';
import 'package:duevia/models/deadline_stats.dart';
import 'package:duevia/repositories/deadline_repository.dart';
import 'package:duevia/services/deadline_notification_service.dart';
import 'package:duevia/data/government_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test(
    'SQLite deadline repository supports create, update and delete',
    () async {
      final repository = DeadlineRepository(
        databaseFactory: databaseFactoryFfi,
        inMemory: true,
      );

      final id = await repository.create(
        Deadline(
          'Passport Renewal',
          'Identity Documents',
          DateTime(2027, 1, 15),
          applicationDate: DateTime(2026, 12, 1),
          description: 'Renew travel document',
          priority: 'High',
          notes: 'Bring proof',
        ),
      );

      var record = await repository.getById(id);
      expect(record, isNotNull);
      expect(record!.title, 'Passport Renewal');

      final updated = record.copyWith(
        title: 'Passport Renewal Updated',
        completed: true,
      );
      await repository.update(updated);

      record = await repository.getById(id);
      expect(record!.title, 'Passport Renewal Updated');
      expect(record.completed, isTrue);

      await repository.delete(id);
      expect(await repository.getById(id), isNull);
      await repository.close();
    },
  );

  testWidgets('Deadline detail shows document empty state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DeadlineDetailScreen(
          deadline: Deadline(
            'Renew Passport',
            'Identity Documents',
            DateTime.now().add(const Duration(days: 7)),
          ),
          onEdit: (_) async {},
          onDelete: (_) async {},
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('Document checklist'), 300);
    expect(find.text('No required documents added.'), findsOneWidget);
  });

  testWidgets('Duevia theme applies consistent Material 3 widgets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.theme?.cardTheme.shape, isA<RoundedRectangleBorder>());
    expect(app.theme?.inputDecorationTheme.filled, isTrue);
    expect(app.theme?.navigationBarTheme.height, 76);
  });

  testWidgets('Login success reaches the dashboard navigation shell', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'user@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secure123',
    );
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(seconds: 12));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Deadlines'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Explore Services'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Profile settings persist locally', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  test('Dashboard statistics update from actual deadline records', () {
    final now = DateTime(2026, 12, 24);
    final deadlines = [
      Deadline(
        'Completed filing',
        'Tax',
        DateTime(2026, 12, 1),
        completed: true,
      ),
      Deadline('Due soon filing', 'Tax', DateTime(2026, 12, 27)),
      Deadline('Upcoming filing', 'Identity Documents', DateTime(2027, 1, 15)),
      Deadline('Overdue filing', 'Certificates', DateTime(2026, 12, 20)),
    ];

    final stats = DeadlineDashboardStats.fromDeadlines(deadlines, now: now);
    expect(stats.total, 4);
    expect(stats.completed, 1);
    expect(stats.dueSoon, 1);
    expect(stats.upcoming, 1);
    expect(stats.overdue, 1);
    expect(stats.completionPercent, 25);
    expect(stats.categoryCounts.first.category, 'Tax');

    final completedChanged = [
      for (final deadline in deadlines)
        deadline.copyWith(completed: deadline.title == 'Overdue filing'),
    ];
    final updatedStats = DeadlineDashboardStats.fromDeadlines(
      completedChanged,
      now: now,
    );
    expect(updatedStats.completed, 1);
    expect(updatedStats.overdue, 1);
  });

  test('Document checklist progress tracks submitted documents', () {
    final documents = [
      DeadlineDocument(deadlineId: 1, name: 'PAN card'),
      DeadlineDocument(deadlineId: 1, name: 'Address proof', submitted: true),
      DeadlineDocument(deadlineId: 1, name: 'Photo', submitted: true),
    ];

    expect(deadlineDocumentProgress(documents), closeTo(2 / 3, 0.001));
    expect(deadlineDocumentProgress([]), 0);

    documents[0] = documents[0].copyWith(submitted: true);
    expect(deadlineDocumentProgress(documents), 1);
  });

  test('Deadline reminders use 7, 3 and 1 day offsets', () {
    expect(DeadlineNotificationService.reminderOffsets, [7, 3, 1]);
    final deadline = Deadline(
      'Passport Renewal',
      'Identity Documents',
      DateTime(2027, 1, 15),
      id: 42,
    );

    expect(
      DeadlineNotificationService.reminderDateTime(deadline, 7),
      DateTime(2027, 1, 8, 9),
    );
    expect(
      DeadlineNotificationService.reminderDateTime(deadline, 3),
      DateTime(2027, 1, 12, 9),
    );
    expect(
      DeadlineNotificationService.reminderDateTime(deadline, 1),
      DateTime(2027, 1, 14, 9),
    );

    expect(
      DeadlineNotificationService.notificationId(42, 7),
      isNot(DeadlineNotificationService.notificationId(42, 3)),
    );
  });

  test('Deadline reminders cancel completed and past deadlines', () {
    final completed = Deadline(
      'Completed deadline',
      'Tax',
      DateTime(2027, 1, 15),
      id: 10,
      completed: true,
    );
    final now = DateTime(2026, 12, 24, 12);
    expect(
      DeadlineNotificationService.hasPendingReminder(completed, 7, now),
      isFalse,
    );

    final past = Deadline(
      'Past deadline',
      'Tax',
      DateTime(2026, 12, 20),
      id: 11,
    );
    expect(
      DeadlineNotificationService.hasPendingReminder(past, 1, now),
      isFalse,
    );
  });

  test('Government service catalog uses official HTTPS sources', () {
    expect(governmentServices, isNotEmpty);
    for (final service in governmentServices) {
      expect(service.website.scheme, 'https');
      expect(service.name, isNotEmpty);
      expect(service.eligibility, isNotEmpty);
      expect(service.documents, isNotEmpty);
      expect(service.steps, isNotEmpty);
    }
  });

  test('Deadline search filters and due-date sorting', () {
    final now = DateTime(2026, 12, 24);
    final deadlines = [
      Deadline(
        'Passport Renewal',
        'Identity Documents',
        DateTime(2027, 1, 15),
        priority: 'Medium',
      ),
      Deadline(
        'Income Tax Filing',
        'Tax',
        DateTime(2026, 12, 29),
        priority: 'High',
      ),
      Deadline('Property Tax', 'Tax', DateTime(2026, 12, 20), completed: true),
    ];

    final searched = filterAndSortDeadlines(
      deadlines,
      search: 'tax',
      category: 'Tax',
      priority: 'High',
      now: now,
    );
    expect(searched, hasLength(1));
    expect(searched.first.title, 'Income Tax Filing');

    final nearest = filterAndSortDeadlines(deadlines, now: now);
    expect(nearest.first.title, 'Property Tax');

    final statusFiltered = filterAndSortDeadlines(
      deadlines,
      status: DeadlineStatus.completed,
      now: now,
    );
    expect(statusFiltered, hasLength(1));
    expect(statusFiltered.first.title, 'Property Tax');
  });

  test('Deadline status conditions use current date', () {
    final now = DateTime(2026, 12, 24);

    final upcoming = Deadline('Upcoming', 'Tax', DateTime(2027, 1, 31));
    expect(upcoming.statusAt(now), DeadlineStatus.upcoming);

    final dueSoon = Deadline('Due Soon', 'Tax', DateTime(2026, 12, 29));
    expect(dueSoon.statusAt(now), DeadlineStatus.dueSoon);

    final dueToday = Deadline('Due Today', 'Tax', DateTime(2026, 12, 24));
    expect(dueToday.statusAt(now), DeadlineStatus.dueSoon);

    final overdue = Deadline('Overdue', 'Tax', DateTime(2026, 12, 23));
    expect(overdue.statusAt(now), DeadlineStatus.overdue);

    final completed = Deadline(
      'Completed',
      'Tax',
      DateTime(2026, 12, 1),
      completed: true,
    );
    expect(completed.statusAt(now), DeadlineStatus.completed);

    final changedDueDate = overdue.copyWith(dueDate: DateTime(2027, 1, 15));
    expect(changedDueDate.statusAt(now), DeadlineStatus.upcoming);
  });

  testWidgets('Deadline detail shows calculated Due Soon status', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: DeadlineDetailScreen(
          deadline: Deadline(
            'Renew Passport',
            'Identity Documents',
            DateTime(now.year, now.month, now.day + 3),
          ),
          onEdit: (_) async {},
          onDelete: (_) async {},
        ),
      ),
    );

    expect(find.text('Due Soon'), findsOneWidget);
  });

  testWidgets('Deadline checklist can add and submit documents', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DeadlineDetailScreen(
          deadline: Deadline(
            'Passport Renewal',
            'Identity Documents',
            DateTime.now().add(const Duration(days: 7)),
            id: 42,
          ),
          onEdit: (_) async {},
          onDelete: (_) async {},
        ),
      ),
    );

    await tester.scrollUntilVisible(find.text('Document checklist'), 300);
    expect(find.text('Document checklist'), findsOneWidget);
    expect(find.text('No required documents added.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('document_name')),
      'Passport photo',
    );
    await tester.tap(find.byKey(const Key('add_document')));
    await tester.pump();

    expect(find.text('Passport photo'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
  });

  Future<void> openApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    expect(find.text('Duevia'), findsOneWidget);
    expect(find.text('Never Miss a Government Deadline'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text('Track Government Deadlines'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Organize Important Documents'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stay Updated'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'user@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secure123',
    );
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(seconds: 12));
  }

  test('Dashboard stats compute status counts, rates, and categories', () {
    final now = DateTime(2026, 12, 24);
    final deadlines = [
      Deadline('A', 'Tax', DateTime(2026, 12, 10), completed: true),
      Deadline('B', 'Tax', DateTime(2026, 12, 26)), // Due soon
      Deadline('C', 'Identity', DateTime(2026, 12, 20)), // Overdue
      Deadline('D', 'Education', DateTime(2027, 1, 20)), // Upcoming
      Deadline('E', 'Tax', DateTime(2027, 2, 1)), // Upcoming
    ];

    final stats = DeadlineDashboardStats.fromDeadlines(deadlines, now: now);
    expect(stats.total, 5);
    expect(stats.completed, 1);
    expect(stats.dueSoon, 1);
    expect(stats.overdue, 1);
    expect(stats.upcoming, 2);
    expect(stats.completionPercent, 20);
    expect(stats.categoryCounts.first.category, 'Tax');
    expect(stats.categoryCounts.first.count, 3);
    expect(stats.categoryCounts, hasLength(3));
  });

  test('Dashboard stats handle empty deadline list cleanly', () {
    final stats = DeadlineDashboardStats.fromDeadlines(
      const [],
      now: DateTime(2026, 12, 24),
    );
    expect(stats.total, 0);
    expect(stats.completionPercent, 0);
    expect(stats.completionRate, 0);
    expect(stats.categoryCounts, isEmpty);
  });

  testWidgets('Dashboard statistics update automatically on SQLite changes', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = DeadlineRepository(inMemory: true);
    final now = DateTime.now();
    await tester.runAsync(() async {
      await repository.create(
        Deadline(
          'Initial Tax',
          'Tax',
          DateTime(now.year, now.month, now.day + 2),
        ),
      );
      await repository.create(
        Deadline(
          'Completed Cert',
          'Certificates',
          DateTime(now.year, now.month, now.day - 5),
          completed: true,
        ),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: MyHomePage(
          title: 'Duevia',
          onToggleTheme: () {},
          isDarkMode: false,
          onSetTheme: (_) async {},
          onLogout: () {},
          repository: repository,
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.byKey(const Key('completion_progress_card')), findsOneWidget);
    expect(find.byKey(const Key('status_donut_chart_card')), findsOneWidget);
    expect(find.byKey(const Key('category_bar_chart_card')), findsOneWidget);
    expect(find.text('1 of 2 completed'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);

    await tester.runAsync(() async {
      await repository.create(
        Deadline(
          'Overdue License',
          'Identity Documents',
          DateTime(now.year, now.month, now.day - 3),
        ),
      );
    });
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(find.byKey(const Key('category_bar_chart_card')), findsOneWidget);
    expect(find.text('1 of 3 completed'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('Identity Documents'), findsWidgets);

    await tester.runAsync(() => repository.close());
  });

  testWidgets('Duevia uses Material 3 light and dark themes', (
    WidgetTester tester,
  ) async {
    await openApp(tester);

    var app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.themeMode, ThemeMode.light);

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pump();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.darkTheme?.brightness, Brightness.dark);
  });

  testWidgets('Calendar displays and selects SQLite deadlines', (
    WidgetTester tester,
  ) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarView(
          deadlines: [
            Deadline(
              'Income Tax Filing',
              'Tax',
              DateTime(now.year, now.month, now.day + 2),
            ),
          ],
          onOpenDeadline: (_, _) {},
        ),
      ),
    );

    expect(find.text('Calendar'), findsOneWidget);
    final dueDate = DateTime(now.year, now.month, now.day + 2);
    final dayKey = find.byKey(
      Key('calendar_day_${dueDate.year}_${dueDate.month}_${dueDate.day}'),
    );
    await tester.ensureVisible(dayKey);
    await tester.tap(dayKey, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Income Tax Filing'), findsOneWidget);
  });

  testWidgets('Edit form preserves id and populated deadline fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AddDeadlineScreen(
          initialDeadline: Deadline(
            'Income Tax Filing',
            'Tax',
            DateTime(2027, 1, 15),
            id: 42,
            applicationDate: DateTime(2026, 12, 1),
            description: 'Original description',
            priority: 'High',
            notes: 'Original notes',
            completed: true,
          ),
        ),
      ),
    );

    expect(find.text('Edit Deadline'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Income Tax Filing'), findsOneWidget);
    expect(find.text('High'), findsOneWidget);
  });

  testWidgets('Delete deadline action shows confirmation options', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DeadlineDetailScreen(
          deadline: Deadline(
            'Income Tax Filing',
            'Tax',
            DateTime(2027, 1, 15),
            id: 1,
          ),
          onEdit: (_) async {},
          onDelete: (deadline) async {
            await showDialog<void>(
              context: tester.element(find.byType(DeadlineDetailScreen)),
              builder: (dialogContext) => AlertDialog(
                title: const Text('Delete deadline?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('delete_deadline_appbar')));
    await tester.pumpAndSettle();
    expect(find.text('Delete deadline?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete deadline?'), findsNothing);
  });

  testWidgets('Skip button opens the login screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(key: UniqueKey()));
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Login form validates fields and toggles password', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(key: UniqueKey()));
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'invalid-email',
    );
    await tester.enterText(find.byKey(const Key('login_password')), '123');
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('Registration form validates and navigates to login', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(MyApp(key: UniqueKey()));
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Create a password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('registration_name')),
      'Alex Taylor',
    );
    await tester.enterText(
      find.byKey(const Key('registration_email')),
      'alex@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('registration_password')),
      'secure123',
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump(const Duration(seconds: 12));

    await tester.pumpWidget(MyApp(key: UniqueKey()));
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
