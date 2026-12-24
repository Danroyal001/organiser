// POST /api/create_project: a new project in a workspace.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Project> _createProject(DVContext context, String workspaceId, String name) async => startProject(await signedIn(context), workspaceId, name);
