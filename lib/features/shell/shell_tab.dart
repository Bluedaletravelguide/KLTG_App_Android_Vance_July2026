import 'package:flutter/material.dart';

/// The five bottom-navigation tabs, in bar order.
enum ShellTab {
  home('Home', Icons.home_outlined, Icons.home),
  explore('Explore', Icons.explore_outlined, Icons.explore),
  maps('Maps', Icons.map_outlined, Icons.map),
  ebook('E-Book', Icons.menu_book_outlined, Icons.menu_book),
  passport('Passport', Icons.approval_outlined, Icons.approval);

  const ShellTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Name of the tab's root route, which is also its analytics screen name.
  String get routeName => '/$name';
}
