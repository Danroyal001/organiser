// POST /api/workspace_members: everyone in a workspace.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction()
Future<List<WorkspaceMember>> _workspaceMembers(DVContext context, String workspaceId) async => membersOf(await signedIn(context), workspaceId);
