import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/dimensions.dart';
import 'custom_appbar.dart';
import 'empty_state_widget.dart';

/// A titled page for screens whose content or backend isn't ready yet, so the
/// user sees what the page is for instead of a blank white Scaffold.
class PendingContentPage extends StatelessWidget {
  const PendingContentPage({
    super.key,
    required this.title,
    required this.message,
    this.imageAsset = 'search-icon',
  });

  final String title;
  final String message;
  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        leadingIcon: BackButton(onPressed: Get.back),
        title: title,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Dimensions.width20),
          child: EmptyState(message: message, imageAsset: imageAsset),
        ),
      ),
    );
  }
}
