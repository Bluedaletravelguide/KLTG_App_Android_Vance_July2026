import 'package:flutter/material.dart';

/// Body wrapper for content pages (pages without the bottom navigation bar).
///
/// The app runs edge-to-edge, so without this the end of a page is drawn
/// behind the Android system navigation bar (3-button or gesture), and in
/// landscape behind a side 3-button bar or display cutout. This insets the
/// body from the bottom, left and right system insets. The top is left to
/// the AppBar / SliverAppBar, which already handles the status bar.
///
/// Use it as `Scaffold(body: ContentSafeArea(child: ...))`: the Scaffold's
/// background still fills the area behind the system bar, and floating
/// action buttons keep their own (Scaffold-managed) placement. Inner
/// SafeAreas and padding-less ListViews see the insets as already consumed,
/// so nothing gets padded twice.
class ContentSafeArea extends StatelessWidget {
  final Widget child;

  const ContentSafeArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) => SafeArea(top: false, child: child);
}
