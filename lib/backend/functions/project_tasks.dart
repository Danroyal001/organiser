// POST /api/project_tasks: every task in a project.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<List<Task>> _projectTasks(DVContext context, String projectId) async => tasksOf(await signedIn(context), projectId);
