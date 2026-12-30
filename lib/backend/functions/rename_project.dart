// POST /api/rename_project: rename a project.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Project> _renameProject(DVContext context, String projectId, String name) async => renameProjectAs(await signedIn(context), projectId, name);
