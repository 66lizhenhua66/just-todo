import 'package:flutter/material.dart';

class AdaptiveScaffold extends StatelessWidget {
  final Widget sidebar;
  final Widget body;
  final PreferredSizeWidget? appBar;

  const AdaptiveScaffold({
    super.key,
    required this.sidebar,
    required this.body,
    this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 600) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            SizedBox(width: 280, child: sidebar),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: appBar,
      drawer: Drawer(child: sidebar),
      body: body,
    );
  }
}
