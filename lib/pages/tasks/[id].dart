import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';

@DVPage(
  title: 'Task – Organiser',
  description: 'One task: title, notes, due date, priority, status and who has it.',
)
Widget _taskPage(BuildContext context) => TaskScreen(id: context.dvParams['id'] ?? '');
