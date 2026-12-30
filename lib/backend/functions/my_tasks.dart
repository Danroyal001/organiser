// POST /api/my_tasks: the tasks assigned to the signed-in person.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<List<Task>> _myTasks(DVContext context) async => tasksAssignedTo(await signedIn(context));
