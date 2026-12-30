// POST /api/delete_task: delete a task.
import 'package:dartvel_core/dartvel.dart';

import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<bool> _deleteTask(DVContext context, String taskId) async {
  await removeTask(await signedIn(context), taskId);
  return true;
}
