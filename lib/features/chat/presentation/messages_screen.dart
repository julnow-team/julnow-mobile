import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/widgets/coming_soon.dart';

// The Chat tab, there is no chat API yet
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).navChat,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: const ComingSoonView(icon: CupertinoIcons.chat_bubble),
    );
  }
}
