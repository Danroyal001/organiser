import 'package:flutter/widgets.dart';

import '../components/ui.dart';
import '../dartvel_client/dartvel_client.dart';

/// Every page sits between the header and the footer and scrolls as one document.
class const Layout({super.key, required super.child}) extends DartvelLayout {
  @override
  Widget build(BuildContext context) {
    final Palette palette = Palette.of(context);
    return DVBox.list(<Widget>[
      const SiteHeader(),
      DVBox(child, const DVModifier().minHeight(MediaQuery.sizeOf(context).height * 0.7)),
      const SiteFooter(),
    ], spacing: 0, modifier: const DVModifier().backgroundColor(palette.page)).scrollable();
  }
}
