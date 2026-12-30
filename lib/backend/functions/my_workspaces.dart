// POST /api/my_workspaces: the workspaces the signed-in person is in.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<List<Workspace>> _myWorkspaces(DVContext context) async => workspacesOf(await signedIn(context));
