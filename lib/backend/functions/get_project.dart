// POST /api/get_project: one project.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<Project> _getProject(DVContext context, String projectId) async => projectFor(await signedIn(context), projectId);
