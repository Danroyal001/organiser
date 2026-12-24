// POST /api/set_task_status: move a task to another column.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Task> _setTaskStatus(DVContext context, String taskId, String status) async => moveTask(await signedIn(context), taskId, status);
