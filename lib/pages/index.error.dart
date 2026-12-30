import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';

@DVFunctionalWidget()
Widget _indexPageError(BuildContext context) => const PageColumn(maxWidth: 760, children: <Widget>[
      PageTitle(title: 'Something went wrong', lead: 'This page could not load. Check your connection and try again.'),
      RouteLink(label: 'Go to the home page', to: DVRoutes.index, tooltip: 'Back to the start'),
    ]);
