// POST /api/get_task: one task.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<Task> _getTask(DVContext context, String taskId) async => taskFor(await signedIn(context), taskId);
