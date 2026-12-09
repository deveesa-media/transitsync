import 'package:flutter/material.dart';

import '../widgets/admin_layout.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      AdminLayout(location: location, child: child);
}
