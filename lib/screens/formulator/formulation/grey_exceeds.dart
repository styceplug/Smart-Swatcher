import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/routes.dart';
import '../../../utils/colors.dart';
import '../../../utils/dimensions.dart';
import '../../../widgets/custom_appbar.dart';
import '../../../widgets/custom_button.dart';

/// Collects shade intent only; the server owns grey blending and ratios.
class GreyExceeds extends StatefulWidget {
  const GreyExceeds({super.key});

  @override
  State<GreyExceeds> createState() => _GreyExceedsState();
}

class _GreyExceedsState extends State<GreyExceeds> {
  Map<String, dynamic> wizardData = <String, dynamic>{};
  String? selectedShadeType;

  @override
  void initState() {
    super.initState();
    if (Get.arguments is Map) {
      wizardData = Map<String, dynamic>.from(Get.arguments as Map);
      selectedShadeType = wizardData['shadeType']?.toString();
    }
  }

  void _onNext() {
    final shadeType = selectedShadeType;
    if (shadeType == null) return;
    wizardData
      ..['shadeType'] = shadeType
      ..remove('toneProfile')
      ..remove('desiredToneProfile')
      ..remove('desiredTone')
      ..remove('mixingRatio');
    Get.toNamed(AppRoutes.chooseCdl, arguments: wizardData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(leadingIcon: const BackButton()),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Dimensions.width20,
          0,
          Dimensions.width20,
          Dimensions.height30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: Dimensions.screenWidth,
              height: Dimensions.height5,
              color: AppColors.primary4,
            ),
            SizedBox(height: Dimensions.height20),
            Text(
              'Grey Hair Coverage Exceeds 10%',
              style: TextStyle(
                fontSize: Dimensions.font20,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: Dimensions.height5),
            Text(
              'Choose the shade intent. The approved server ruleset will calculate the grey-coverage blend and mixing ratio.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: Dimensions.font14,
                color: AppColors.grey4,
              ),
            ),
            SizedBox(height: Dimensions.height30),
            _radioOption(label: 'Fashion Shade', value: 'fashion'),
            SizedBox(height: Dimensions.height20),
            _radioOption(label: 'Natural Shade', value: 'natural'),
            SizedBox(height: Dimensions.height20),
            Container(
              padding: EdgeInsets.all(Dimensions.width15),
              decoration: BoxDecoration(
                color: AppColors.grey1,
                borderRadius: BorderRadius.circular(Dimensions.radius15),
              ),
              child: Text(
                'Choose the desired level and tone next. Mixing instructions appear in the server preview.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: Dimensions.font12,
                  color: AppColors.grey5,
                ),
              ),
            ),
            SizedBox(height: Dimensions.height40),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Prev',
                    onPressed: () => Get.back(),
                    backgroundColor: AppColors.primary1,
                  ),
                ),
                SizedBox(width: Dimensions.width20),
                Expanded(
                  child: CustomButton(
                    text: 'Next',
                    isDisabled: selectedShadeType == null,
                    onPressed: _onNext,
                    backgroundColor: AppColors.primary4,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _radioOption({required String label, required String value}) {
    final selected = selectedShadeType == value;
    return InkWell(
      onTap: () => setState(() => selectedShadeType = value),
      child: Row(
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.primary5 : AppColors.grey4,
          ),
          SizedBox(width: Dimensions.width10),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              fontSize: Dimensions.font14,
              color: AppColors.grey5,
            ),
          ),
        ],
      ),
    );
  }
}
