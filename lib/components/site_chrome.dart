// The header with its menu and account links, and the footer, on every page.
import 'package:flutter/widgets.dart';

import '../dartvel_client/dartvel_client.dart';
import 'ui.dart';

@DVFunctionalWidget()
Widget _siteHeader(BuildContext context) {
  final Palette palette = Palette.of(context);
  final bool narrow = MediaQuery.sizeOf(context).width < 900;
  final DVSignal<bool> menuOpen = context.signal(false);
  final bool signedIn = DV.Auth.user.watch(context) != null;

  Widget navLink(String label, DVRouteTarget to, String hint) => DVNavLink(
        to: to,
        preview: DVLinkPreview.none,
        semanticLabel: label,
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        child: DVText(label).modifier(const DVModifier().fontFamily(textFont).fontSize(15).fontWeight(FontWeight.w600).color(palette.ink).tooltip(hint)),
      );

  Future<void> signOut() async {
    await DV.Auth.signOut();
    menuOpen.value = false;
    if (context.mounted) context.navigateToPage(DVRoutes.index);
  }

  final List<Widget> links = <Widget>[
    if (signedIn) ...<Widget>[
      navLink('My tasks', DVRoutes.today, 'Everything assigned to you, by when it is due'),
      navLink('Workspaces', DVRoutes.workspaces, 'Your workspaces and their projects'),
      navLink('Account', accountRoute(DVAccountPage.profile), 'Your email, password, devices, or delete your account'),
      QuietButton(label: 'Sign out', tooltip: 'Sign out on this device', onTap: signOut, size: 15),
    ] else ...<Widget>[
      navLink('Sign in', accountRoute(DVAccountPage.signIn), 'Sign in to your workspaces'),
      DVNavLink(
        to: accountRoute(DVAccountPage.signUp),
        preview: DVLinkPreview.none,
        semanticLabel: 'Sign up free',
        child: const DVText('Sign up free').modifier(
          const DVModifier().fontFamily(textFont).fontSize(15).fontWeight(FontWeight.w600).color(palette.onAction).backgroundColor(palette.action).rounded(8).paddingSymmetric(horizontal: Space.lg, vertical: Space.md).minimumTapTarget().tooltip('Make an account; it takes a minute'),
        ),
      ),
    ],
  ];

  final Widget brand = DVNavLink(
    to: DVRoutes.index,
    preview: DVLinkPreview.none,
    semanticLabel: 'Organiser home',
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: DVBox.row(<Widget>[
      DVBox.image(const DVImage.asset('assets/icon.png', alt: ''), width: 32, height: 32),
      const DVText('Organiser').modifier(const DVModifier().fontFamily(displayFont).fontSize(21).fontWeight(FontWeight.w700).lineHeight(1.5).color(palette.ink).tooltip('Organiser home')),
    ], spacing: Space.sm, crossAlign: DVCrossAlign.center),
  );

  return DVBox.list(<Widget>[
    DVBox.row(<Widget>[
      brand,
      if (narrow)
        DVText(menuOpen.value ? 'Close' : 'Menu').modifier(
          const DVModifier()
              .fontFamily(textFont)
              .fontSize(15)
              .fontWeight(FontWeight.w600)
              .color(palette.ink)
              .border(Border.all(color: palette.rule))
              .rounded(8)
              .paddingSymmetric(horizontal: Space.lg, vertical: Space.sm)
              .minimumTapTarget()
              .tooltip(menuOpen.value ? 'Close the menu' : 'Open the menu')
              .onTap(() => menuOpen.value = !menuOpen.read()),
        )
      else
        DVBox.row(links, spacing: Space.xl, crossAlign: DVCrossAlign.center),
    ], align: DVAlign.spaceBetween, crossAlign: DVCrossAlign.center),
    if (narrow && menuOpen.value) DVBox.list(links, spacing: 0, modifier: const DVModifier().paddingOnly(bottom: Space.sm)),
  ], spacing: 0, modifier: const DVModifier().backgroundColor(palette.surface).border(Border(bottom: BorderSide(color: palette.rule))).paddingSymmetric(horizontal: narrow ? Space.lg : Space.x2, vertical: Space.sm));
}

@DVFunctionalWidget()
Widget _siteFooter(BuildContext context) {
  final Palette palette = Palette.of(context);
  return DVBox.wrapLine(<Widget>[
    const BodyText(text: 'Organiser, by SigmaDev Digital.', size: 14, muted: true),
    const RouteLink(label: 'Privacy', to: DVRoutes.privacy, tooltip: 'What Organiser keeps about you', size: 14),
    const RouteLink(label: 'Terms of use', to: DVRoutes.terms, tooltip: 'The terms of using Organiser', size: 14),
    // Owner, 30 Dec 2026: the copyright is the company's, and a real link
    // (same tab) to the page of all our apps.
    DVNavLink.external(
      'https://tools.sigmadev.digital/',
      target: DVLinkTarget.sameTab,
      preview: DVLinkPreview.none,
      semanticLabel: 'SigmaDev Digital Ltd: more apps',
      child: DVText('© ${DateTime.now().year} SigmaDev Digital Ltd').modifier(
        DVModifier().fontFamily(textFont).fontSize(14).color(palette.muted).minimumTapTarget().tooltip('SigmaDev Digital Ltd: more apps'),
      ),
    ),
  ], spacing: Space.xl, crossAlign: DVCrossAlign.center, modifier: const DVModifier().border(Border(top: BorderSide(color: palette.rule))).paddingSymmetric(horizontal: isNarrow(context) ? Space.lg : Space.x2, vertical: Space.xl));
}

/// Where the generated router serves one of the prebuilt account pages.
DVRouteTarget accountRoute(DVAccountPage page) => dartvelAccountPages.firstWhere((DVAccountPageEntry entry) => entry.page == page).target;
