import 'package:flutter/material.dart';
import '../widgets/top_menu.dart';
import '../widgets/footer_menu.dart';

class MainLayout extends StatelessWidget {
  final String title;
  final Widget child;
  final int currentIndex;

  const MainLayout({
    super.key,
    required this.title,
    required this.child,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopMenu(title: title),
      body: SafeArea(child: child),
      bottomNavigationBar: FooterMenu(currentIndex: currentIndex),
    );
  }
}
