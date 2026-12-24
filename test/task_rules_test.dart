// What a task is: a status, a priority, a due day, and the views that sort and filter them.
import 'package:flutter_test/flutter_test.dart';
import 'package:organiser/services/task_rules.dart';

void main() {
  final DateTime today = DateTime(2026, 12, 24, 15, 30);

  test('status and priority come from their stored names, with labels', () {
    expect(statusFrom('todo'), TaskStatus.todo);
    expect(statusFrom(' DOING '), TaskStatus.doing);
    expect(statusFrom('finished'), isNull);
    expect(TaskStatus.todo.label, 'To do');
    expect(TaskStatus.doing.label, 'Doing');
    expect(TaskStatus.done.label, 'Done');
    expect(priorityFrom('urgent'), TaskPriority.urgent);
    expect(priorityFrom('nope'), isNull);
    expect(TaskPriority.urgent.rank, greaterThan(TaskPriority.high.rank));
    expect(TaskPriority.high.rank, greaterThan(TaskPriority.normal.rank));
    expect(TaskPriority.normal.rank, greaterThan(TaskPriority.low.rank));
  });

  test('a typed due date becomes YYYY-MM-DD, empty means none, nonsense is refused', () {
    expect(normaliseDueDate(''), '');
    expect(normaliseDueDate('  '), '');
    expect(normaliseDueDate('2026-12-31'), '2026-12-31');
    expect(normaliseDueDate('2026-1-5'), '2026-01-05');
    expect(normaliseDueDate('31/12/2026'), '2026-12-31');
    expect(normaliseDueDate('5/1/2027'), '2027-01-05');
    expect(normaliseDueDate('2026-02-30'), isNull);
    expect(normaliseDueDate('tomorrow-ish'), isNull);
  });

  test('day keys and quick picks', () {
    expect(dayKey(today), '2026-12-24');
    expect(dayKey(today.add(const Duration(days: 8))), '2027-01-01');
    expect(quickDueDate(QuickDue.today, today), '2026-12-24');
    expect(quickDueDate(QuickDue.tomorrow, today), '2026-12-25');
    expect(quickDueDate(QuickDue.nextWeek, today), '2026-12-31');
    expect(quickDueDate(QuickDue.none, today), '');
  });

  test('a due day falls in overdue, today, this week, later or no date', () {
    expect(dueBucketOf('2026-12-20', today), DueBucket.overdue);
    expect(dueBucketOf('2026-12-24', today), DueBucket.today);
    expect(dueBucketOf('2026-12-27', today), DueBucket.thisWeek);
    expect(dueBucketOf('2026-12-31', today), DueBucket.thisWeek);
    expect(dueBucketOf('2027-01-01', today), DueBucket.later);
    expect(dueBucketOf('', today), DueBucket.noDate);
  });

  test('the due filter keeps what it names', () {
    expect(matchesDue('2026-12-20', DueFilter.any, today), isTrue);
    expect(matchesDue('2026-12-20', DueFilter.overdue, today), isTrue);
    expect(matchesDue('2026-12-24', DueFilter.overdue, today), isFalse);
    expect(matchesDue('2026-12-24', DueFilter.today, today), isTrue);
    expect(matchesDue('2026-12-28', DueFilter.thisWeek, today), isTrue);
    expect(matchesDue('2026-12-24', DueFilter.thisWeek, today), isTrue);
    expect(matchesDue('2027-02-01', DueFilter.thisWeek, today), isFalse);
    expect(matchesDue('', DueFilter.noDate, today), isTrue);
    expect(matchesDue('2026-12-24', DueFilter.noDate, today), isFalse);
  });

  test('a due day reads like a person would say it', () {
    expect(dueLabel('', today), 'No date');
    expect(dueLabel('2026-12-24', today), 'Today');
    expect(dueLabel('2026-12-25', today), 'Tomorrow');
    expect(dueLabel('2026-12-23', today), 'Yesterday');
    expect(dueLabel('2026-12-20', today), '20 Dec');
    expect(dueLabel('2027-03-02', today), '2 Mar 2027');
  });

  test('a task needs a title of at most 200 characters', () {
    expect(taskTitleProblem(''), contains('title'));
    expect(taskTitleProblem('z' * 201), contains('200'));
    expect(taskTitleProblem('Write the brief'), isNull);
  });

  test('tasks sort by priority, then due day (dated first), then title', () {
    final List<TaskFacts> sorted = sortTasks(<TaskFacts>[
      const TaskFacts(title: 'b', priority: 'normal', due: '', status: 'todo'),
      const TaskFacts(title: 'a', priority: 'normal', due: '2026-12-30', status: 'todo'),
      const TaskFacts(title: 'c', priority: 'urgent', due: '', status: 'todo'),
      const TaskFacts(title: 'd', priority: 'normal', due: '2026-12-25', status: 'todo'),
      const TaskFacts(title: 'e', priority: 'low', due: '2026-12-01', status: 'todo'),
    ], (TaskFacts facts) => facts);
    expect(sorted.map((TaskFacts facts) => facts.title).join(), 'cdabe');
  });

  test('the list view filters by status and due together', () {
    const List<TaskFacts> tasks = <TaskFacts>[
      TaskFacts(title: 'late', priority: 'normal', due: '2026-12-01', status: 'todo'),
      TaskFacts(title: 'now', priority: 'normal', due: '2026-12-24', status: 'doing'),
      TaskFacts(title: 'finished', priority: 'normal', due: '2026-12-24', status: 'done'),
      TaskFacts(title: 'someday', priority: 'normal', due: '', status: 'todo'),
    ];
    String titles(StatusFilter status, DueFilter due) =>
        filterTasks(tasks, (TaskFacts facts) => facts, status: status, due: due, today: today).map((TaskFacts facts) => facts.title).join(',');
    expect(titles(StatusFilter.all, DueFilter.any), 'late,now,finished,someday');
    expect(titles(StatusFilter.open, DueFilter.any), 'late,now,someday');
    expect(titles(StatusFilter.done, DueFilter.any), 'finished');
    expect(titles(StatusFilter.all, DueFilter.today), 'now,finished');
    expect(titles(StatusFilter.open, DueFilter.overdue), 'late');
  });

  test('a done task is never overdue', () {
    expect(isOverdue(const TaskFacts(title: 'x', priority: 'normal', due: '2026-12-01', status: 'done'), today), isFalse);
    expect(isOverdue(const TaskFacts(title: 'x', priority: 'normal', due: '2026-12-01', status: 'todo'), today), isTrue);
  });

  test('my tasks groups open work into overdue, today, this week, later and no date', () {
    final Map<DueBucket, List<TaskFacts>> groups = groupForMyTasks(<TaskFacts>[
      const TaskFacts(title: 'late', priority: 'normal', due: '2026-12-01', status: 'todo'),
      const TaskFacts(title: 'now', priority: 'high', due: '2026-12-24', status: 'doing'),
      const TaskFacts(title: 'gone', priority: 'normal', due: '2026-12-24', status: 'done'),
      const TaskFacts(title: 'soon', priority: 'normal', due: '2026-12-28', status: 'todo'),
      const TaskFacts(title: 'later', priority: 'normal', due: '2027-02-01', status: 'todo'),
      const TaskFacts(title: 'someday', priority: 'normal', due: '', status: 'todo'),
    ], (TaskFacts facts) => facts, today);
    expect(groups.keys.toList(), <DueBucket>[DueBucket.overdue, DueBucket.today, DueBucket.thisWeek, DueBucket.later, DueBucket.noDate]);
    expect(groups[DueBucket.today]!.single.title, 'now');
    expect(groups.values.expand((List<TaskFacts> each) => each).any((TaskFacts facts) => facts.title == 'gone'), isFalse);
  });

  test('the board puts each task in its status column, in sorted order', () {
    final Map<TaskStatus, List<TaskFacts>> columns = boardColumns(<TaskFacts>[
      const TaskFacts(title: 'one', priority: 'low', due: '', status: 'todo'),
      const TaskFacts(title: 'two', priority: 'urgent', due: '', status: 'todo'),
      const TaskFacts(title: 'three', priority: 'normal', due: '', status: 'done'),
      const TaskFacts(title: 'odd', priority: 'normal', due: '', status: 'weird'),
    ], (TaskFacts facts) => facts);
    expect(columns.keys.toList(), TaskStatus.values);
    expect(columns[TaskStatus.todo]!.map((TaskFacts facts) => facts.title).toList(), <String>['two', 'odd', 'one']);
    expect(columns[TaskStatus.doing], isEmpty);
    expect(columns[TaskStatus.done]!.single.title, 'three');
  });
}
