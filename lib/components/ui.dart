// Organiser's look: a planner on a desk. Warm paper and black ink by day,
// graphite by night, and one highlighter yellow for what needs you today.
// Shared pieces every screen uses.
import 'package:material_ui/material_ui.dart';

import '../dartvel_client/dartvel_client.dart';
import '../services/task_rules.dart';

const String displayFont = 'SpaceGrotesk';
const String textFont = 'Inter';

class Palette {
  const Palette._(this.dark);

  factory Palette.of(BuildContext context) => Palette._(Theme.of(context).brightness == Brightness.dark);

  final bool dark;

  Color get page => dark ? const Color(0xFF131417) : const Color(0xFFF4F3EE);
  Color get surface => dark ? const Color(0xFF1C1E22) : const Color(0xFFFFFFFF);
  Color get sunken => dark ? const Color(0xFF181A1D) : const Color(0xFFEBE9E2);
  Color get ink => dark ? const Color(0xFFEDECE7) : const Color(0xFF16171A);
  Color get muted => dark ? const Color(0xFFA9ABB2) : const Color(0xFF55575E);
  Color get rule => dark ? const Color(0xFF2E3036) : const Color(0xFFDDDBD3);

  /// The main action: black ink by day, the highlighter by night.
  Color get action => dark ? const Color(0xFFFFC93C) : const Color(0xFF16171A);
  Color get onAction => dark ? const Color(0xFF16171A) : const Color(0xFFFFFFFF);

  /// The highlighter: a fill, never text on paper.
  Color get highlight => const Color(0xFFFFC93C);
  Color get onHighlight => const Color(0xFF16171A);

  /// Links and quiet actions.
  Color get link => dark ? const Color(0xFF9DB8FF) : const Color(0xFF2443B8);
  Color get success => dark ? const Color(0xFF7FD8A2) : const Color(0xFF15703A);
  Color get danger => dark ? const Color(0xFFFF9C8F) : const Color(0xFFB42318);
}

/// Spacing, from the design guide's one scale.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double x2 = 32;
  static const double x3 = 48;
  static const double x4 = 64;
}

ThemeData organiserTheme(Brightness brightness) {
  final Palette palette = Palette._(brightness == Brightness.dark);
  return ThemeData(
    brightness: brightness,
    fontFamily: textFont,
    scaffoldBackgroundColor: palette.page,
    colorScheme: ColorScheme.fromSeed(seedColor: palette.highlight, brightness: brightness, primary: palette.action, onPrimary: palette.onAction, surface: palette.surface, error: palette.danger),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: palette.muted)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: palette.muted)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: palette.ink, width: 2)),
    ),
  );
}

bool isNarrow(BuildContext context) => MediaQuery.sizeOf(context).width < 600;

/// A page's width-bounded column with the design guide's margins.
@DVFunctionalWidget()
Widget _pageColumn(BuildContext context, {required List<Widget> children, double maxWidth = 1120}) => DVBox(
      DVBox.list(
        children,
        spacing: 0,
        modifier: const DVModifier().maxWidth(maxWidth).paddingSymmetric(horizontal: isNarrow(context) ? Space.lg : Space.x2, vertical: Space.x2),
      ),
      const DVModifier().centered(),
    );

/// The page's one level-1 heading, with an optional line under it.
@DVFunctionalWidget()
Widget _pageTitle(BuildContext context, {required String title, String lead = ''}) {
  final Palette palette = Palette.of(context);
  return DVBox.list(<Widget>[
    DVText(title).modifier(const DVModifier().semanticHeading(1).fontFamily(displayFont).fontSize(isNarrow(context) ? 30 : 40).fontWeight(FontWeight.w700).lineHeight(1.15).color(palette.ink)),
    if (lead.isNotEmpty) DVText(lead).modifier(const DVModifier().maxWidth(680).fontFamily(textFont).fontSize(17).lineHeight(1.45).color(palette.muted)),
  ], spacing: Space.sm, modifier: const DVModifier().paddingOnly(bottom: Space.xl));
}

/// A heading inside a page.
@DVFunctionalWidget()
Widget _sectionTitle(BuildContext context, {required String title, int level = 2, double size = 22}) => DVText(title).modifier(
      const DVModifier().semanticHeading(level).fontFamily(displayFont).fontSize(size).fontWeight(FontWeight.w700).lineHeight(1.25).color(Palette.of(context).ink).paddingOnly(top: level == 2 ? Space.xl : 0, bottom: Space.sm),
    );

/// Running text.
@DVFunctionalWidget()
Widget _bodyText(BuildContext context, {required String text, double size = 16, bool muted = false, bool bold = false, Color? color}) => DVText(text).modifier(
      const DVModifier()
          .fontFamily(textFont)
          .fontSize(size)
          .lineHeight(1.45)
          .fontWeight(bold ? FontWeight.w600 : FontWeight.w400)
          .color(color ?? (muted ? Palette.of(context).muted : Palette.of(context).ink)),
    );

/// A white card on the desk, holding a group.
@DVFunctionalWidget()
Widget _panel(BuildContext context, {required List<Widget> children, double padding = Space.xl, double spacing = Space.md}) {
  final Palette palette = Palette.of(context);
  return DVBox.list(
    children,
    spacing: spacing,
    modifier: const DVModifier().backgroundColor(palette.surface).rounded(12).border(Border.all(color: palette.rule)).padding(padding),
  );
}

/// The screen's one main action.
@DVFunctionalWidget()
Widget _primaryButton(BuildContext context, {required String label, required String tooltip, required VoidCallback onTap, bool busy = false}) {
  final Palette palette = Palette.of(context);
  return DVText(busy ? 'Working…' : label).modifier(
    const DVModifier()
        .fontFamily(textFont)
        .fontSize(16)
        .fontWeight(FontWeight.w600)
        .color(busy ? palette.page : palette.onAction)
        .backgroundColor(busy ? palette.muted : palette.action)
        .rounded(8)
        .paddingSymmetric(horizontal: Space.xl, vertical: Space.md)
        .minimumTapTarget()
        .tooltip(tooltip)
        .onTap(busy ? () {} : onTap),
  );
}

/// A quieter action next to the main one.
@DVFunctionalWidget()
Widget _quietButton(BuildContext context, {required String label, required String tooltip, required VoidCallback onTap, Color? color, double size = 16}) => DVText(label).modifier(
      const DVModifier()
          .fontFamily(textFont)
          .fontSize(size)
          .fontWeight(FontWeight.w600)
          .color(color ?? Palette.of(context).link)
          .paddingSymmetric(horizontal: Space.md, vertical: Space.md)
          .minimumTapTarget()
          .tooltip(tooltip)
          .onTap(onTap),
    );

/// A link to another page of the app, drawn as underlined text.
@DVFunctionalWidget()
Widget _routeLink(BuildContext context, {required String label, required DVRouteTarget to, required String tooltip, double size = 16, bool muted = false}) => DVNavLink(
      to: to,
      preview: DVLinkPreview.none,
      semanticLabel: '$label: $tooltip',
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: DVText(label).modifier(
        const DVModifier()
            .fontFamily(textFont)
            .fontSize(size)
            .fontWeight(muted ? FontWeight.w400 : FontWeight.w600)
            .color(muted ? Palette.of(context).muted : Palette.of(context).link)
            .decoration(TextDecoration.underline)
            .tooltip(tooltip),
      ),
    );

/// A labelled text field: the label is always visible, never only a placeholder.
@DVFunctionalWidget()
Widget _field(
  BuildContext context, {
  required String label,
  required String value,
  required ValueChanged<String> onChanged,
  String hint = '',
  String? error,
  bool multiline = false,
  VoidCallback? onSubmitted,
}) =>
    DVText(value).modifier(
      const DVModifier()
          .input(label: label, hint: hint.isEmpty ? null : hint, error: error, multiline: multiline, onChanged: onChanged, onSubmitted: onSubmitted)
          .fontFamily(textFont)
          .fontSize(16)
          .paddingOnly(bottom: Space.md),
    );

/// A message under a form: what went wrong, or that it worked.
@DVFunctionalWidget()
Widget _notice(BuildContext context, {required String text, bool good = false}) {
  final Palette palette = Palette.of(context);
  return DVText(text).modifier(
    const DVModifier().fontFamily(textFont).fontSize(15).fontWeight(FontWeight.w600).color(good ? palette.success : palette.danger).paddingOnly(top: Space.sm).semanticRole('status'),
  );
}

/// One choice out of a few, as a row of buttons; the chosen one is filled
/// and says so to a screen reader.
@DVFunctionalWidget()
Widget _choiceRow(BuildContext context, {required String label, required List<(String, String)> options, required String selected, required ValueChanged<String> onChanged}) {
  final Palette palette = Palette.of(context);
  return DVBox.list(<Widget>[
    DVText(label).modifier(const DVModifier().fontFamily(textFont).fontSize(14).fontWeight(FontWeight.w600).color(palette.muted)),
    DVBox.wrapLine(<Widget>[
      for (final (String value, String optionLabel) in options)
        DVText(optionLabel).modifier(
          const DVModifier()
              .fontFamily(textFont)
              .fontSize(15)
              .fontWeight(FontWeight.w600)
              .color(value == selected ? palette.onAction : palette.ink)
              .backgroundColor(value == selected ? palette.action : palette.surface)
              .border(Border.all(color: value == selected ? palette.action : palette.rule))
              .rounded(8)
              .paddingSymmetric(horizontal: Space.md, vertical: Space.sm)
              .minimumTapTarget()
              .semanticLabel('$label: $optionLabel${value == selected ? ', chosen' : ''}')
              .tooltip(value == selected ? '$optionLabel is chosen' : 'Choose $optionLabel')
              .onTap(() => onChanged(value)),
        ),
    ], spacing: Space.sm, crossAlign: DVCrossAlign.center),
  ], spacing: Space.xs, modifier: const DVModifier().paddingOnly(bottom: Space.md));
}

/// A short "loading" line while the server answers.
@DVFunctionalWidget()
Widget _loadingLine(BuildContext context) => const DVText('Loading…').modifier(const DVModifier().fontFamily(textFont).fontSize(15).color(Palette.of(context).muted).semanticRole('status'));

/// A small label on a task: its priority, due day or who has it.
@DVFunctionalWidget()
Widget _tag(BuildContext context, {required String text, bool strong = false, bool alarm = false}) {
  final Palette palette = Palette.of(context);
  return DVText(text).modifier(
    const DVModifier()
        .fontFamily(textFont)
        .fontSize(13)
        .fontWeight(FontWeight.w600)
        .color(alarm ? palette.danger : (strong ? palette.onHighlight : palette.muted))
        .backgroundColor(strong ? palette.highlight : palette.sunken)
        .rounded(6)
        .paddingSymmetric(horizontal: Space.sm, vertical: Space.xs),
  );
}

/// The tags a task card shows: priority (only when not normal), due day, assignee.
List<Widget> taskTags(Task task, DateTime today) {
  final TaskPriority priority = priorityFrom(task.priority) ?? TaskPriority.normal;
  final TaskFacts facts = factsOf(task);
  return <Widget>[
    if (priority != TaskPriority.normal) Tag(text: priority.label, strong: priority.rank >= TaskPriority.high.rank),
    if (task.due.isNotEmpty) Tag(text: isOverdue(facts, today) ? 'Overdue · ${dueLabel(task.due, today)}' : dueLabel(task.due, today), alarm: isOverdue(facts, today), strong: dueBucketOf(task.due, today) == DueBucket.today && statusFrom(task.status) != TaskStatus.done),
    if (task.assigneeName.isNotEmpty) Tag(text: task.assigneeName),
  ];
}

/// The parts of a task the rules sort and filter by.
TaskFacts factsOf(Task task) => TaskFacts(title: task.title, priority: task.priority, due: task.due, status: task.status);

/// What to tell the person when a server call fails: the server's own words
/// for a refusal, a plain line for anything else.
String problemText(Object error) {
  if (error is DVBackendFunctionException && error.message.trim().isNotEmpty) return error.message;
  return 'That did not go through. Check your connection and try again.';
}

/// Runs [work] once after the first frame, for loading a page's data.
void onFirstFrame(BuildContext context, DVSignal<bool> started, VoidCallback work) {
  if (started.read()) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted || started.read()) return;
    started.value = true;
    work();
  });
}
