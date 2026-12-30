// What a task is, without a server: status, priority, due day, and how the
// board, the list and "My tasks" sort, filter and group them.

/// Where a task is in its life; the board has one column each.
enum TaskStatus {
  todo('To do'),
  doing('Doing'),
  done('Done');

  const TaskStatus(this.label);

  final String label;
}

/// How much a task matters; higher [rank] comes first.
enum TaskPriority {
  low('Low', 0),
  normal('Normal', 1),
  high('High', 2),
  urgent('Urgent', 3);

  const TaskPriority(this.label, this.rank);

  final String label;
  final int rank;
}

TaskStatus? statusFrom(String text) {
  for (final TaskStatus status in TaskStatus.values) {
    if (status.name == text.trim().toLowerCase()) return status;
  }
  return null;
}

TaskPriority? priorityFrom(String text) {
  for (final TaskPriority priority in TaskPriority.values) {
    if (priority.name == text.trim().toLowerCase()) return priority;
  }
  return null;
}

String _two(int number) => number.toString().padLeft(2, '0');

/// The calendar day of [moment] as YYYY-MM-DD.
String dayKey(DateTime moment) => '${moment.year.toString().padLeft(4, '0')}-${_two(moment.month)}-${_two(moment.day)}';

DateTime? _validDay(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31 || year < 2000 || year > 2200) return null;
  final DateTime moment = DateTime(year, month, day);
  if (moment.year != year || moment.month != month || moment.day != day) return null;
  return moment;
}

/// A typed due date as YYYY-MM-DD, '' for none, or null when it is not a date.
/// Takes 2026-12-31 or 31/12/2026 (day first, as written in Nigeria and the UK).
String? normaliseDueDate(String typed) {
  final String text = typed.trim();
  if (text.isEmpty) return '';
  final RegExpMatch? iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(text);
  if (iso != null) {
    final DateTime? day = _validDay(int.parse(iso[1]!), int.parse(iso[2]!), int.parse(iso[3]!));
    return day == null ? null : dayKey(day);
  }
  final RegExpMatch? dayFirst = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(text);
  if (dayFirst != null) {
    final DateTime? day = _validDay(int.parse(dayFirst[3]!), int.parse(dayFirst[2]!), int.parse(dayFirst[1]!));
    return day == null ? null : dayKey(day);
  }
  return null;
}

DateTime? _parseDay(String due) {
  final RegExpMatch? match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(due);
  if (match == null) return null;
  return _validDay(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
}

int _daysFrom(DateTime today, DateTime day) => DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

/// The quick choices next to the due-date field.
enum QuickDue {
  today('Today'),
  tomorrow('Tomorrow'),
  nextWeek('In a week'),
  none('No date');

  const QuickDue(this.label);

  final String label;
}

String quickDueDate(QuickDue choice, DateTime today) => switch (choice) {
      QuickDue.today => dayKey(today),
      QuickDue.tomorrow => dayKey(DateTime(today.year, today.month, today.day + 1)),
      QuickDue.nextWeek => dayKey(DateTime(today.year, today.month, today.day + 7)),
      QuickDue.none => '',
    };

/// Where a due day falls from [today].
enum DueBucket {
  overdue('Overdue'),
  today('Today'),
  thisWeek('Next 7 days'),
  later('Later'),
  noDate('No date');

  const DueBucket(this.label);

  final String label;
}

DueBucket dueBucketOf(String due, DateTime today) {
  final DateTime? day = _parseDay(due);
  if (day == null) return DueBucket.noDate;
  final int days = _daysFrom(today, day);
  if (days < 0) return DueBucket.overdue;
  if (days == 0) return DueBucket.today;
  if (days <= 7) return DueBucket.thisWeek;
  return DueBucket.later;
}

/// The list view's due filter.
enum DueFilter {
  any('Any date'),
  overdue('Overdue'),
  today('Today'),
  thisWeek('Next 7 days'),
  noDate('No date');

  const DueFilter(this.label);

  final String label;
}

/// The list view's status filter.
enum StatusFilter {
  all('All'),
  open('Open'),
  todo('To do'),
  doing('Doing'),
  done('Done');

  const StatusFilter(this.label);

  final String label;
}

bool matchesDue(String due, DueFilter filter, DateTime today) {
  final DueBucket bucket = dueBucketOf(due, today);
  return switch (filter) {
    DueFilter.any => true,
    DueFilter.overdue => bucket == DueBucket.overdue,
    DueFilter.today => bucket == DueBucket.today,
    DueFilter.thisWeek => bucket == DueBucket.today || bucket == DueBucket.thisWeek,
    DueFilter.noDate => bucket == DueBucket.noDate,
  };
}

bool matchesStatus(String status, StatusFilter filter) {
  final TaskStatus actual = statusFrom(status) ?? TaskStatus.todo;
  return switch (filter) {
    StatusFilter.all => true,
    StatusFilter.open => actual != TaskStatus.done,
    StatusFilter.todo => actual == TaskStatus.todo,
    StatusFilter.doing => actual == TaskStatus.doing,
    StatusFilter.done => actual == TaskStatus.done,
  };
}

const List<String> _months = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A due day as a person says it: Today, Tomorrow, 20 Dec, 2 Mar 2027.
String dueLabel(String due, DateTime today) {
  final DateTime? day = _parseDay(due);
  if (day == null) return 'No date';
  final int days = _daysFrom(today, day);
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  if (days == -1) return 'Yesterday';
  final String short = '${day.day} ${_months[day.month - 1]}';
  return day.year == today.year ? short : '$short ${day.year}';
}

/// What is wrong with a task title, or null when it is fine.
String? taskTitleProblem(String title) {
  if (title.trim().isEmpty) return 'Give the task a title, for example "Send the invoice".';
  if (title.trim().length > 200) return 'Keep the title under 200 characters; put the rest in the notes.';
  return null;
}

/// The parts of a task the views sort, filter and group by.
class const TaskFacts({required final String title, required final String priority, required final String due, required final String status});

bool isOverdue(TaskFacts facts, DateTime today) => statusFrom(facts.status) != TaskStatus.done && dueBucketOf(facts.due, today) == DueBucket.overdue;

int _compare(TaskFacts first, TaskFacts second) {
  final int byPriority = (priorityFrom(second.priority) ?? TaskPriority.normal).rank.compareTo((priorityFrom(first.priority) ?? TaskPriority.normal).rank);
  if (byPriority != 0) return byPriority;
  if (first.due != second.due) {
    if (first.due.isEmpty) return 1;
    if (second.due.isEmpty) return -1;
    return first.due.compareTo(second.due);
  }
  return first.title.toLowerCase().compareTo(second.title.toLowerCase());
}

/// [items] by priority (highest first), then due day (dated first, soonest
/// first), then title.
List<T> sortTasks<T>(Iterable<T> items, TaskFacts Function(T item) factsOf) =>
    items.toList()..sort((T first, T second) => _compare(factsOf(first), factsOf(second)));

/// The list view: [items] that pass both filters, in their given order.
List<T> filterTasks<T>(Iterable<T> items, TaskFacts Function(T item) factsOf, {required StatusFilter status, required DueFilter due, required DateTime today}) => <T>[
      for (final T item in items)
        if (matchesStatus(factsOf(item).status, status) && matchesDue(factsOf(item).due, due, today)) item,
    ];

/// "My tasks": open work grouped by when it is due, empty groups left out,
/// each group sorted.
Map<DueBucket, List<T>> groupForMyTasks<T>(Iterable<T> items, TaskFacts Function(T item) factsOf, DateTime today) {
  final Map<DueBucket, List<T>> groups = <DueBucket, List<T>>{};
  for (final DueBucket bucket in DueBucket.values) {
    final List<T> inBucket = <T>[
      for (final T item in items)
        if (statusFrom(factsOf(item).status) != TaskStatus.done && dueBucketOf(factsOf(item).due, today) == bucket) item,
    ];
    if (inBucket.isNotEmpty) groups[bucket] = sortTasks(inBucket, factsOf);
  }
  return groups;
}

/// The board: one sorted column per status; an unknown status counts as to do.
Map<TaskStatus, List<T>> boardColumns<T>(Iterable<T> items, TaskFacts Function(T item) factsOf) => <TaskStatus, List<T>>{
      for (final TaskStatus status in TaskStatus.values)
        status: sortTasks(<T>[
          for (final T item in items)
            if ((statusFrom(factsOf(item).status) ?? TaskStatus.todo) == status) item,
        ], factsOf),
    };
