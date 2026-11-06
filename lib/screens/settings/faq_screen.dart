import 'package:flutter/material.dart';

import '../../widgets/pending_content_page.dart';

// TODO: real content. Needs a content source (or, for blocked accounts, a
// GET /api/blocks list endpoint); see the Figma gap report.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PendingContentPage(
      title: 'FAQ',
      message: 'Frequently asked questions will be available here soon.',
    );
  }
}
