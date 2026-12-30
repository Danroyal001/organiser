// POST /api/create_workspace: start a workspace and get its join code.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Workspace> _createWorkspace(DVContext context, String name) async => startWorkspace(await signedIn(context), name);
