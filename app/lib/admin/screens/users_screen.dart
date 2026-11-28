import 'package:flutter/material.dart';

import '../../core/widgets/bordered_card.dart';
import '../admin_strings.dart';
import '../widgets/admin_page.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AdminStrings.of(context);
    return AdminPage(
      title: strings.users,
      children: [
        BorderedCard(margin: EdgeInsets.zero, child: Text(strings.noUsers)),
      ],
    );
  }
}
