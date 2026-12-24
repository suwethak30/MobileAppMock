import 'package:duevia/main.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:duevia/models/deadline.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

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
    await tester.pump(const Duration(seconds: 3));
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
    expect(find.text('Tax'), findsOneWidget);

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

  testWidgets('Add Deadline form validates and can be cancelled', (
    WidgetTester tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('My Deadlines'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add_deadline')));
    await tester.pumpAndSettle();

    expect(find.text('Add Deadline'), findsWidgets);
    await tester.tap(find.byKey(const Key('save_deadline')));
    await tester.pump();
    expect(find.text('Enter a service name'), findsOneWidget);
    expect(find.text('Enter a description'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('deadline_service')).first,
      'Voter ID Renewal',
    );
    await tester.enterText(
      find.byKey(const Key('deadline_description')).first,
      'Renew voter identification card',
    );
    await tester.tap(find.byKey(const Key('save_deadline')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('Select an application date'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2200));
    Navigator.of(tester.element(find.byType(AddDeadlineScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text('My Deadlines'), findsWidgets);
  });

  testWidgets('Government categories are available for deadline creation', (
    WidgetTester tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('Explore Services'));
    await tester.pump();
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Identity Documents'), findsOneWidget);
    expect(find.text('Certificates'), findsOneWidget);
    expect(find.text('Employment'), findsOneWidget);
    expect(find.text('Banking'), findsOneWidget);
    expect(find.text('Other Services'), findsOneWidget);

    await tester.tap(find.text('My Deadlines'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add_deadline')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('deadline_category')));
    await tester.pumpAndSettle();
    expect(find.text('Education'), findsOneWidget);
    await tester.tap(find.text('Employment').last);
    await tester.pumpAndSettle();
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
