// POST /api/delete_project: delete a project and its tasks.
import 'package:dartvel_core/dartvel.dart';

import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<bool> _deleteProject(DVContext context, String projectId) async {
  await removeProject(await signedIn(context), projectId);
  return true;
}
