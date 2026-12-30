// POST /api/create_task: add a task to a project.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Task> _createTask(DVContext context, String projectId, String title, String due, String priority, String status, String assigneeId) async =>
    addTask(await signedIn(context), projectId: projectId, title: title, due: due, priority: priority, status: status, assigneeId: assigneeId);
