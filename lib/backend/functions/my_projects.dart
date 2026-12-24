// POST /api/my_projects: every project in the signed-in person's workspaces.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<List<Project>> _myProjects(DVContext context) async => allProjectsOf(await signedIn(context));
