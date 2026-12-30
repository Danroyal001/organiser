// POST /api/rename_workspace: the owner renames a workspace.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Workspace> _renameWorkspace(DVContext context, String workspaceId, String name) async => renameWorkspaceAs(await signedIn(context), workspaceId, name);
