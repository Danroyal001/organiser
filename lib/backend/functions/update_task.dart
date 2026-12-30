// POST /api/update_task: save every field of a task.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Task> _updateTask(DVContext context, String taskId, String title, String taskNotes, String due, String priority, String status, String assigneeId) async =>
    changeTask(await signedIn(context), taskId: taskId, title: title, notes: taskNotes, due: due, priority: priority, status: status, assigneeId: assigneeId);
