import 'package:flutter/material.dart';

import '../../widgets/pending_content_page.dart';

// TODO: real content. Needs a content source (or, for blocked accounts, a
// GET /api/blocks list endpoint); see the Figma gap report.
class BlockedAccountsScreen extends StatelessWidget {
  const BlockedAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PendingContentPage(
      title: 'Blocked account',
      message: "The list of accounts you've blocked isn't available yet.",
    );
  }
}
