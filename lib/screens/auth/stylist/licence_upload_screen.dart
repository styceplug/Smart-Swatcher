import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

import '../../../controllers/auth_controller.dart';

import '../../../routes/routes.dart';
import '../../../utils/colors.dart';
import '../../../utils/dimensions.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/snackbars.dart';

class LicenceUploadScreen extends StatefulWidget {
  const LicenceUploadScreen({super.key});

  @override
  State<LicenceUploadScreen> createState() => _LicenceUploadScreenState();
}

class _LicenceUploadScreenState extends State<LicenceUploadScreen> {
  static const _maxBytes = 10 * 1024 * 1024;
  static const _documentTypes = [
    'Business License',
    'Cosmetology License',
    'Certification',
  ];

  final AuthController authController = Get.find<AuthController>();
  String documentType = _documentTypes.first;
  File? document;
  bool isUploading = false;

  Future<void> _pickDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    final path = result?.files.single.path;
    if (path == null) return;

    final file = File(path);
    if (await file.length() > _maxBytes) {
      CustomSnackBar.failure(message: 'The PDF must be 10MB or smaller');
      return;
    }
    setState(() => document = file);
  }

  // Submit used to open the login screen without uploading anything.
  Future<void> _submit() async {
    final file = document;
    if (file == null) {
      CustomSnackBar.failure(message: 'Upload your license as a PDF first');
      return;
    }

    setState(() => isUploading = true);
    try {
      final url = await authController.uploadCompanyLogoAndGetUrl(file);
      if (url == null) return;
      final saved = await authController.patchStylistData({
        'documentType': documentType,
        'documentUrl': url,
      });
      if (saved) Get.offAllNamed(AppRoutes.homeScreen);
    } finally {
      if (mounted) setState(() => isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: Dimensions.width50,
        leading: Container(
          margin: EdgeInsets.only(left: Dimensions.width20),
          alignment: Alignment.center,
          height: Dimensions.height10,
          width: Dimensions.width10,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.grey2,
          ),
          child: InkWell(
            onTap: Get.back,
            child: const Icon(Icons.chevron_left),
          ),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.width20,
            vertical: Dimensions.height20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Upload Your License',
                style: TextStyle(
                  fontSize: Dimensions.font22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Please provide a valid license or certification that includes your salon name.',
                style: TextStyle(
                  fontSize: Dimensions.font16,
                  fontWeight: FontWeight.w200,
                ),
              ),
              SizedBox(height: Dimensions.height50),
              DropdownButtonFormField<String>(
                value: documentType,
                decoration: InputDecoration(
                  labelText: 'Select Document Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radius15),
                  ),
                ),
                items:
                    _documentTypes
                        .map(
                          (type) =>
                              DropdownMenuItem(value: type, child: Text(type)),
                        )
                        .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => documentType = value);
                },
              ),
              SizedBox(height: Dimensions.height20),


              ///Give option to open camera and gallery..
              InkWell(
                onTap: isUploading ? null : _pickDocument,
                borderRadius: BorderRadius.circular(Dimensions.radius20),
                child: Container(
                width: Dimensions.screenWidth,
                height: Dimensions.height150 * 1.2,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary2),
                  borderRadius: BorderRadius.circular(Dimensions.radius20),
                ),
                padding: EdgeInsets.symmetric(horizontal: Dimensions.width20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.file_present, size: Dimensions.iconSize30 * 1.4),
                    SizedBox(height: Dimensions.height10),
                    Text(
                      document == null
                          ? 'Upload document'
                          : p.basename(document!.path),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: Dimensions.font16,
                      ),
                    ),
                    if (document != null)
                      Text(
                        'Tap to change',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: Dimensions.font13,
                          color: AppColors.grey5,
                        ),
                      ),
                  ],
                ),
              ),
              ),
              SizedBox(height: Dimensions.height10),
              Text(
                'Your document must be a PDF and no larger than 10MB.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: Dimensions.font15,
                ),
              ),
              Spacer(),
              CustomButton(
                text: 'Submit',
                onPressed: _submit,
                isLoading: isUploading,
                isDisabled: isUploading,
                backgroundColor: AppColors.primary5,
              ),
              SizedBox(height: Dimensions.height20),
              InkWell(
                onTap: (){Get.offAllNamed(AppRoutes.homeScreen);},
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Skip, I will do it later',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
        
              SizedBox(height: Dimensions.height50),
            ],
          ),
        ),
      ),
    );
  }
}
