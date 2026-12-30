import 'package:material_ui/material_ui.dart';

import 'components/ui.dart';
import 'dartvel_client/dartvel_client.dart';

/// The app's root: the framework's router in Organiser's paper (light) and
/// graphite (dark) themes, following the device's setting.
@DVAppRoot()
Widget _organiserRoot(BuildContext context, DVAppParts parts) => MaterialApp.router(
      title: 'Organiser',
      debugShowCheckedModeBanner: false,
      themeMode: .system,
      theme: organiserTheme(.light),
      darkTheme: organiserTheme(.dark),
      routerConfig: parts.router,
    );
