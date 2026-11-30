import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/colors.dart';
import '../../utils/dimensions.dart';
import '../../widgets/custom_appbar.dart';

/// The accounts the signed-in user has blocked, with an Unblock action on each.
/// Backed by `GET /api/blocks`; unblocking calls `DELETE /api/blocks/{id}`.
class BlockedAccountsScreen extends StatefulWidget {
  const BlockedAccountsScreen({super.key});

  @override
  State<BlockedAccountsScreen> createState() => _BlockedAccountsScreenState();
}

class _BlockedAccountsScreenState extends State<BlockedAccountsScreen> {
  final AuthController authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      authController.loadBlockedAccounts();
    });
  }

  Future<void> _confirmUnblock(Map<String, dynamic> entry) async {
    final account = entry['account'] as Map<String, dynamic>?;
    final id = account?['id']?.toString();
    if (id == null || id.isEmpty) return;
    final name = _displayName(account);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unblock account?'),
        content: Text(
          '$name will be able to see your posts and message you again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Unblock'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await authController.unblockAccount(id);
    }
  }

  static String _displayName(Map<String, dynamic>? account) {
    final name = account?['name']?.toString().trim();
    if (name != null && name.isNotEmpty) return name;
    final username = account?['username']?.toString().trim();
    if (username != null && username.isNotEmpty) return '@$username';
    return 'This account';
  }

  Widget _avatar(Map<String, dynamic>? account) {
    final url = account?['profileImageUrl']?.toString();
    if (url == null || url.isEmpty) {
      return CircleAvatar(
        radius: Dimensions.height20,
        backgroundColor: AppColors.grey2,
        child: Icon(Icons.person, color: AppColors.grey4),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: Dimensions.height40,
        height: Dimensions.height40,
        fit: BoxFit.cover,
        placeholder: (_, __) => CircleAvatar(
          radius: Dimensions.height20,
          backgroundColor: AppColors.grey2,
        ),
        errorWidget: (_, __, ___) => CircleAvatar(
          radius: Dimensions.height20,
          backgroundColor: AppColors.grey2,
          child: Icon(Icons.person, color: AppColors.grey4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppbar(title: 'Blocked accounts'),
      body: SafeArea(
        child: Obx(() {
          if (authController.blockedAccountsLoading.value &&
              authController.blockedAccounts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final entries = authController.blockedAccounts;
          if (entries.isEmpty) {
            return RefreshIndicator(
              onRefresh: authController.loadBlockedAccounts,
              child: ListView(
                // Needs to scroll even when empty, or pull-to-refresh cannot fire.
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: Dimensions.height50 * 3),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Dimensions.width20,
                      ),
                      child: Text(
                        "You haven't blocked anyone.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Dimensions.font14,
                          fontWeight: FontWeight.w300,
                          fontFamily: 'Poppins',
                          color: AppColors.grey4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: authController.loadBlockedAccounts,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.width20,
                vertical: Dimensions.height20,
              ),
              itemCount: entries.length,
              separatorBuilder: (_, __) => Divider(color: AppColors.grey2),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final account = entry['account'] as Map<String, dynamic>?;
                final username = account?['username']?.toString();

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _avatar(account),
                  title: Text(
                    _displayName(account),
                    style: TextStyle(
                      fontSize: Dimensions.font14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  subtitle: username == null || username.isEmpty
                      ? null
                      : Text(
                          '@$username',
                          style: TextStyle(
                            fontSize: Dimensions.font12,
                            fontWeight: FontWeight.w300,
                            fontFamily: 'Poppins',
                            color: AppColors.grey4,
                          ),
                        ),
                  trailing: TextButton(
                    onPressed: () => _confirmUnblock(entry),
                    child: const Text('Unblock'),
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
