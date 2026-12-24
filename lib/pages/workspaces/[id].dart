import 'package:flutter/widgets.dart';
import '../../dartvel_client/dartvel_client.dart';

@DVPage(
  title: 'Workspace – Organiser',
  description: 'A workspace: its projects, its join code and the people in it.',
)
Widget _workspacePage(BuildContext context) => WorkspaceScreen(id: context.dvParams['id'] ?? '');
