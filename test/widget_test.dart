import 'package:duevia/main.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:duevia/models/deadline.dart';
import 'package:duevia/models/deadline_document.dart';
import 'package:duevia/services/deadline_notification_service.dart';
import 'package:duevia/data/government_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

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

  testWidgets('Dashboard displays stored deadline summaries', (
    WidgetTester tester,
  ) async {
    await openApp(tester);

    expect(find.text('Total deadlines'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Due Soon'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Upcoming deadlines'), findsOneWidget);
    expect(find.text('Income Tax Filing'), findsOneWidget);

    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pump();
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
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

  testWidgets('Bottom navigation opens and preserves selected tabs', (
    WidgetTester tester,
  ) async {
    await openApp(tester);

    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.text('My Deadlines'));
    await tester.pump();
    expect(find.text('My Deadlines'), findsWidgets);
    expect(find.text('Income Tax Filing'), findsOneWidget);

    await tester.tap(find.text('Explore Services'));
    await tester.pump();
    expect(find.text('Explore Services'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Deadline tracker'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(find.text('Upcoming deadlines'), findsOneWidget);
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
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('Total deadlines'), findsOneWidget);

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
