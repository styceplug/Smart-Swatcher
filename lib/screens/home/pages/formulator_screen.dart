import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smart_swatcher/utils/colors.dart';
import 'package:smart_swatcher/utils/dimensions.dart';
import 'package:smart_swatcher/widgets/custom_appbar.dart';
import 'package:smart_swatcher/widgets/custom_textfield.dart';
import 'package:smart_swatcher/widgets/empty_state_widget.dart';
import 'package:smart_swatcher/widgets/folder_card.dart';

import '../../../controllers/folder_controller.dart';
import '../../../models/folder_model.dart';
import '../../../routes/routes.dart';
import '../../../widgets/custom_button.dart';

class FormulatorScreen extends StatefulWidget {
  const FormulatorScreen({super.key});

  @override
  State<FormulatorScreen> createState() => _FormulatorScreenState();
}

class _FormulatorScreenState extends State<FormulatorScreen>
    with AutomaticKeepAliveClientMixin {
  final ClientFolderController controller = Get.find<ClientFolderController>();

  // 2. Search State
  final TextEditingController searchInputCtrl = TextEditingController();
  final RxString searchQuery = ''.obs; // Reactive variable for search

  @override
  bool get wantKeepAlive => true;

  Future<void> _renameFolder(ClientFolderModel folder) async {
    final nameController = TextEditingController(text: folder.clientName ?? '');
    final newName = await Get.dialog<String>(
      AlertDialog(
        title: const Text('Rename folder'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Folder name'),
          onSubmitted: (value) => Get.back(result: value.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Get.back(result: nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    if (newName == null || newName.isEmpty || newName == folder.clientName) {
      return;
    }
    await Get.find<ClientFolderController>().renameFolder(folder, newName);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for KeepAlive

    return Container(
      width: Dimensions.screenWidth,
      height: Dimensions.screenHeight,
      padding: EdgeInsets.fromLTRB(
        0,
        Dimensions.width20,
        0,
        Dimensions.height20 + kBottomNavigationBarHeight,
      ),
      child: Stack(
        children: [
          Column(
            children: [
              CustomAppbar(
                centerTitle: false,
                customTitle: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [Text('Formulator')],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: Dimensions.width20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // --- SEARCH BAR ---
                      CustomTextField(
                        controller: searchInputCtrl,
                        prefixIcon: Icons.search,
                        hintText: 'Search for client\'s name',
                        // Update search query on type
                        onChanged: (val) => searchQuery.value = val,
                      ),
                      SizedBox(height: Dimensions.height20),

                      // --- MAIN CONTENT AREA (Reactive) ---
                      Expanded(
                        child: Obx(() {
                          // A. LOADING STATE
                          if (controller.isFetching.value) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary5,
                              ),
                            );
                          }

                          // Filter Logic: Search Filter
                          final filteredList =
                              controller.foldersList.where((folder) {
                                return folder.clientName!
                                    .toLowerCase()
                                    .contains(searchQuery.value.toLowerCase());
                              }).toList();

                          // B. EMPTY STATE (No Clients or No Search Results)
                          if (filteredList.isEmpty) {
                            // If user is searching and finds nothing
                            if (searchQuery.value.isNotEmpty) {
                              return Center(
                                child: Text(
                                  "No clients found matching '${searchQuery.value}'",
                                ),
                              );
                            }

                            // If actually no data (Your Empty Design)
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  height: Dimensions.height20 * 10,
                                  // Adjusted height
                                  child: EmptyState(
                                    message:
                                        'No client folder yet, create one to start adding formulations',
                                    imageAsset: 'file-icon',
                                  ),
                                ),
                                SizedBox(height: Dimensions.height20),
                                CustomButton(
                                  text: 'Create Folder',
                                  backgroundColor: AppColors.primary5,
                                  onPressed:
                                      () => Get.toNamed(AppRoutes.createFolder),
                                ),
                              ],
                            );
                          }

                          // C. GRID VIEW (Success)
                          return RefreshIndicator(
                            onRefresh: () async => await controller.getFolders(),
                            color: AppColors.primary5,
                            child: GridView.builder(
                              padding: EdgeInsets.only(bottom: Dimensions.height100),
                              physics: const BouncingScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: Dimensions.height15,
                                crossAxisSpacing: Dimensions.width15,
                                childAspectRatio: 1.1,
                              ),
                              itemCount: filteredList.length,
                              itemBuilder: (context, index) {
                                // 1. Define the folder variable here based on index
                                final folder = filteredList[index];

                                return FolderCard(
                                  clientName: folder.clientName ?? '',
                                  onRename: () => _renameFolder(folder),
                                  onTap: () {
                                    // 2. FIX: Set the current folder ONLY when tapped
                                    // It's cleaner to use 'controller' if it's already defined in the widget,
                                    // otherwise Get.find is fine.
                                    Get.find<ClientFolderController>().currentFolder.value = folder;

                                    // 3. Navigate
                                    Get.toNamed(
                                      AppRoutes.folderScreen,
                                      arguments: folder,
                                    );
                                  },
                                );
                              },
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            right: Dimensions.width20,
            bottom: Dimensions.height50 + kBottomNavigationBarHeight,
            child: InkWell(
              onTap: () {
                Get.toNamed(AppRoutes.createFolder);
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.width15,
                  vertical: Dimensions.height15,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary4,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(Icons.add, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
