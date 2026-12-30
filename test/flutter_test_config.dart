// Every generated page is a deferred library, and a widget test runs in fake
// time while a deferred load finishes in real time: load them all first.
import 'dart:async';

import 'package:organiser/dartvel_client/dartvel_client.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await dvLoadDeferredPages(dartvelDeferredPageLoaders);
  await testMain();
}
