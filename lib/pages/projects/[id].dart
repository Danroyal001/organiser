import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';

@DVPage(
  title: 'Project – Organiser',
  description: 'A project as a board of To do, Doing and Done, or as a list filtered by status and due date.',
)
Widget _projectPage(BuildContext context) => ProjectScreen(id: context.dvParams['id'] ?? '');
