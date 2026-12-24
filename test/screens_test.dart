// The screens draw what they promise: the home page's board and way in, the
// board's three columns, the list's filters, the legal pages and the footer.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:organiser/components/ui.dart';
import 'package:organiser/dartvel_client/dartvel_client.dart';
import 'package:organiser/services/task_rules.dart';

Future<void> show(WidgetTester tester, Widget screen, {double width = 390, Brightness brightness = Brightness.light}) async {
  tester.view.physicalSize = Size(width, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: organiserTheme(brightness), home: Scaffold(body: SingleChildScrollView(child: screen))));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Task task(String id, String title, {String status = 'todo', String priority = 'normal', String due = '', String assigneeName = ''}) => Task(
      id: id,
      workspaceId: 'w',
      projectId: 'p',
      title: title,
      status: status,
      priority: priority,
      due: due,
      assigneeName: assigneeName,
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  final DateTime today = DateTime(2026, 12, 24, 12);
  final List<Task> tasks = <Task>[
    task('1', 'Draft the brief', priority: 'urgent', due: '2026-12-24', assigneeName: 'Ada'),
    task('2', 'Book the venue', status: 'doing', due: '2026-12-20'),
    task('3', 'Send invoices', status: 'done'),
  ];

  testWidgets('home shows the promise, the way in and an example board', (WidgetTester tester) async {
    await show(tester, const HomeScreen());
    expect(find.text('Plan the week on one board. See what is due today.'), findsOneWidget);
    expect(find.text('Sign up free'), findsOneWidget);
    expect(find.text('To do'), findsOneWidget);
    expect(find.text('Doing'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Workspaces with a join code'), findsOneWidget);
  });

  testWidgets('home lays out at desktop width in dark mode', (WidgetTester tester) async {
    await show(tester, const HomeScreen(), width: 1366, brightness: Brightness.dark);
    expect(find.text('Fix the checkout email typo'), findsOneWidget);
  });

  testWidgets('the board puts every task in its status column with its tags', (WidgetTester tester) async {
    await show(tester, BoardView(tasks: tasks, today: today, onMove: (Task moved, TaskStatus status) async {}), width: 1024);
    expect(find.text('Draft the brief'), findsOneWidget);
    expect(find.text('Book the venue'), findsOneWidget);
    expect(find.text('Send invoices'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Overdue · 20 Dec'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Reopen'), findsOneWidget);
  });

  testWidgets('a move button on the board asks to move that task', (WidgetTester tester) async {
    final List<String> moves = <String>[];
    await show(tester, BoardView(tasks: tasks, today: today, onMove: (Task moved, TaskStatus status) async => moves.add('${moved.id}->${status.name}')));
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(moves, <String>['1->doing']);
  });

  testWidgets('the list shows open tasks first and filters by status', (WidgetTester tester) async {
    String status = 'open';
    await show(tester, TaskListView(tasks: tasks, today: today, statusFilter: status, dueFilter: 'any', onStatusFilter: (String chosen) => status = chosen, onDueFilter: (String chosen) {}, onMove: (Task moved, TaskStatus status) async {}));
    expect(find.text('Draft the brief'), findsOneWidget);
    expect(find.text('Book the venue'), findsOneWidget);
    expect(find.text('Send invoices'), findsNothing);
    expect(find.text('2 of 3 tasks shown'), findsOneWidget);
    await tester.tap(find.text('Done').first);
    expect(status, 'done');
  });

  testWidgets('the privacy page says what is kept, who sees it and how to leave', (WidgetTester tester) async {
    await show(tester, const PrivacyScreen());
    expect(find.text('Privacy'), findsWidgets);
    expect(find.textContaining('join code'), findsWidgets);
    expect(find.textContaining('Delete account'), findsWidgets);
    expect(find.textContaining('info@sigmadev.digital'), findsWidgets);
  });

  testWidgets('the terms page names who runs Organiser and the law', (WidgetTester tester) async {
    await show(tester, const TermsScreen());
    expect(find.text('Terms of use'), findsWidgets);
    expect(find.textContaining('SigmaDev Digital'), findsWidgets);
    expect(find.textContaining('laws of Nigeria'), findsWidgets);
  });

  testWidgets('the footer links to privacy and terms', (WidgetTester tester) async {
    await show(tester, const SiteFooter());
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
  });
}
