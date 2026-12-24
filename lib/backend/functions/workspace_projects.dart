// POST /api/workspace_projects: a workspace's projects.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<List<Project>> _workspaceProjects(DVContext context, String workspaceId) async => projectsOf(await signedIn(context), workspaceId);
