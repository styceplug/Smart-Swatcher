import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/user_controller.dart';
import '../../models/user_model.dart';
import '../../routes/routes.dart';
import '../../utils/colors.dart';
import '../../utils/dimensions.dart';
import '../../widgets/app_cached_network_image.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/empty_state_widget.dart';

/// Figma "Networks": the accounts you're connected to, opened from the
/// Networks count on your profile. Uses GET /api/connections?status=accepted.
class NetworksScreen extends StatefulWidget {
  const NetworksScreen({super.key});

  @override
  State<NetworksScreen> createState() => _NetworksScreenState();
}

class _NetworksScreenState extends State<NetworksScreen> {
  final UserController controller = Get.find<UserController>();
  final RxString query = ''.obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => controller.fetchAcceptedConnections(),
    );
  }

  List<ConnectionPeerModel> _filtered() {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return controller.acceptedConnections;
    return controller.acceptedConnections
        .where(
          (peer) =>
              peer.name.toLowerCase().contains(q) ||
              (peer.username?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        leadingIcon: BackButton(onPressed: Get.back),
        customTitle: Obx(
          () => Text(
            '${controller.acceptedConnections.length} Connect',
            style: TextStyle(
              fontSize: Dimensions.font18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.width20,
                vertical: Dimensions.height10,
              ),
              child: CustomTextField(
                hintText: 'Search by name or username',
                prefixIcon: Icons.search,
                onChanged: (value) => query.value = value,
              ),
            ),
            Expanded(
              child: Obx(() {
                final peers = _filtered();
                if (controller.isFetchingAcceptedConnections.value &&
                    controller.acceptedConnections.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary5),
                  );
                }
                if (peers.isEmpty) {
                  return EmptyState(
                    message:
                        query.value.isEmpty
                            ? 'No connections yet'
                            : 'No connections match your search',
                    imageAsset: 'search-icon',
                  );
                }
                return RefreshIndicator(
                  onRefresh: controller.fetchAcceptedConnections,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.width20,
                      vertical: Dimensions.height10,
                    ),
                    itemCount: peers.length,
                    separatorBuilder:
                        (_, __) => Divider(color: AppColors.grey2, height: 1),
                    itemBuilder: (_, index) => _PeerTile(peer: peers[index]),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeerTile extends StatelessWidget {
  const _PeerTile({required this.peer});

  final ConnectionPeerModel peer;

  @override
  Widget build(BuildContext context) {
    final size = Dimensions.height50;
    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.otherProfileScreen, arguments: peer.id),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: Dimensions.height12),
        child: Row(
          children: [
            AppCachedNetworkImage(
              imageUrl: peer.profileImageUrl,
              width: size,
              height: size,
              borderRadius: BorderRadius.circular(size),
              placeholderIcon: Icons.person_outline,
            ),
            SizedBox(width: Dimensions.width10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    peer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: Dimensions.font15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (peer.username?.trim().isNotEmpty == true)
                    Text(
                      '@${peer.username}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: Dimensions.font13,
                        color: AppColors.grey5,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.grey4),
          ],
        ),
      ),
    );
  }
}
