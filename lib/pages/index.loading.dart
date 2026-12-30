import 'package:flutter/widgets.dart';
import '../dartvel_client/dartvel_client.dart';

@DVFunctionalWidget()
Widget _indexPageLoading(BuildContext context) => const PageColumn(children: <Widget>[LoadingLine()]);
