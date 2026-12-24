// POST /api/get_workspace: one workspace the signed-in person is in.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<Workspace> _getWorkspace(DVContext context, String workspaceId) async => workspaceFor(await signedIn(context), workspaceId);
