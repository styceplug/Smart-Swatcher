import 'package:flutter/material.dart';

import '../../widgets/pending_content_page.dart';

// TODO: real content. Needs a content source (or, for blocked accounts, a
// GET /api/blocks list endpoint); see the Figma gap report.
class TermsConditionScreen extends StatelessWidget {
  const TermsConditionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PendingContentPage(
      title: 'Terms and condition',
      message: 'Our terms and conditions will be available here soon.',
    );
  }
}
