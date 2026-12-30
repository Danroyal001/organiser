// POST /api/join_workspace: join a workspace with its code.
import 'package:dartvel_core/dartvel.dart';

import '../../dartvel_client/dartvel_server.dart';
import '../organiser.dart';

@DVBackendFunction(middleware: [DVMiddlewares.rateLimit])
Future<Workspace> _joinWorkspace(DVContext context, String code) async => joinWithCode(await signedIn(context), code);
