import 'package:duevia/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Duevia'), findsOneWidget);
    expect(find.text('Never Miss a Government Deadline'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();
    expect(find.text('Stay ahead of every deadline'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
  }

  testWidgets('Counter increments and theme toggle works', (
    WidgetTester tester,
  ) async {
    await openApp(tester);

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byTooltip('Add progress'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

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
}
