import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/profile_content_controller.dart';
import '../../../utils/colors.dart';
import '../../../utils/dimensions.dart';
import '../../../widgets/custom_appbar.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/snackbars.dart';

/// Figma "New product" (company): photo, name, description and who can see
/// it. Saves through POST /api/products.
class CreateProductScreen extends StatefulWidget {
  const CreateProductScreen({super.key});

  @override
  State<CreateProductScreen> createState() => _CreateProductScreenState();
}

class _CreateProductScreenState extends State<CreateProductScreen> {
  final ProfileContentController controller =
      Get.find<ProfileContentController>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  File? image;
  String visibility = 'General';

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    Get.back();
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => image = File(picked.path));
  }

  void _showImageSourceSheet() {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a photo'),
                onTap: () => _pickImage(ImageSource.camera),
              ),
              if (image != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    'Remove photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Get.back();
                    setState(() => image = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final priceText = priceController.text.trim().replaceAll(',', '');
    final price = priceText.isEmpty ? null : double.tryParse(priceText);
    if (priceText.isNotEmpty && price == null) {
      CustomSnackBar.failure(message: 'Enter a price as a number, e.g. 25.99');
      return;
    }

    final created = await controller.createProduct(
      name: nameController.text,
      description: descriptionController.text,
      price: price,
      visibility: visibility,
      image: image,
    );
    if (created && mounted) Get.back();
  }

  Widget _audienceChip(String value, String label) {
    final selected = visibility == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => visibility = value),
      selectedColor: AppColors.primary1,
      labelStyle: TextStyle(
        fontFamily: 'Poppins',
        color: selected ? AppColors.primary5 : AppColors.grey5,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        leadingIcon: InkWell(
          onTap: Get.back,
          child: const Icon(CupertinoIcons.xmark),
        ),
        title: 'New product',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.width20,
            vertical: Dimensions.height20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: _showImageSourceSheet,
                borderRadius: BorderRadius.circular(Dimensions.radius15),
                child: Container(
                  height: Dimensions.height100 * 2,
                  decoration: BoxDecoration(
                    color: AppColors.grey2,
                    borderRadius: BorderRadius.circular(Dimensions.radius15),
                    image:
                        image == null
                            ? null
                            : DecorationImage(
                              image: FileImage(image!),
                              fit: BoxFit.cover,
                            ),
                  ),
                  alignment: Alignment.center,
                  child:
                      image != null
                          ? null
                          : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                color: AppColors.grey5,
                                size: Dimensions.iconSize30,
                              ),
                              SizedBox(height: Dimensions.height5),
                              Text(
                                'Add product photo',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.grey5,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
              SizedBox(height: Dimensions.height20),
              CustomTextField(
                controller: nameController,
                labelText: 'Product name',
                hintText: 'Product name',
              ),
              SizedBox(height: Dimensions.height20),
              CustomTextField(
                controller: descriptionController,
                labelText: 'Description',
                hintText: 'Description',
                maxLines: 4,
              ),
              SizedBox(height: Dimensions.height20),
              CustomTextField(
                controller: priceController,
                labelText: 'Price (optional)',
                hintText: 'Price (optional)',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              SizedBox(height: Dimensions.height20),
              Text(
                'Who can see this',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: Dimensions.font14,
                  color: AppColors.grey5,
                ),
              ),
              SizedBox(height: Dimensions.height10),
              Wrap(
                spacing: Dimensions.width10,
                children: [
                  _audienceChip('General', 'Everyone'),
                  _audienceChip('Elite', 'Pro/Elite stylists'),
                ],
              ),
              SizedBox(height: Dimensions.height30),
              Obx(
                () => CustomButton(
                  text: 'Post product',
                  onPressed: _submit,
                  isLoading: controller.isCreatingProduct.value,
                  isDisabled: controller.isCreatingProduct.value,
                  backgroundColor: AppColors.primary5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
